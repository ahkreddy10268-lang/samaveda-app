import 'package:flutter/foundation.dart';

import '../../../core/content/pending.dart';
import '../domain/branch.dart';

/// The five confirmed branches, in the owner's order.
///
/// Verified: names and order. Unverified (Figma copy, `verified: false`):
/// addresses, phone, hours and per-branch courses — Contact Academy in the
/// same Figma file gives different addresses for the same branches. To
/// publish a detail, replace its value and set `verified: true`.
/// Photos: none approved; Figma's AI images are not used as branch photos.
/// Left out: Figma's "N Traditional Courses Available" (it says 4, but only
/// 3 courses exist) and "Saraswati Veena" (not an approved course).
abstract final class BranchCatalog {
  static const List<Branch> branches = <Branch>[
    Branch(
      id: 'gachibowli',
      name: 'Gachibowli',
      shortAddress: Pending(
        kReleaseMode ? '' : 'Plot 42, Silicon Valley, Near DLF Cybercity',
      ),
      fullAddress: Pending(
        kReleaseMode
            ? ''
            : 'Plot 42, Silicon Valley, Near DLF Cybercity, Gachibowli, '
                  'Hyderabad - 500032',
      ),
      weekdayHours: Pending(
        kReleaseMode ? '' : 'Monday - Saturday: 9:00 AM - 8:00 PM',
      ),
      sundayNote: Pending(
        kReleaseMode ? '' : 'Sundays: Classical Sabha Performances Only',
      ),
      coursesOffered: Pending(
        kReleaseMode ? <String>[] : <String>['vocal', 'violin', 'keyboard'],
      ),
    ),
    Branch(
      id: 'kondapur',
      name: 'Kondapur',
      shortAddress: Pending(
        kReleaseMode ? '' : 'Level 3, Sanskriti Towers, Botanical Garden Road',
      ),
    ),
    Branch(
      id: 'nallagandla',
      name: 'Nallagandla',
      shortAddress: Pending(
        kReleaseMode ? '' : 'Sree Heights, Gulmohar Avenue, Nallagandla',
      ),
    ),
    Branch(
      id: 'miyapur',
      name: 'Miyapur',
      shortAddress: Pending(
        kReleaseMode ? '' : 'H.No 12-4, Madhav Nagar, Miyapur Cross Road',
      ),
    ),
    Branch(
      id: 'madinaguda',
      name: 'Madinaguda',
      shortAddress: Pending(
        kReleaseMode ? '' : 'G-Block, Elite enclave, National Highway 65',
      ),
    ),
  ];

  /// The order of Figma `screen-branch-listing` (`12652:21372`).
  static List<Branch> get listingOrder => <Branch>[
    for (final String id in const <String>[
      'gachibowli',
      'kondapur',
      'miyapur',
      'madinaguda',
      'nallagandla',
    ])
      ?byId(id),
  ];

  static Branch? byId(String id) {
    for (final Branch b in branches) {
      if (b.id == id) return b;
    }
    return null;
  }

  static int indexOf(Branch b) => branches.indexOf(b);
}
