import pool from '../db/pool.js';
import { encrypt, decrypt } from '../utils/crypto.js';
import { track, EVENTS } from '../utils/analytics.js';

export async function createSleepEntry(req, res) {
  const { sleepDate, quality, hours, notes } = req.body;

  if (!sleepDate) {
    return res.status(400).json({ error: 'Sleep date required' });
  }

  try {
    const notesEncrypted = notes ? encrypt(notes) : null;
    const result = await pool.query(
      'INSERT INTO sleep_entries (user_id, sleep_date, quality, hours, notes_encrypted) VALUES ($1, $2, $3, $4, $5) RETURNING id, sleep_date, quality, hours, created_at',
      [req.userId, sleepDate, quality, hours, notesEncrypted]
    );

    track(req.userId, EVENTS.SLEEP_ENTRY_SAVED, { quality, hours });
    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to create sleep entry' });
  }
}

export async function getSleepEntries(req, res) {
  const { limit = 30, offset = 0 } = req.query;

  try {
    const result = await pool.query(
      'SELECT id, sleep_date, quality, hours, notes_encrypted, created_at FROM sleep_entries WHERE user_id = $1 ORDER BY sleep_date DESC LIMIT $2 OFFSET $3',
      [req.userId, limit, offset]
    );

    const entries = result.rows.map(row => ({
      id: row.id,
      sleepDate: row.sleep_date,
      quality: row.quality,
      hours: row.hours,
      notes: row.notes_encrypted ? decrypt(row.notes_encrypted) : null,
      createdAt: row.created_at
    }));

    res.json(entries);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch sleep entries' });
  }
}

export async function getSleepTrends(req, res) {
  const { days = 7 } = req.query;

  try {
    const result = await pool.query(
      `SELECT sleep_date, quality, hours
       FROM sleep_entries 
       WHERE user_id = $1 AND sleep_date >= CURRENT_DATE - INTERVAL '${parseInt(days)} days'
       ORDER BY sleep_date DESC`,
      [req.userId]
    );

    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch sleep trends' });
  }
}
