import '../../../core/content/media_ref.dart';
import '../domain/branch.dart';

/// The five confirmed branches, in the owner's order.
///
/// Approved: names. Everything in `draft` is verbatim Figma copy
/// (Guest › 05 — Branches) and NOT verified — Contact Academy in the same
/// file gives different addresses for the same branches.
/// Left out on purpose:
/// - "N Traditional Courses Available": Figma says 4 for some branches,
///   but only 3 courses exist and per-branch offerings are unconfirmed.
/// - "Saraswati Veena" from Gachibowli's course list (not an approved
///   course); the other Figma chips are mapped to approved course ids.
/// Only Gachibowli has a detail design, so only it has full draft details.
abstract final class BranchCatalog {
  static const List<Branch> branches = <Branch>[
    Branch(
      id: 'gachibowli',
      name: 'Gachibowli',
      image: MediaRef(
        assetPath: 'assets/reference/branch_gachibowli.png',
        semanticLabel: '',
      ),
      draft: BranchDraft(
        shortAddress: 'Plot 42, Silicon Valley, Near DLF Cybercity',
        fullAddress:
            'Plot 42, Silicon Valley, Near DLF Cybercity, Gachibowli, '
            'Hyderabad - 500032',
        phone: '+91 98480 22338',
        weekdayHours: 'Monday - Saturday: 9:00 AM - 8:00 PM',
        sundayNote: 'Sundays: Classical Sabha Performances Only',
        coursesOffered: <String>['vocal', 'violin', 'keyboard'],
      ),
    ),
    Branch(
      id: 'kondapur',
      name: 'Kondapur',
      image: MediaRef(
        assetPath: 'assets/reference/branch_kondapur.png',
        semanticLabel: '',
      ),
      draft: BranchDraft(
        shortAddress: 'Level 3, Sanskriti Towers, Botanical Garden Road',
      ),
    ),
    Branch(
      id: 'nallagandla',
      name: 'Nallagandla',
      image: MediaRef(
        assetPath: 'assets/reference/branch_nallagandla.png',
        semanticLabel: '',
      ),
      draft: BranchDraft(
        shortAddress: 'Sree Heights, Gulmohar Avenue, Nallagandla',
      ),
    ),
    Branch(
      id: 'miyapur',
      name: 'Miyapur',
      image: MediaRef(
        assetPath: 'assets/reference/branch_miyapur.png',
        semanticLabel: '',
      ),
      draft: BranchDraft(
        shortAddress: 'H.No 12-4, Madhav Nagar, Miyapur Cross Road',
      ),
    ),
    Branch(
      id: 'madinaguda',
      name: 'Madinaguda',
      image: MediaRef(
        assetPath: 'assets/reference/branch_madinaguda.png',
        semanticLabel: '',
      ),
      draft: BranchDraft(
        shortAddress: 'G-Block, Elite enclave, National Highway 65',
      ),
    ),
  ];

  /// Figma's stylised map tile (decorative; not a real map of any branch).
  static const MediaRef mapIllustration = MediaRef(
    assetPath: 'assets/reference/branch_map.png',
    semanticLabel: '',
  );

  static Branch? byId(String id) {
    for (final Branch b in branches) {
      if (b.id == id) return b;
    }
    return null;
  }
}
