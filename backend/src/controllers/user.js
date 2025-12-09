import pool from '../db/pool.js';
import { encrypt, decrypt } from '../utils/crypto.js';

export async function getProfile(req, res) {
  try {
    const result = await pool.query(
      'SELECT id, email, is_guest, created_at FROM users WHERE id = $1 AND deleted_at IS NULL',
      [req.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
}

export async function getSettings(req, res) {
  try {
    const result = await pool.query(
      'SELECT * FROM settings WHERE user_id = $1',
      [req.userId]
    );

    res.json(result.rows[0] || {});
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch settings' });
  }
}

export async function updateSettings(req, res) {
  const { consentAnalytics, consentNotifications, theme, notificationsEnabled } = req.body;

  try {
    const updates = [];
    const values = [req.userId];
    let paramCount = 2;

    if (consentAnalytics !== undefined) {
      updates.push(`consent_analytics = $${paramCount++}`);
      values.push(consentAnalytics);
    }
    if (consentNotifications !== undefined) {
      updates.push(`consent_notifications = $${paramCount++}`);
      values.push(consentNotifications);
    }
    if (theme) {
      updates.push(`theme = $${paramCount++}`);
      values.push(theme);
    }
    if (notificationsEnabled !== undefined) {
      updates.push(`notifications_enabled = $${paramCount++}`);
      values.push(notificationsEnabled);
    }

    if (consentAnalytics !== undefined || consentNotifications !== undefined) {
      updates.push(`consent_timestamp = NOW()`);
    }

    updates.push(`updated_at = NOW()`);

    const result = await pool.query(
      `UPDATE settings SET ${updates.join(', ')} WHERE user_id = $1 RETURNING *`,
      values
    );

    res.json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to update settings' });
  }
}

export async function exportData(req, res) {
  try {
    const [user, settings, moods, sleep, sessions, games, checklist] = await Promise.all([
      pool.query('SELECT id, email, is_guest, created_at FROM users WHERE id = $1', [req.userId]),
      pool.query('SELECT * FROM settings WHERE user_id = $1', [req.userId]),
      pool.query('SELECT * FROM mood_entries WHERE user_id = $1 ORDER BY created_at', [req.userId]),
      pool.query('SELECT * FROM sleep_entries WHERE user_id = $1 ORDER BY sleep_date', [req.userId]),
      pool.query('SELECT * FROM session_logs WHERE user_id = $1 ORDER BY created_at', [req.userId]),
      pool.query('SELECT * FROM game_scores WHERE user_id = $1 ORDER BY created_at', [req.userId]),
      pool.query('SELECT * FROM checklist_items WHERE user_id = $1', [req.userId])
    ]);

    const exportData = {
      user: user.rows[0],
      settings: settings.rows[0],
      moodEntries: moods.rows.map(m => ({
        ...m,
        note: m.note_encrypted ? decrypt(m.note_encrypted) : null
      })),
      sleepEntries: sleep.rows.map(s => ({
        ...s,
        notes: s.notes_encrypted ? decrypt(s.notes_encrypted) : null
      })),
      sessionLogs: sessions.rows,
      gameScores: games.rows,
      checklistItems: checklist.rows,
      exportedAt: new Date().toISOString()
    };

    await pool.query(
      'INSERT INTO audit_logs (user_id, action, resource_type) VALUES ($1, $2, $3)',
      [req.userId, 'export', 'user_data']
    );

    res.json(exportData);
  } catch (error) {
    res.status(500).json({ error: 'Failed to export data' });
  }
}

export async function deleteAccount(req, res) {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    await client.query('UPDATE users SET deleted_at = NOW(), email = NULL WHERE id = $1', [req.userId]);

    await client.query(
      'INSERT INTO audit_logs (user_id, action, resource_type) VALUES ($1, $2, $3)',
      [req.userId, 'delete', 'account']
    );

    await client.query('COMMIT');

    res.json({ message: 'Account deleted successfully' });
  } catch (error) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: 'Failed to delete account' });
  } finally {
    client.release();
  }
}

export async function getEmergencyContacts(req, res) {
  try {
    const result = await pool.query(
      'SELECT id, name_encrypted, phone_encrypted, created_at FROM emergency_contacts WHERE user_id = $1',
      [req.userId]
    );

    const contacts = result.rows.map(row => ({
      id: row.id,
      name: decrypt(row.name_encrypted),
      phone: decrypt(row.phone_encrypted),
      createdAt: row.created_at
    }));

    res.json(contacts);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch emergency contacts' });
  }
}

export async function addEmergencyContact(req, res) {
  const { name, phone } = req.body;

  if (!name || !phone) {
    return res.status(400).json({ error: 'Name and phone required' });
  }

  try {
    const result = await pool.query(
      'INSERT INTO emergency_contacts (user_id, name_encrypted, phone_encrypted) VALUES ($1, $2, $3) RETURNING id, created_at',
      [req.userId, encrypt(name), encrypt(phone)]
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to add emergency contact' });
  }
}
