import 'enums.dart';

class UserSettings {
  const UserSettings({
    this.notificationsEnabled = true,
    this.language = 'ar-TN',
    this.orientationPreferences = '',
  });

  final bool notificationsEnabled;
  final String language;

  /// Texte libre : régions ou domaines préférés.
  final String orientationPreferences;

  UserSettings copyWith({
    bool? notificationsEnabled,
    String? language,
    String? orientationPreferences,
  }) =>
      UserSettings(
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        language: language ?? this.language,
        orientationPreferences: orientationPreferences ?? this.orientationPreferences,
      );

  Map<String, dynamic> toJson() => {
        'notificationsEnabled': notificationsEnabled,
        'language': language,
        'orientationPreferences': orientationPreferences,
      };

  factory UserSettings.fromJson(Map<String, dynamic> j) => UserSettings(
        notificationsEnabled: j['notificationsEnabled'] as bool? ?? true,
        language: j['language'] as String? ?? 'ar-TN',
        orientationPreferences: j['orientationPreferences'] as String? ?? '',
      );
}

class ProfileSummary {
  const ProfileSummary({
    required this.fullName,
    required this.email,
    required this.status,
    required this.points,
    required this.academicLine,
    required this.articlesRead,
    required this.articlesTotal,
  });

  final String fullName;
  final String email;
  final StudyStatus status;
  final int points;

  /// Ex. « FG : 140.5 » ou « ترتيبي : #120 ».
  final String academicLine;
  final int articlesRead;
  final int articlesTotal;
}
