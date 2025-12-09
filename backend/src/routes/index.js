import express from 'express';
import { authenticate } from '../middleware/auth.js';
import * as auth from '../controllers/auth.js';
import * as mood from '../controllers/mood.js';
import * as sleep from '../controllers/sleep.js';
import * as sessions from '../controllers/sessions.js';
import * as games from '../controllers/games.js';
import * as user from '../controllers/user.js';

const router = express.Router();

// Auth routes
router.post('/auth/register', auth.register);
router.post('/auth/login', auth.login);
router.post('/auth/guest', auth.guestLogin);
router.post('/auth/oauth', auth.oauthCallback);

// Mood routes
router.post('/mood', authenticate, mood.createMoodEntry);
router.get('/mood', authenticate, mood.getMoodEntries);
router.get('/mood/trends', authenticate, mood.getMoodTrends);

// Sleep routes
router.post('/sleep', authenticate, sleep.createSleepEntry);
router.get('/sleep', authenticate, sleep.getSleepEntries);
router.get('/sleep/trends', authenticate, sleep.getSleepTrends);

// Session routes
router.get('/sessions', authenticate, sessions.getSessions);
router.post('/sessions/log', authenticate, sessions.logSession);
router.get('/sessions/history', authenticate, sessions.getSessionHistory);
router.post('/sessions/favorite', authenticate, sessions.toggleFavorite);
router.get('/sessions/favorites', authenticate, sessions.getFavorites);

// Game routes
router.post('/games/score', authenticate, games.saveGameScore);
router.get('/games/scores', authenticate, games.getGameScores);
router.get('/games/stats', authenticate, games.getGameStats);

// User routes
router.get('/user/profile', authenticate, user.getProfile);
router.get('/user/settings', authenticate, user.getSettings);
router.put('/user/settings', authenticate, user.updateSettings);
router.get('/user/export', authenticate, user.exportData);
router.delete('/user/account', authenticate, user.deleteAccount);
router.get('/user/emergency-contacts', authenticate, user.getEmergencyContacts);
router.post('/user/emergency-contacts', authenticate, user.addEmergencyContact);

// Health check
router.get('/health', (req, res) => res.json({ status: 'ok' }));

export default router;
