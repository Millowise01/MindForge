import pool from '../db/pool.js';
import { encrypt, decrypt } from '../utils/crypto.js';
import { track, EVENTS } from '../utils/analytics.js';

export async function createMoodEntry(req, res) {
  const { moodLevel, tags, note } = req.body;

  if (!moodLevel || moodLevel < 1 || moodLevel > 5) {
    return res.status(400).json({ error: 'Valid mood level (1-5) required' });
  }

  try {
    const noteEncrypted = note ? encrypt(note) : null;
    const result = await pool.query(
      'INSERT INTO mood_entries (user_id, mood_level, tags, note_encrypted) VALUES ($1, $2, $3, $4) RETURNING id, mood_level, tags, created_at',
      [req.userId, moodLevel, tags || [], noteEncrypted]
    );

    track(req.userId, EVENTS.MOOD_SUBMITTED, { mood_level: moodLevel });
    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to create mood entry' });
  }
}

export async function getMoodEntries(req, res) {
  const { limit = 30, offset = 0 } = req.query;

  try {
    const result = await pool.query(
      'SELECT id, mood_level, tags, note_encrypted, created_at FROM mood_entries WHERE user_id = $1 ORDER BY created_at DESC LIMIT $2 OFFSET $3',
      [req.userId, limit, offset]
    );

    const entries = result.rows.map(row => ({
      id: row.id,
      moodLevel: row.mood_level,
      tags: row.tags,
      note: row.note_encrypted ? decrypt(row.note_encrypted) : null,
      createdAt: row.created_at
    }));

    res.json(entries);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch mood entries' });
  }
}

export async function getMoodTrends(req, res) {
  const { days = 7 } = req.query;

  try {
    const result = await pool.query(
      `SELECT DATE(created_at) as date, AVG(mood_level) as avg_mood, COUNT(*) as count
       FROM mood_entries 
       WHERE user_id = $1 AND created_at >= NOW() - INTERVAL '${parseInt(days)} days'
       GROUP BY DATE(created_at)
       ORDER BY date DESC`,
      [req.userId]
    );

    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch mood trends' });
  }
}
