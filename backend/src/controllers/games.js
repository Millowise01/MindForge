import pool from '../db/pool.js';
import { track, EVENTS } from '../utils/analytics.js';

export async function saveGameScore(req, res) {
  const { gameType, score, durationSeconds, metadata } = req.body;

  if (!gameType || score === undefined) {
    return res.status(400).json({ error: 'Game type and score required' });
  }

  try {
    const result = await pool.query(
      'INSERT INTO game_scores (user_id, game_type, score, duration_seconds, metadata) VALUES ($1, $2, $3, $4, $5) RETURNING id, created_at',
      [req.userId, gameType, score, durationSeconds, metadata || {}]
    );

    track(req.userId, EVENTS.GAME_COMPLETED, { game_type: gameType, score });
    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Failed to save game score' });
  }
}

export async function getGameScores(req, res) {
  const { gameType, limit = 30, offset = 0 } = req.query;

  try {
    let query = 'SELECT id, game_type, score, duration_seconds, metadata, created_at FROM game_scores WHERE user_id = $1';
    const params = [req.userId];

    if (gameType) {
      query += ' AND game_type = $2';
      params.push(gameType);
    }

    query += ' ORDER BY created_at DESC LIMIT $' + (params.length + 1) + ' OFFSET $' + (params.length + 2);
    params.push(limit, offset);

    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch game scores' });
  }
}

export async function getGameStats(req, res) {
  const { gameType } = req.query;

  try {
    const result = await pool.query(
      `SELECT 
         game_type,
         COUNT(*) as plays,
         MAX(score) as best_score,
         AVG(score) as avg_score
       FROM game_scores 
       WHERE user_id = $1 ${gameType ? 'AND game_type = $2' : ''}
       GROUP BY game_type`,
      gameType ? [req.userId, gameType] : [req.userId]
    );

    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch game stats' });
  }
}
