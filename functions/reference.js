'use strict';

// Friendly demo-booking references such as "SMV-7KQ2MX". Generated only on
// the server, random (never derived from names or phone numbers), and not a
// credential: nothing can be looked up or changed by quoting one.

const crypto = require('crypto');

// No 0/O or 1/I, so a reference read out over the phone is unambiguous.
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const LENGTH = 6; // 32^6 ≈ 1.07 billion
const PATTERN = /^SMV-[A-HJ-NP-Z2-9]{6}$/;

function newReference(random = crypto.randomInt) {
  let code = '';
  for (let i = 0; i < LENGTH; i++) code += ALPHABET[random(ALPHABET.length)];
  return `SMV-${code}`;
}

class ReferenceExhausted extends Error {}

/**
 * Creates the demoRequests document and reserves its reference in
 * `demoReferences/{reference}` in one transaction. The reservation makes
 * references unique; a collision just draws another one.
 */
async function createDemoRequest(db, record, { random, attempts = 5 } = {}) {
  for (let i = 0; i < attempts; i++) {
    const reference = newReference(random);
    const reservation = db.collection('demoReferences').doc(reference);
    const request = db.collection('demoRequests').doc();
    const taken = await db.runTransaction(async (tx) => {
      if ((await tx.get(reservation)).exists) return true;
      tx.create(reservation, { requestId: request.id, createdAt: record.createdAt });
      tx.create(request, { ...record, reference });
      return false;
    });
    if (!taken) return { id: request.id, reference };
  }
  throw new ReferenceExhausted('No free booking reference.');
}

module.exports = { ALPHABET, PATTERN, newReference, createDemoRequest, ReferenceExhausted };
