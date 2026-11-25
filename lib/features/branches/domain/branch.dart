import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/content/pending.dart';

/// A confirmed academy branch. [id] and [name] are verified; every other
/// detail carries its own verification flag (see [Pending]).
///
/// Shared with the Demo Booking flow, which asks the guest for a branch.
@immutable
class Branch {
  const Branch({
    required this.id,
    required this.name,
    this.photo,
    this.shortAddress,
    this.fullAddress,
    this.phone,
    this.weekdayHours,
    this.sundayNote,
    this.coursesOffered,
  });

  final String id;

  /// Confirmed locality name, e.g. "Gachibowli".
  final String name;

  /// Approved photograph of the real branch. Null until supplied: screens
  /// show the brand backdrop instead, never a stand-in photo.
  final MediaRef? photo;

  final Pending<String>? shortAddress;
  final Pending<String>? fullAddress;
  final Pending<String>? phone;
  final Pending<String>? weekdayHours;
  final Pending<String>? sundayNote;

  /// Approved course ids taught at this branch.
  final Pending<List<String>>? coursesOffered;

  String get title => '$name Branch';
}
