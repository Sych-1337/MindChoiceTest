const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getAuth } = require('firebase-admin/auth');

initializeApp();

const CHARSET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

function normalizeRecoveryCode(raw) {
  const normalized = String(raw || '')
    .trim()
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, '');
  if (normalized.length !== 6) return null;
  for (const ch of normalized) {
    if (!CHARSET.includes(ch)) return null;
  }
  return normalized;
}

exports.exchangeRecoveryCode = onCall(async (request) => {
  const recoveryCode = normalizeRecoveryCode(request.data?.recoveryCode);
  if (!recoveryCode) {
    throw new HttpsError('invalid-argument', 'invalid_recovery_code');
  }

  const snap = await getFirestore().collection('recovery_codes').doc(recoveryCode).get();
  if (!snap.exists) {
    throw new HttpsError('not-found', 'recovery_code_not_found');
  }

  const data = snap.data() || {};
  const authUid = typeof data.authUid === 'string' ? data.authUid.trim() : '';
  const platform = typeof data.platform === 'string' ? data.platform.trim().toLowerCase() : '';
  if (!authUid || !platform) {
    throw new HttpsError('failed-precondition', 'recovery_code_corrupt');
  }

  const customToken = await getAuth().createCustomToken(authUid);

  return {
    customToken,
    authUid,
    platform,
    recoveryCode,
  };
});
