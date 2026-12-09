import 'package:flutter/widgets.dart';

import '../models/academic_profile.dart';
import 'strings.dart';

/// Ligne courte qui résume le profil académique (ex. « FG : 140.5 »).
String academicLine(BuildContext context, AcademicProfile p) {
  if (p is BacProfile) return context.tr('profile.fgLine', {'fg': p.fg});
  if (p is PrepaProfile) return context.tr('profile.rankLine', {'rank': p.rank, 'track': p.track.code});
  if (p is LicenceProfile) {
    final year = context.tr('profile.yearLine', {'n': p.year});
    return p.field.isEmpty ? '${context.tr('status.licence')} · $year' : '${p.field} · $year';
  }
  return '';
}

/// « 4 min de lecture ».
String readingLabel(BuildContext context, int minutes) => context.tr('tips.reading', {'n': minutes});

/// Prénom (premier mot du nom complet).
String firstName(String fullName) => fullName.trim().split(RegExp(r'\s+')).first;
