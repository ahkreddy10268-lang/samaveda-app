import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';

/// A confirmed academy branch. Only [id] and [name] are verified; Figma's
/// addresses, phone, hours and course lists are held in [draft] and render
/// only in review builds (see DraftContent).
///
/// Shared with the Demo Booking flow, which asks the guest for a branch.
@immutable
class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.image,
    this.draft,
  });

  final String id;

  /// Confirmed locality name, e.g. "Gachibowli".
  final String name;
  final MediaRef image;
  final BranchDraft? draft;

  String get title => '$name Branch';
}

/// Unverified Figma copy for one branch. Not academy fact. Fields Figma
/// does not provide for a branch are null.
@immutable
class BranchDraft {
  const BranchDraft({
    required this.shortAddress,
    this.fullAddress,
    this.phone,
    this.weekdayHours,
    this.sundayNote,
    this.coursesOffered = const <String>[],
  });

  final String shortAddress;
  final String? fullAddress;
  final String? phone;
  final String? weekdayHours;
  final String? sundayNote;

  /// Approved course ids Figma lists for this branch.
  final List<String> coursesOffered;
}
