// Prints the latest one-time code per phone number from the Auth emulator.
// The emulator makes a new random code for every "Send code"; it never sends SMS.
// Usage: node otp.mjs            (all numbers)
//        node otp.mjs 9800000101 (one number)
const host = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9099';
const res = await fetch(`http://${host}/emulator/v1/projects/demo-samaveda/verificationCodes`);
const { verificationCodes = [] } = await res.json();
const want = process.argv[2]?.replace(/\D/g, '').slice(-10);
const latest = new Map();
for (const c of verificationCodes) latest.set(c.phoneNumber, c.code); // later entries are newer
let shown = 0;
for (const [phone, code] of latest) {
  if (want && !phone.endsWith(want)) continue;
  console.log(`${phone}  ${code}`);
  shown++;
}
if (!shown) console.log('No code yet. Tap "Send code" in the app first.');
