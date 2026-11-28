// The set-password link must never leave the server outside local tests.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { isLocalTest, inviteDelivery } = require('../../functions/invite.js');

const production = [
  {}, // deployed function: no emulator flag
  { GCLOUD_PROJECT: 'samaveda-prod' },
  { FUNCTIONS_EMULATOR: 'false', GCLOUD_PROJECT: 'demo-samaveda' },
  { FUNCTIONS_EMULATOR: 'true', GCLOUD_PROJECT: 'samaveda-prod' }, // emulator against a real project
  { FUNCTIONS_EMULATOR: 'true' },
];

test('production configurations never generate or return the link', async () => {
  for (const env of production) {
    assert.equal(isLocalTest(env), false, JSON.stringify(env));
    let generated = false;
    const r = await inviteDelivery(env, async () => { generated = true; return 'https://x/?oobCode=SECRET'; });
    assert.deepEqual(r, { delivery: 'pending', link: null }, JSON.stringify(env));
    assert.equal(generated, false, 'link must not even be generated');
  }
});

test('local emulator with a demo project returns the test link', async () => {
  const env = { FUNCTIONS_EMULATOR: 'true', GCLOUD_PROJECT: 'demo-samaveda' };
  assert.equal(isLocalTest(env), true);
  assert.deepEqual(await inviteDelivery(env, async () => 'L'), { delivery: 'test-link', link: 'L' });
});
