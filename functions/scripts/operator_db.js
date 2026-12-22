// Uses the existing local Firebase CLI login; never logs or stores credentials.
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {Firestore} = require('@google-cloud/firestore');
const {OAuth2Client} = require('google-auth-library');
const config = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.config/configstore/firebase-tools.json'), 'utf8'));
if (!config.tokens?.access_token || config.tokens.expires_at <= Date.now()) throw new Error('Refresh Firebase CLI login before running migration.');
const authClient = new OAuth2Client();
authClient.setCredentials({access_token: config.tokens.access_token, expiry_date: config.tokens.expires_at});
const db = new Firestore({projectId: 'zoomo-bike-rental', authClient});

module.exports = {db, authClient};
