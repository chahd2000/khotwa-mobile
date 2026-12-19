/// Énumérations du diagramme de classes UML.
///
/// Les libellés affichés ne sont pas ici : ils sont traduits dans
/// lib/l10n/strings.dart (clés « status.bac », « chance.sure »…).
library;

enum StudyStatus {
  bac('BAC'),
  prepa('PREPA'),
  licence('LICENCE');

  const StudyStatus(this.code);

  final String code;

  /// Clé de traduction du libellé.
  String get labelKey => 'status.$name';

  static StudyStatus fromCode(String code) =>
      StudyStatus.values.firstWhere((s) => s.code == code.toUpperCase());
}

enum CodePurpose {
  signup('SIGNUP'),
  login('LOGIN'),

  /// Code envoyé pour choisir un nouveau mot de passe.
  reset('RESET');

  const CodePurpose(this.code);

  final String code;

  static CodePurpose fromCode(String code) =>
      CodePurpose.values.firstWhere((p) => p.code == code);
}

/// Sections du Bac. [dataId] fait le lien avec les identifiants du site web.
enum BacSection {
  maths('MATHS', 'mathematiques'),
  sciences('SCIENCES', 'sciences-experimentales'),
  tech('TECH', 'sciences-techniques'),
  info('INFO', 'sciences-informatique'),
  eco('ECO', 'economie-gestion'),
  lettres('LETTRES', 'lettres'),
  sport('SPORT', 'sport');

  const BacSection(this.code, this.dataId);

  final String code;
  final String dataId;

  static BacSection fromDataId(String id) =>
      BacSection.values.firstWhere((s) => s.dataId == id);

  static BacSection fromCode(String code) =>
      BacSection.values.firstWhere((s) => s.code == code);
}

enum PrepaTrack {
  mp('MP'),
  pc('PC'),
  pt('PT');

  const PrepaTrack(this.code);

  final String code;

  String get labelKey => 'track.$name';

  static PrepaTrack fromCode(String code) =>
      PrepaTrack.values.firstWhere((t) => t.code == code);
}

/// Probabilité d'affectation.
enum AdmissionChance {
  sure,
  probable,
  uncertain,
  unlikely;

  String get labelKey => 'chance.$name';
}

enum NotificationType { urgentNews, deadline, tip }
