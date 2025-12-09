import pool from '../db/pool.js';
import { track, EVENTS } from '../utils/analytics.js';

export async function getSessions(req, res) {
  const { category } = req.query;

  try {
    let query = 'SELECT id, title, description, duration_minutes, category, audio_url FROM sessions WHERE is_active = true';
    const params = [];

    if (category) {
      query += ' AND category = $1';
      params.push(category);
    }

    query += ' ORDER BY title';

    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch sessions' });
  }
}

export async function logSession(req, res) {
  const { sessionId, durationCompleted, completed } = req.body;

  if (!sessionId || durationCompleted === undefined) {
    return res.status(400).json({ error: 'Session ID and duration required' });
  }

  try {
    const result = await pool.query(
      'INSERT INTO session_logs (user_id, session_id, duration_completed, completed) VALUES ($1, $2, $3, $4) RETURNING id, created_at',
      [req.userId, sessionId, durationCompleted, completed || false]
    );

    const event = completed ? EVENTS.SESSION_COMPLETED : EVENTS.SESSION_STARTED;
    track(req.userId, event, { session_id: sessionId, duration: durationCompleted });

    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to log session' });
  }
}

export async function getSessionHistory(req, res) {
  const { limit = 30, offset = 0 } = req.query;

  try {
    const result = await pool.query(
      `SELECT sl.id, sl.session_id, s.title, sl.duration_completed, sl.completed, sl.created_at
       FROM session_logs sl
       JOIN sessions s ON sl.session_id = s.id
       WHERE sl.user_id = $1
       ORDER BY sl.created_at DESC
       LIMIT $2 OFFSET $3`,
      [req.userId, limit, offset]
    );

    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch session history' });
  }
}

export async function toggleFavorite(req, res) {
  const { sessionId } = req.body;

  if (!sessionId) {
    return res.status(400).json({ error: 'Session ID required' });
  }

  try {
    const existing = await pool.query(
      'SELECT 1 FROM favorites WHERE user_id = $1 AND session_id = $2',
      [req.userId, sessionId]
    );

    if (existing.rows.length > 0) {
      await pool.query(
        'DELETE FROM favorites WHERE user_id = $1 AND session_id = $2',
        [req.userId, sessionId]
      );
      res.json({ favorited: false });
    } else {
      await pool.query(
        'INSERT INTO favorites (user_id, session_id) VALUES ($1, $2)',
        [req.userId, sessionId]
      );
      res.json({ favorited: true });
    }
  } catch (error) {
    res.status(500).json({ error: 'Failed to toggle favorite' });
  }
}

export async function getFavorites(req, res) {
  try {
    const result = await pool.query(
      `SELECT s.id, s.title, s.description, s.duration_minutes, s.category, s.audio_url
       FROM favorites f
       JOIN sessions s ON f.session_id = s.id
       WHERE f.user_id = $1
       ORDER BY f.created_at DESC`,
      [req.userId]
    );

    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch favorites' });
  }
}
