const pool = require('../config/db');

// Sirf yahi durations allowed hain (minutes)
const ALLOWED_MINUTES = [60, 180, 720];

const UNLOCKED = { locked: false };

/** Pad ka current lock. Expired lock ko "unlocked" maana jata hai. */
async function getLock(slug) {
  const { rows } = await pool.query(
    `SELECT locked_by_user_id,
            locked_by_name,
            FLOOR(EXTRACT(EPOCH FROM (locked_until - NOW())) * 1000)::int AS remaining_ms
       FROM pads
      WHERE slug = $1
        AND locked_until IS NOT NULL
        AND locked_until > NOW()`,
    [slug]
  );

  if (!rows.length) return UNLOCKED;

  const r = rows[0];
  return {
    locked: true,
    lockedById: r.locked_by_user_id,
    lockedBy: r.locked_by_name || 'Someone',
    remainingMs: r.remaining_ms,
  };
}

module.exports = { ALLOWED_MINUTES, getLock };