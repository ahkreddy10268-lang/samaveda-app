/// The academy's official contact details, social channels and public
/// practice material, as confirmed by the owner on 2026-12-18 (taken from
/// saamavedamusicacademy.in; the email spelling corrected by the owner).
/// Everything leaves the app through ExternalLinks.
abstract final class AcademyChannels {
  static const String phone = '9866513521';
  static const String phoneDisplay = '+91 9866513521';
  static const String email = 'contact@saamavedamusicacademy.in';

  static final Uri call = Uri(scheme: 'tel', path: '+91$phone');
  static final Uri mail = Uri(scheme: 'mailto', path: email);

  /// WhatsApp chat with the academy, prefilled for the person to review.
  static Uri whatsApp([
    String text =
        'Hello SaMaVeDa team, I have a question about learning '
        'with the academy.',
  ]) => Uri.https('wa.me', '/91$phone', <String, String>{'text': text});

  static final Uri youTube = Uri.parse(
    'https://www.youtube.com/@saamavedamusicacademy',
  );
  static final Uri youTubeVideos = Uri.parse('$youTube/videos');
  static final Uri youTubePlaylists = Uri.parse('$youTube/playlists');
  static final Uri youTubeShorts = Uri.parse('$youTube/shorts');

  static final Uri instagram = Uri.parse(
    'https://www.instagram.com/saamavedamusicacademy/',
  );
  static final Uri facebook = Uri.parse(
    'https://www.facebook.com/saamavedamusicacademy/',
  );
  static final Uri whatsAppChannel = Uri.parse(
    'https://whatsapp.com/channel/0029Vb8PDm63AzNMTThGAl3E',
  );

  /// Practice sheets published on the academy website, in learning order.
  static const List<(String, String)> practiceSheets = <(String, String)>[
    ('Sarali Swaras', 'sarali_swaras.pdf'),
    ('Janta Swaras', 'janta_swaras.pdf'),
    ('Dhatu Swaras', 'dhatu_swaras.pdf'),
    ('Upper Sthayi Swaras', 'upper_sthayi_swaras.pdf'),
    ('Saptha Thala Alankaras', 'saptha_thala_alankaras.pdf'),
  ];

  static Uri sheet(String file) =>
      Uri.https('www.saamavedamusicacademy.in', '/images/$file');
}
