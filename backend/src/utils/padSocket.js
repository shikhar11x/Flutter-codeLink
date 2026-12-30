const jwt = require('jsonwebtoken');
const pool = require('../config/db');
const { ALLOWED_MINUTES, getLock } = require('../utils/padLock');

// slug -> Map(socketId -> { id, name, color })
const activeUsers = new Map();

// JWT se socket ki identity set karo. Galat/expired token = guest.
function identify(socket, token) {
  socket.userId = null;
  socket.authName = null;
  if (!token) return;
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    socket.userId = payload.id;
    socket.authName = payload.name;
  } catch (_) {
    // guest ki tarah treat hoga
  }
}

const padSocket = (io) => {
  const broadcastUsers = (slug) => {
    const room = activeUsers.get(slug);
    if (room) io.to(slug).emit('users_update', Array.from(room.values()));
  };

  const broadcastLock = async (slug) => {
    io.to(slug).emit('pad_lock_state', await getLock(slug));
  };

  const lockError = (socket, code, message) =>
    socket.emit('lock_error', { code, message });

  io.on('connection', (socket) => {
    console.log(`🔌 User connected: ${socket.id}`);

    // ── Join ──
    socket.on('join_pad', async ({ slug, userName, color, token }) => {
      if (!slug) return;

      identify(socket, token);
      socket.join(slug);
      socket.padSlug = slug;
      socket.userName = socket.authName || userName || 'Anonymous';
      socket.userColor = color || '#00FF94';

      if (!activeUsers.has(slug)) activeUsers.set(slug, new Map());
      activeUsers.get(slug).set(socket.id, {
        id: socket.id,
        name: socket.userName,
        color: socket.userColor,
      });

      try {
        const result = await pool.query(
          'SELECT content, language FROM pads WHERE slug = $1',
          [slug]
        );
        if (result.rows.length > 0) {
          socket.emit('pad_init', {
            ...result.rows[0],
            lock: await getLock(slug),
          });
        }
      } catch (err) {
        console.error('join_pad error:', err);
      }

      broadcastUsers(slug);
      console.log(`👤 ${socket.userName} joined pad: ${slug}`);
    });

    // ── Login ke baad identity update (join dobara nahi karna padta) ──
    socket.on('identify', ({ token }) => {
      identify(socket, token);
      if (socket.authName) socket.userName = socket.authName;

      const slug = socket.padSlug;
      const entry = slug && activeUsers.get(slug)?.get(socket.id);
      if (entry) {
        entry.name = socket.userName;
        broadcastUsers(slug);
      }
    });

    // ── Code change: DB mein tabhi likho jab lock allow kare ──
    socket.on('code_change', async ({ slug, content }) => {
      if (!slug || typeof content !== 'string') return;

      try {
        const r = await pool.query(
          `UPDATE pads
              SET content = $1, updated_at = NOW()
            WHERE slug = $2
              AND (locked_until IS NULL
                   OR locked_until <= NOW()
                   OR locked_by_user_id = $3)
          RETURNING id`,
          [content, slug, socket.userId || null]
        );

        if (!r.rowCount) {
          const lock = await getLock(slug);
          if (!lock.locked) return; // pad hi nahi mila, ignore

          const pad = await pool.query(
            'SELECT content FROM pads WHERE slug = $1',
            [slug]
          );
          return socket.emit('edit_denied', {
            lock,
            content: pad.rows[0]?.content ?? '',
          });
        }

        socket.to(slug).emit('code_update', { content });
      } catch (err) {
        console.error('code_change error:', err);
      }
    });

    // ── Cursor ──
    socket.on('cursor_move', ({ slug, offset, line, column }) => {
      socket.to(slug).emit('cursor_update', {
        userId: socket.id,
        name: socket.userName,
        color: socket.userColor,
        offset,
        line,
        column,
      });
    });

    // ── Language (lock hone par sirf lock holder badal sakta hai) ──
    socket.on('language_change', async ({ slug, language }) => {
      try {
        const lock = await getLock(slug);
        if (lock.locked && lock.lockedById !== socket.userId) return;
        socket.to(slug).emit('language_update', { language });
      } catch (err) {
        console.error('language_change error:', err);
      }
    });

    // ── Lock ──
    socket.on('pad_lock', async ({ slug, minutes }) => {
      try {
        if (!socket.userId) {
          return lockError(socket, 'login_required', 'Log in to lock this pad.');
        }
        if (!ALLOWED_MINUTES.includes(minutes)) {
          return lockError(socket, 'bad_duration', 'Invalid lock duration.');
        }

        const r = await pool.query(
          `UPDATE pads
              SET locked_by_user_id = $2,
                  locked_by_name = $3,
                  locked_until = NOW() + ($4::int * INTERVAL '1 minute')
            WHERE slug = $1
              AND (locked_until IS NULL
                   OR locked_until <= NOW()
                   OR locked_by_user_id = $2)
          RETURNING slug`,
          [slug, socket.userId, socket.authName || socket.userName, minutes]
        );

        if (!r.rowCount) {
          const lock = await getLock(slug);
          lockError(
            socket,
            'already_locked',
            lock.locked ? `Already locked by ${lock.lockedBy}.` : 'Pad not found.'
          );
          return socket.emit('pad_lock_state', lock);
        }

        await broadcastLock(slug);
      } catch (err) {
        console.error('pad_lock error:', err);
        lockError(socket, 'server', 'Could not lock the pad.');
      }
    });

    // ── Unlock: sirf wahi jisne lock kiya ──
    socket.on('pad_unlock', async ({ slug }) => {
      try {
        if (!socket.userId) {
          return lockError(socket, 'login_required', 'Log in to unlock this pad.');
        }

        const r = await pool.query(
          `UPDATE pads
              SET locked_by_user_id = NULL,
                  locked_by_name = NULL,
                  locked_until = NULL
            WHERE slug = $1
              AND locked_until > NOW()
              AND locked_by_user_id = $2
          RETURNING slug`,
          [slug, socket.userId]
        );

        if (!r.rowCount) {
          const lock = await getLock(slug);
          if (lock.locked) {
            lockError(
              socket,
              'not_owner',
              `Only ${lock.lockedBy} can unlock this pad.`
            );
          }
          return socket.emit('pad_lock_state', lock);
        }

        await broadcastLock(slug);
      } catch (err) {
        console.error('pad_unlock error:', err);
        lockError(socket, 'server', 'Could not unlock the pad.');
      }
    });

    // ── Disconnect ──
    socket.on('disconnect', () => {
      const slug = socket.padSlug;
      if (slug && activeUsers.has(slug)) {
        activeUsers.get(slug).delete(socket.id);
        broadcastUsers(slug);
        if (activeUsers.get(slug).size === 0) activeUsers.delete(slug);
      }
      console.log(`❌ User disconnected: ${socket.id}`);
    });
  });
};

module.exports = padSocket;