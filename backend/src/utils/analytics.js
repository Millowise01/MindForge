import Mixpanel from 'mixpanel';

const mixpanel = process.env.MIXPANEL_TOKEN 
  ? Mixpanel.init(process.env.MIXPANEL_TOKEN)
  : null;

export function track(userId, event, properties = {}) {
  if (!mixpanel) return;
  mixpanel.track(event, {
    distinct_id: userId,
    ...properties,
    timestamp: new Date().toISOString()
  });
}

export const EVENTS = {
  APP_OPEN: 'app_open',
  ONBOARDING_COMPLETE: 'onboarding_complete',
  MOOD_SUBMITTED: 'mood_submitted',
  SESSION_STARTED: 'session_started',
  SESSION_COMPLETED: 'session_completed',
  GAME_STARTED: 'game_started',
  GAME_COMPLETED: 'game_completed',
  SLEEP_ENTRY_SAVED: 'sleep_entry_saved'
};
