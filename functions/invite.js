'use strict';

// Staff invitations: the set-password link is a secret. Email delivery is
// not connected yet, so outside local testing no link is generated or
// returned at all; the invitation is recorded as pending delivery.

/** Local emulator AND a demo-* project (those never exist in production). */
function isLocalTest(env = process.env) {
  const project = env.GCLOUD_PROJECT || env.GCP_PROJECT || '';
  return env.FUNCTIONS_EMULATOR === 'true' && project.startsWith('demo-');
}

/** Delivery state for an invitation; makeLink is called only for local tests. */
async function inviteDelivery(env, makeLink) {
  if (!isLocalTest(env)) return { delivery: 'pending', link: null };
  return { delivery: 'test-link', link: await makeLink() };
}

module.exports = { isLocalTest, inviteDelivery };
