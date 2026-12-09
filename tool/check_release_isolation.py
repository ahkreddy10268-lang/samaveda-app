"""Release isolation check: no preview-only text may be inside the release APK.

Usage: python3 tool/check_release_isolation.py <app-release.apk> [--emulator-backend]
(--emulator-backend: a BACKEND=emulator build legitimately contains 10.0.2.2)
Searches the compiled Dart snapshot (libapp.so) for each string in UTF-8,
Latin-1 and UTF-16LE, because Dart stores non-ASCII strings as two-byte.
Exits 1 if any prohibited string is found.
"""
import sys, zipfile

PROHIBITED = [
    'Preview Mode', 'Preview state', 'Preview: shared states', 'Preview as a student',
    'PREVIEW_AUTH', 'REPLAY_ONBOARDING', '10.0.2.2',
    'Ananya Sharma', 'Sharma (+91', 'Guru Lakshmi', 'Lakshmi Gurukkal', 'Lakshmi Guruji', 'Rajesh', 'Priya',
    'SAM-2024-0142', 'TXN9876543210', 'INV-2025', 'RCP-2025', 'TKT-1042', 'FB-2847',
    '₹5,000', '₹60,000', '₹70,800', '75% attendance', 'minimum of 75',
    '+91 40 1234 5678', 'support@saamaveda.academy', 'Kochi', 'Jayanagar',
    'Lakshmi Devi', 'LAKSHMI DEVI', 'EMP-2019-042', '98402 12345', 'Venkatesh Prasad', 'Aditya Raghavan',
    'Srinivas Krishnan', 'shankarabharanam_ananya', '84% Goal met', 'Profile 85% Complete', 'Margazhi festival',
    'SVA-2024-0847', 'Arjun Sharma', '₹12,500', '94120 12044', 'parent.desk@', 'Chowdiah',
    'Vidyashankar', 'parent.sharma@example.com', 'Portal Admin', 'Vocal Intermediate Group B',
    'fresh.student@samaveda.test', 'existing.student@samaveda.test', 'Fresh@123', 'Existing@123',
    # Admin preview repository (D81)
    'Preview Owner', 'owner@preview.test', 'teacher@preview.test', 'SMV-PREVW1', 'Preview Testparent',
    # Test and preview names (no real-sounding names, 2026-12-08)
    'Testchild', 'Testparent', 'Your Vocal teacher', 'Your Violin teacher', 'Your Keyboard teacher',
    '(VT-01)', '(VT-02)', '(VT-03)', '(MT-01)', '(VN-01)', '(VN-02)',
    # Test mode (TEST_MODE=true, debug only)
    'Test-Only-2026!', 'owner@samaveda.test', 'gachibowli.staff@samaveda.test',
    'teacher@samaveda.test', 'testchild2.student@samaveda.test', 'verificationCodes',
    'Test mode · error code', 'Parent with 2 children',
]

def main(apk, emulator=False):
    banned = [s for s in PROHIBITED if not (emulator and s == '10.0.2.2')]
    with zipfile.ZipFile(apk) as z:
        blob = b''.join(z.read(n) for n in z.namelist() if n.endswith('libapp.so'))
    found = []
    for s in banned:
        encs = {s.encode('utf-8'), s.encode('utf-16-le')}
        try:
            encs.add(s.encode('latin-1'))
        except UnicodeEncodeError:
            pass
        if any(e in blob for e in encs):
            found.append(s)
    for s in banned:
        print(('FOUND  ' if s in found else 'absent ') + s)
    print(f'\n{len(found)} prohibited string(s) found.')
    return 1 if found else 0

if __name__ == '__main__':
    sys.exit(main(sys.argv[1], '--emulator-backend' in sys.argv))
