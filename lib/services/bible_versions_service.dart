class BibleTranslationInfo {
  final String id;
  final String name;
  final String shortCode;
  final String languageCode;
  final String languageName;
  final String licenseNote;
  final bool isInstalled;
  final bool isBuiltIn;
  final int sizeKb;

  const BibleTranslationInfo({
    required this.id,
    required this.name,
    required this.shortCode,
    required this.languageCode,
    required this.languageName,
    required this.licenseNote,
    required this.isInstalled,
    required this.isBuiltIn,
    required this.sizeKb,
  });
}

class BibleVersionsService {
  BibleVersionsService._();
  static final BibleVersionsService instance = BibleVersionsService._();

  static const List<BibleTranslationInfo> catalog = [
    BibleTranslationInfo(
      id: 'rvr1960',
      name: 'Reina-Valera 1960',
      shortCode: 'RVR1960',
      languageCode: 'es',
      languageName: 'Español',
      licenseNote: 'Incluida localmente (66 libros, 1,189 capítulos JSON offline). Autorización de distribución pública pendiente de verificación.',
      isInstalled: true,
      isBuiltIn: true,
      sizeKb: 5052,
    ),
    BibleTranslationInfo(
      id: 'kjv',
      name: 'King James Version (KJV)',
      shortCode: 'KJV',
      languageCode: 'en',
      languageName: 'English',
      licenseNote: 'Dominio público (1769). Incluida localmente offline (66 libros, 1,189 capítulos). Verificar jurisdicción (p. ej. Reino Unido).',
      isInstalled: true,
      isBuiltIn: true,
      sizeKb: 4148,
    ),
    BibleTranslationInfo(
      id: 'pt_aa',
      name: 'Almeida Revisada (AA)',
      shortCode: 'AA',
      languageCode: 'pt',
      languageName: 'Português',
      licenseNote: 'Tradição João Ferreira de Almeida. Incluída localmente offline (66 livros, 1.189 capítulos). Verificar edição e licença antes de distribuição pública.',
      isInstalled: true,
      isBuiltIn: true,
      sizeKb: 3930,
    ),
    BibleTranslationInfo(
      id: 'fr_apee',
      name: "La Bible de l'Épée (APEE)",
      shortCode: 'APEE',
      languageCode: 'fr',
      languageName: 'Français',
      licenseNote: "Édition APEE incluse localement hors ligne (66 livres, 1 189 chapitres). Vérifier les conditions de licence avant distribution publique.",
      isInstalled: true,
      isBuiltIn: true,
      sizeKb: 4288,
    ),
  ];

  List<BibleTranslationInfo> get installedVersions =>
      catalog.where((v) => v.isInstalled).toList();

  BibleTranslationInfo byId(String id) {
    return catalog.firstWhere(
      (v) => v.id == id && v.isInstalled,
      orElse: () => catalog.first,
    );
  }
}
