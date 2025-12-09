import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pool from '../db/pool.js';
import { track, EVENTS } from '../utils/analytics.js';

export async function register(req, res) {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  try {
    if (!process.env.JWT_SECRET) {
      console.error('JWT_SECRET is not set. Cannot sign tokens.');
      return res.status(500).json({ error: 'Server misconfigured: missing JWT secret' });
    }
    const passwordHash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      'INSERT INTO users (email, password_hash, auth_provider) VALUES ($1, $2, $3) RETURNING id, email, created_at',
      [email.toLowerCase(), passwordHash, 'email']
    );

    const user = result.rows[0];
    await pool.query('INSERT INTO settings (user_id) VALUES ($1)', [user.id]);

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    res.status(201).json({ token, user: { id: user.id, email: user.email } });
  } catch (error) {
    console.error('Register error:', error);
    if (error.code === '23505') {
      return res.status(409).json({ error: 'Email already registered' });
    }
    res.status(500).json({ error: 'Registration failed' });
  }
}

export async function login(req, res) {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  try {
    if (!process.env.JWT_SECRET) {
      console.error('JWT_SECRET is not set. Cannot sign tokens.');
      return res.status(500).json({ error: 'Server misconfigured: missing JWT secret' });
    }
    const result = await pool.query(
      'SELECT id, email, password_hash FROM users WHERE email = $1 AND deleted_at IS NULL',
      [email.toLowerCase()]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = result.rows[0];
    const valid = await bcrypt.compare(password, user.password_hash);

    if (!valid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    track(user.id, EVENTS.APP_OPEN);
    res.json({ token, user: { id: user.id, email: user.email } });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Login failed' });
  }
}

export async function guestLogin(req, res) {
  try {
    if (!process.env.JWT_SECRET) {
      console.error('JWT_SECRET is not set. Cannot sign tokens.');
      return res.status(500).json({ error: 'Server misconfigured: missing JWT secret' });
    }
    const result = await pool.query(
      'INSERT INTO users (is_guest, auth_provider) VALUES (true, $1) RETURNING id, created_at',
      ['guest']
    );

    const user = result.rows[0];
    await pool.query('INSERT INTO settings (user_id) VALUES ($1)', [user.id]);

    const token = jwt.sign({ userId: user.id, isGuest: true }, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    res.status(201).json({ token, user: { id: user.id, isGuest: true } });
  } catch (error) {
    console.error('Guest login error:', error);
    res.status(500).json({ error: 'Guest login failed' });
  }
}

export async function oauthCallback(req, res) {
  const { provider, providerId, email } = req.body;

  if (!provider || !providerId) {
    return res.status(400).json({ error: 'Provider and providerId required' });
  }

  try {
    if (!process.env.JWT_SECRET) {
      console.error('JWT_SECRET is not set. Cannot sign tokens.');
      return res.status(500).json({ error: 'Server misconfigured: missing JWT secret' });
    }
    let result = await pool.query(
      'SELECT id, email FROM users WHERE auth_provider = $1 AND provider_id = $2 AND deleted_at IS NULL',
      [provider, providerId]
    );

    let user;
    if (result.rows.length === 0) {
      result = await pool.query(
        'INSERT INTO users (email, auth_provider, provider_id) VALUES ($1, $2, $3) RETURNING id, email',
        [email?.toLowerCase(), provider, providerId]
      );
      user = result.rows[0];
      await pool.query('INSERT INTO settings (user_id) VALUES ($1)', [user.id]);
    } else {
      user = result.rows[0];
    }

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    track(user.id, EVENTS.APP_OPEN);
    res.json({ token, user: { id: user.id, email: user.email } });
  } catch (error) {
    console.error('OAuth callback error:', error);
    res.status(500).json({ error: 'OAuth authentication failed' });
  }
}
