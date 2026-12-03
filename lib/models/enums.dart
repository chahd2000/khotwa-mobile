/// Énumérations du diagramme de classes UML.
library;

enum StudyStatus {
  bac('BAC', 'الباك'),
  prepa('PREPA', 'التحضيرية'),
  licence('LICENCE', 'الإجازة');

  const StudyStatus(this.code, this.label);

  final String code;
  final String label;

  static StudyStatus fromCode(String code) =>
      StudyStatus.values.firstWhere((s) => s.code == code.toUpperCase());
}

enum CodePurpose {
  signup('SIGNUP'),
  login('LOGIN');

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
  mp('MP', 'رياضيات-فيزياء (MP)'),
  pc('PC', 'فيزياء-كيمياء (PC)'),
  pt('PT', 'فيزياء-تكنولوجيا (PT)');

  const PrepaTrack(this.code, this.label);

  final String code;
  final String label;

  static PrepaTrack fromCode(String code) =>
      PrepaTrack.values.firstWhere((t) => t.code == code);
}

/// Probabilité d'affectation. Libellés repris du site web.
enum AdmissionChance {
  sure('مضمون'),
  probable('ممكن برشا'),
  uncertain('مش مضمون'),
  unlikely('صعيب');

  const AdmissionChance(this.label);

  final String label;
}

enum NotificationType { urgentNews, deadline, tip }
