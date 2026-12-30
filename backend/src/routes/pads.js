const express = require('express');
const pool = require('../config/db');
const { optionalAuth, verifyToken } = require('../middleware/auth');
const { getLock } = require('../utils/padLock');

const router = express.Router();

// Create new pad
router.post('/', optionalAuth, async (req, res) => {
  const { slug, language, content, visibility } = req.body;

  if (!slug) {
    return res.status(400).json({ error: 'Slug is required' });
  }

  try {
    const existing = await pool.query('SELECT id FROM pads WHERE slug = $1', [
      slug,
    ]);
    if (existing.rows.length > 0) {
      return res.status(409).json({ error: 'Slug already exists' });
    }

    const result = await pool.query(
      `INSERT INTO pads (slug, owner_id, language, content, visibility)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [
        slug,
        req.user?.id || null,
        language || 'python',
        content || '',
        visibility || 'public_edit',
      ]
    );

    const pad = result.rows[0];

    if (req.user?.id) {
      await pool.query(
        `INSERT INTO pad_permissions (pad_id, user_id, role)
         VALUES ($1, $2, 'owner')`,
        [pad.id, req.user.id]
      );
    }

    res.status(201).json({ pad });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get logged-in user's recent pads
router.get('/user/recent', verifyToken, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.* FROM pads p
       JOIN pad_permissions pp ON pp.pad_id = p.id
       WHERE pp.user_id = $1
       ORDER BY pp.granted_at DESC
       LIMIT 20`,
      [req.user.id]
    );
    res.json({ pads: result.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get pad by slug
router.get('/:slug', optionalAuth, async (req, res) => {
  const { slug } = req.params;

  try {
    const result = await pool.query('SELECT * FROM pads WHERE slug = $1', [
      slug,
    ]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Pad not found' });
    }

    const pad = result.rows[0];

    if (req.user?.id) {
      const existingPerm = await pool.query(
        'SELECT id FROM pad_permissions WHERE pad_id = $1 AND user_id = $2',
        [pad.id, req.user.id]
      );
      if (existingPerm.rows.length === 0) {
        await pool.query(
          `INSERT INTO pad_permissions (pad_id, user_id, role)
           VALUES ($1, $2, 'editor')`,
          [pad.id, req.user.id]
        );
      } else {
        await pool.query(
          'UPDATE pad_permissions SET granted_at = NOW() WHERE pad_id = $1 AND user_id = $2',
          [pad.id, req.user.id]
        );
      }
    }

    res.json({ pad, lock: await getLock(slug) });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update pad content (lock respect karta hai)
router.patch('/:slug', optionalAuth, async (req, res) => {
  const { slug } = req.params;
  const { content, language } = req.body;

  try {
    const result = await pool.query(
      `UPDATE pads SET
         content = COALESCE($1, content),
         language = COALESCE($2, language),
         updated_at = NOW()
       WHERE slug = $3
         AND (locked_until IS NULL
              OR locked_until <= NOW()
              OR locked_by_user_id = $4)
       RETURNING *`,
      [content, language, slug, req.user?.id || null]
    );

    if (result.rows.length === 0) {
      const lock = await getLock(slug);
      if (lock.locked) {
        return res
          .status(423)
          .json({ error: `Pad is locked by ${lock.lockedBy}`, lock });
      }
      return res.status(404).json({ error: 'Pad not found' });
    }

    res.json({ pad: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Delete pad (lock respect karta hai)
router.delete('/:slug', optionalAuth, async (req, res) => {
  const { slug } = req.params;

  try {
    const result = await pool.query(
      `DELETE FROM pads
        WHERE slug = $1
          AND (locked_until IS NULL
               OR locked_until <= NOW()
               OR locked_by_user_id = $2)
    RETURNING id`,
      [slug, req.user?.id || null]
    );

    if (result.rows.length === 0) {
      const lock = await getLock(slug);
      if (lock.locked) {
        return res
          .status(423)
          .json({ error: `Pad is locked by ${lock.lockedBy}`, lock });
      }
      return res.status(404).json({ error: 'Pad not found' });
    }

    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;