/// Who may see a piece of academy content.
///
/// Guest-facing repositories return [public] items only; [students] and
/// [alumni] content is reserved for future authenticated experiences and
/// must never be returned by a public API.
enum Audience { public, students, alumni }
