import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _supportedLocales = [Locale('en'), Locale('fr'), Locale('ar')];

class LocaleController extends ChangeNotifier {
  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code != null &&
        _supportedLocales.any((locale) => locale.languageCode == code)) {
      _locale = Locale(code);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!_supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    )) {
      return;
    }
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    notifyListeners();
  }

  static const _localeKey = 'app_locale';
}

final localeController = LocaleController();

String trGlobal(String key, [Map<String, String>? params]) =>
    AppLocalizations(localeController.locale ?? const Locale('fr'))
        .t(key, params);

class AppLocalizations {
  const AppLocalizations(this.locale);
  final Locale locale;

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(localeController.locale ?? const Locale('fr'));

  String t(String key, [Map<String, String>? params]) {
    var value = _translations[locale.languageCode]?[key] ?? key;
    params?.forEach((name, replacement) {
      value = value.replaceAll('{$name}', replacement);
    });
    return value;
  }

  static const _translations = <String, Map<String, String>>{
    'en': {
      'Cabinet Médical': 'Medical Office',
      'Choisir la langue': 'Choose language',
      'Sélectionnez votre langue pour continuer.':
          'Select your language to continue.',
      'Langue': 'Language',
      'Français': 'French',
      'English': 'English',
      'العربية': 'Arabic',
      'Accueil': 'Home',
      'Rendez-vous': 'Appointments',
      'Profil': 'Profile',
      'Mon profil': 'My profile',
      'Paramètres': 'Settings',
      'Mode sombre': 'Dark mode',
      'Changer le mot de passe': 'Change password',
      'Votre compte': 'Your account',
      'Personnalisez votre expérience': 'Personalize your experience',
      'Sélectionnez une langue': 'Select a language',
      'Activer le thème sombre': 'Enable dark theme',
      'Mettre à jour votre mot de passe': 'Update your password',
      'Fermer': 'Close',
      'Gérez votre compte, votre langue et votre sécurité.':
          'Manage your account, language and security.',
      'Patients': 'Patients',
      'Médecins': 'Doctors',
      'Dossiers': 'Records',
      'Historique': 'History',
      'Se connecter': 'Sign in',
      'Créer un compte patient': 'Create patient account',
      'Nouveau patient ?': 'New patient?',
      'Content de vous\nrevoir.': 'Welcome\nback.',
      'Connectez-vous à votre espace.': 'Sign in to your account.',
      'Adresse e-mail': 'Email address',
      'Mot de passe': 'Password',
      'Afficher': 'Show',
      'Masquer': 'Hide',
      'Retour': 'Back',
      'Créez votre\ncompte patient.': 'Create your\npatient account.',
      'Quelques informations suffisent pour prendre rendez-vous.':
          'A few details are enough to book an appointment.',
      'Identité': 'Identity',
      'Nom complet': 'Full name',
      'Téléphone (facultatif)': 'Phone (optional)',
      'Sécurité': 'Security',
      'Confirmer le mot de passe': 'Confirm password',
      'Informations médicales': 'Medical information',
      'Date de naissance': 'Date of birth',
      'Sexe': 'Gender',
      'Masculin': 'Male',
      'Féminin': 'Female',
      'Groupe sanguin (facultatif, ex. O+)': 'Blood group (optional, e.g. O+)',
      'Créer mon compte': 'Create my account',
      'Déjà un compte ?': 'Already have an account?',
      'Champ obligatoire': 'Required field',
      'Adresse e-mail invalide': 'Invalid email address',
      'Au moins 8 caractères': 'At least 8 characters',
      'Les mots de passe diffèrent': 'Passwords do not match',
      'Une erreur inattendue est survenue.': 'An unexpected error occurred.',
      'Réessayer': 'Try again',
      'Aucun élément.': 'No items.',
      'En attente': 'Pending',
      'Confirmé': 'Confirmed',
      'Annulé': 'Cancelled',
      'Terminé': 'Completed',
      'Tous': 'All',
      'Confirmés': 'Confirmed',
      'Terminés': 'Completed',
      'Annulés': 'Cancelled',
      'Aucun rendez-vous.': 'No appointments.',
      '{count} prescr.': '{count} prescriptions',
      'Aucune action disponible.': 'No action available.',
      'Confirmer': 'Confirm',
      'Enregistrer la consultation': 'Record consultation',
      'Annuler le rendez-vous': 'Cancel appointment',
      'Annuler ce rendez-vous ?': 'Cancel this appointment?',
      'Non': 'No',
      'Oui, annuler': 'Yes, cancel',
      'Sélectionnez le médecin{patient}.': 'Select the doctor{patient}.',
      ' et le patient': ' and the patient',
      'Choisissez la date et les heures.': 'Choose the date and time.',
      'L\'heure de fin doit être après l\'heure de début.':
          'End time must be after start time.',
      'Rendez-vous enregistré (en attente de confirmation).':
          'Appointment saved (awaiting confirmation).',
      'Choisir': 'Choose',
      'Nouveau rendez-vous': 'New appointment',
      'Participants': 'Participants',
      'Patient': 'Patient',
      'Médecin': 'Doctor',
      'Date et heure': 'Date and time',
      'Date': 'Date',
      'Début': 'Start',
      'Fin': 'End',
      'Motif': 'Reason',
      'Motif (facultatif)': 'Reason (optional)',
      'Enregistrer': 'Save',
      'Nouvelle consultation': 'New consultation',
      'PATIENT': 'PATIENT',
      'Rendez-vous du {date} à {time}': 'Appointment on {date} at {time}',
      'Observations': 'Observations',
      'Symptômes et observations': 'Symptoms and observations',
      'Diagnostic': 'Diagnosis',
      'Aucune consultation dans votre historique.':
          'No consultation in your history.',
      'Aucune consultation enregistrée.': 'No consultation recorded.',
      'Consultation': 'Consultation',
      'Prescription': 'Prescription',
      'Médecin : {name}': 'Doctor: {name}',
      'PRESCRIPTIONS': 'PRESCRIPTIONS',
      'Aucune prescription.': 'No prescriptions.',
      'Du {date}': 'On {date}',
      'pendant {duration}': 'for {duration}',
      'Nouvelle prescription': 'New prescription',
      'Instructions': 'Instructions',
      'Instructions générales (facultatif)': 'General instructions (optional)',
      'Médicaments': 'Medications',
      'Médicament': 'Medication',
      'Retirer': 'Remove',
      'Nom du médicament': 'Medication name',
      'Dosage (ex. 1 g)': 'Dosage (e.g. 1 g)',
      'Fréquence (ex. 3 fois par jour)': 'Frequency (e.g. 3 times daily)',
      'Durée (ex. 5 jours)': 'Duration (e.g. 5 days)',
      'Quantité': 'Quantity',
      'Ajouter un médicament': 'Add medication',
      'Enregistrer la prescription': 'Save prescription',
      'Modifier le mot de passe': 'Change password',
      'Mot de passe actuel': 'Current password',
      'Nouveau mot de passe': 'New password',
      'Mot de passe modifié.': 'Password changed.',
      'Se déconnecter': 'Sign out',
      'Administrateur / Secrétaire': 'Administrator / Secretary',
      'Désactivé': 'Disabled',
      'Rechercher (nom, e-mail, téléphone)': 'Search (name, email, phone)',
      'Aucun patient.': 'No patients.',
      'Fiche patient': 'Patient record',
      'Téléphone': 'Phone',
      'Adresse': 'Address',
      'Groupe sanguin': 'Blood group',
      'Modifier': 'Edit',
      'Désactiver': 'Disable',
      'Désactiver ce compte ?': 'Disable this account?',
      'Le patient ne pourra plus se connecter. Ses données médicales sont conservées.': 'The patient will no longer be able to sign in. Medical data is preserved.',
      'Annuler': 'Cancel',
      'Historique des consultations': 'Consultation history',
      'Aucune consultation.': 'No consultations.',
      'Modifier le patient': 'Edit patient',
      'Nouveau patient': 'New patient',
      'Groupe sanguin (ex. O+)': 'Blood group (e.g. O+)',
      'Modifier le médecin': 'Edit doctor',
      'Nouveau médecin': 'New doctor',
      'Accès': 'Access',
      'Mot de passe initial': 'Initial password',
      'Profil professionnel': 'Professional profile',
      'Spécialité': 'Specialty',
      'Identifiant professionnel': 'Professional identifier',
      'Horaires de travail': 'Working hours',
      'Enregistrer les modifications': 'Save changes',
      'Créer le médecin': 'Create doctor',
      'Nouveau profil': 'New profile',
      'Mettez à jour les informations du médecin.':
          'Update the doctor information.',
      'Renseignez les informations du nouveau médecin.':
          'Enter the new doctor information.',
      'Nos médecins': 'Our doctors',
      'Choisissez un médecin pour prendre rendez-vous.':
          'Choose a doctor to book an appointment.',
      'L\'équipe médicale du cabinet.': 'The medical team of the office.',
      'Aucun médecin.': 'No doctors.',
      'Retrouvez-le dans « Rendez-vous ».': 'Find it in “Appointments”.',
      'Aperçu du cabinet': 'Office overview',
      'Aujourd\'hui': 'Today',
      'À venir': 'Upcoming',
      'Consultations': 'Consultations',
      'Prescriptions': 'Prescriptions',
      'Salut, {name} 👋': 'Hi, {name} 👋',
      'lundi': 'Monday',
      'mardi': 'Tuesday',
      'mercredi': 'Wednesday',
      'jeudi': 'Thursday',
      'vendredi': 'Friday',
      'samedi': 'Saturday',
      'dimanche': 'Sunday',
      'janvier': 'January',
      'février': 'February',
      'mars': 'March',
      'avril': 'April',
      'mai': 'May',
      'juin': 'June',
      'juillet': 'July',
      'août': 'August',
      'septembre': 'September',
      'octobre': 'October',
      'novembre': 'November',
      'décembre': 'December',
      'Le serveur ne répond pas. Réessayez.':
          'The server is not responding. Try again.',
      'Impossible de joindre le serveur. Vérifiez la connexion et l\'adresse de l\'API.': 'Unable to reach the server. Check your connection and the API address.',
      'Session expirée. Veuillez vous reconnecter.':
          'Session expired. Please sign in again.',
      'Accès non autorisé.': 'Access denied.',
      'Élément introuvable.': 'Item not found.',
      'Trop de tentatives. Patientez un instant.':
          'Too many attempts. Please wait a moment.',
      'Erreur du serveur ({status}).': 'Server error ({status}).',
    },
    'ar': {
      'Cabinet Médical': 'عيادة طبية',
      'Choisir la langue': 'اختر اللغة',
      'Sélectionnez votre langue pour continuer.': 'اختر لغتك للمتابعة.',
      'Langue': 'اللغة',
      'Français': 'الفرنسية',
      'English': 'الإنجليزية',
      'العربية': 'العربية',
      'Accueil': 'الرئيسية',
      'Rendez-vous': 'المواعيد',
      'Profil': 'الملف الشخصي',
      'Mon profil': 'ملفي الشخصي',
      'Paramètres': 'الإعدادات',
      'Mode sombre': 'الوضع الداكن',
      'Changer le mot de passe': 'تغيير كلمة المرور',
      'Votre compte': 'حسابك',
      'Personnalisez votre expérience': 'خصص تجربتك',
      'Sélectionnez une langue': 'اختر لغة',
      'Activer le thème sombre': 'تفعيل المظهر الداكن',
      'Mettre à jour votre mot de passe': 'تحديث كلمة المرور',
      'Fermer': 'إغلاق',
      'Gérez votre compte, votre langue et votre sécurité.':
          'إدارة حسابك ولغتك وأمانك.',
      'Patients': 'المرضى',
      'Médecins': 'الأطباء',
      'Dossiers': 'الملفات',
      'Historique': 'السجل',
      'Se connecter': 'تسجيل الدخول',
      'Créer un compte patient': 'إنشاء حساب مريض',
      'Nouveau patient ?': 'مريض جديد؟',
      'Content de vous\nrevoir.': 'مرحباً بعودتك.',
      'Connectez-vous à votre espace.': 'سجل الدخول إلى حسابك.',
      'Adresse e-mail': 'البريد الإلكتروني',
      'Mot de passe': 'كلمة المرور',
      'Afficher': 'إظهار',
      'Masquer': 'إخفاء',
      'Retour': 'رجوع',
      'Créez votre\ncompte patient.': 'أنشئ حسابك\nكحساب مريض.',
      'Quelques informations suffisent pour prendre rendez-vous.':
          'بعض المعلومات تكفي لحجز موعد.',
      'Identité': 'الهوية',
      'Nom complet': 'الاسم الكامل',
      'Téléphone (facultatif)': 'الهاتف (اختياري)',
      'Sécurité': 'الأمان',
      'Confirmer le mot de passe': 'تأكيد كلمة المرور',
      'Informations médicales': 'المعلومات الطبية',
      'Date de naissance': 'تاريخ الميلاد',
      'Sexe': 'الجنس',
      'Masculin': 'ذكر',
      'Féminin': 'أنثى',
      'Groupe sanguin (facultatif, ex. O+)': 'فصيلة الدم (اختياري، مثال O+)',
      'Créer mon compte': 'إنشاء حسابي',
      'Déjà un compte ?': 'لديك حساب بالفعل؟',
      'Champ obligatoire': 'حقل مطلوب',
      'Adresse e-mail invalide': 'عنوان البريد الإلكتروني غير صالح',
      'Au moins 8 caractères': '8 أحرف على الأقل',
      'Les mots de passe diffèrent': 'كلمتا المرور غير متطابقتين',
      'Une erreur inattendue est survenue.': 'حدث خطأ غير متوقع.',
      'Réessayer': 'إعادة المحاولة',
      'Aucun élément.': 'لا توجد عناصر.',
      'En attente': 'قيد الانتظار',
      'Confirmé': 'مؤكد',
      'Annulé': 'ملغى',
      'Terminé': 'مكتمل',
      'Tous': 'الكل',
      'Confirmés': 'مؤكدة',
      'Terminés': 'مكتملة',
      'Annulés': 'ملغاة',
      'Aucun rendez-vous.': 'لا توجد مواعيد.',
      '{count} prescr.': '{count} وصفات',
      'Aucune action disponible.': 'لا يوجد إجراء متاح.',
      'Confirmer': 'تأكيد',
      'Enregistrer la consultation': 'حفظ الاستشارة',
      'Annuler le rendez-vous': 'إلغاء الموعد',
      'Annuler ce rendez-vous ?': 'هل تريد إلغاء هذا الموعد؟',
      'Non': 'لا',
      'Oui, annuler': 'نعم، إلغاء',
      'Sélectionnez le médecin{patient}.': 'اختر الطبيب{patient}.',
      ' et le patient': ' والمريض',
      'Choisissez la date et les heures.': 'اختر التاريخ والوقت.',
      'L\'heure de fin doit être après l\'heure de début.':
          'يجب أن يكون وقت الانتهاء بعد وقت البدء.',
      'Rendez-vous enregistré (en attente de confirmation).':
          'تم حفظ الموعد (بانتظار التأكيد).',
      'Choisir': 'اختر',
      'Nouveau rendez-vous': 'موعد جديد',
      'Participants': 'المشاركون',
      'Patient': 'المريض',
      'Médecin': 'الطبيب',
      'Date et heure': 'التاريخ والوقت',
      'Date': 'التاريخ',
      'Début': 'البداية',
      'Fin': 'النهاية',
      'Motif': 'السبب',
      'Motif (facultatif)': 'السبب (اختياري)',
      'Enregistrer': 'حفظ',
      'Nouvelle consultation': 'استشارة جديدة',
      'PATIENT': 'المريض',
      'Rendez-vous du {date} à {time}': 'موعد في {date} الساعة {time}',
      'Observations': 'الملاحظات',
      'Symptômes et observations': 'الأعراض والملاحظات',
      'Diagnostic': 'التشخيص',
      'Aucune consultation dans votre historique.': 'لا توجد استشارة في سجلك.',
      'Aucune consultation enregistrée.': 'لا توجد استشارات مسجلة.',
      'Consultation': 'استشارة',
      'Prescription': 'وصفة طبية',
      'Médecin : {name}': 'الطبيب: {name}',
      'PRESCRIPTIONS': 'الوصفات الطبية',
      'Aucune prescription.': 'لا توجد وصفات طبية.',
      'Du {date}': 'في {date}',
      'pendant {duration}': 'لمدة {duration}',
      'Nouvelle prescription': 'وصفة طبية جديدة',
      'Instructions': 'التعليمات',
      'Instructions générales (facultatif)': 'تعليمات عامة (اختياري)',
      'Médicaments': 'الأدوية',
      'Médicament': 'دواء',
      'Retirer': 'إزالة',
      'Nom du médicament': 'اسم الدواء',
      'Dosage (ex. 1 g)': 'الجرعة (مثال 1 غ)',
      'Fréquence (ex. 3 fois par jour)': 'التكرار (مثال 3 مرات يومياً)',
      'Durée (ex. 5 jours)': 'المدة (مثال 5 أيام)',
      'Quantité': 'الكمية',
      'Ajouter un médicament': 'إضافة دواء',
      'Enregistrer la prescription': 'حفظ الوصفة الطبية',
      'Modifier le mot de passe': 'تغيير كلمة المرور',
      'Mot de passe actuel': 'كلمة المرور الحالية',
      'Nouveau mot de passe': 'كلمة المرور الجديدة',
      'Mot de passe modifié.': 'تم تغيير كلمة المرور.',
      'Se déconnecter': 'تسجيل الخروج',
      'Administrateur / Secrétaire': 'المدير / السكرتير',
      'Désactivé': 'معطل',
      'Rechercher (nom, e-mail, téléphone)': 'بحث (الاسم، البريد، الهاتف)',
      'Aucun patient.': 'لا يوجد مرضى.',
      'Fiche patient': 'ملف المريض',
      'Téléphone': 'الهاتف',
      'Adresse': 'العنوان',
      'Groupe sanguin': 'فصيلة الدم',
      'Modifier': 'تعديل',
      'Désactiver': 'تعطيل',
      'Désactiver ce compte ?': 'هل تريد تعطيل هذا الحساب؟',
      'Le patient ne pourra plus se connecter. Ses données médicales sont conservées.': 'لن يتمكن المريض من تسجيل الدخول بعد الآن. ستبقى بياناته الطبية محفوظة.',
      'Annuler': 'إلغاء',
      'Historique des consultations': 'سجل الاستشارات',
      'Aucune consultation.': 'لا توجد استشارات.',
      'Modifier le patient': 'تعديل المريض',
      'Nouveau patient': 'مريض جديد',
      'Groupe sanguin (ex. O+)': 'فصيلة الدم (مثال O+)',
      'Modifier le médecin': 'تعديل الطبيب',
      'Nouveau médecin': 'طبيب جديد',
      'Accès': 'الدخول',
      'Mot de passe initial': 'كلمة المرور الأولية',
      'Profil professionnel': 'الملف المهني',
      'Spécialité': 'التخصص',
      'Identifiant professionnel': 'المعرف المهني',
      'Horaires de travail': 'ساعات العمل',
      'Enregistrer les modifications': 'حفظ التغييرات',
      'Créer le médecin': 'إنشاء الطبيب',
      'Nouveau profil': 'ملف جديد',
      'Mettez à jour les informations du médecin.': 'حدّث معلومات الطبيب.',
      'Renseignez les informations du nouveau médecin.':
          'أدخل معلومات الطبيب الجديد.',
      'Nos médecins': 'أطباؤنا',
      'Choisissez un médecin pour prendre rendez-vous.':
          'اختر طبيباً لحجز موعد.',
      'L\'équipe médicale du cabinet.': 'الفريق الطبي للعيادة.',
      'Aucun médecin.': 'لا يوجد أطباء.',
      'Retrouvez-le dans « Rendez-vous ».': 'ستجدها في «المواعيد».',
      'Aperçu du cabinet': 'نظرة عامة على العيادة',
      'Aujourd\'hui': 'اليوم',
      'À venir': 'قريباً',
      'Consultations': 'الاستشارات',
      'Prescriptions': 'الوصفات الطبية',
      'Salut, {name} 👋': 'مرحباً، {name} 👋',
      'lundi': 'الإثنين',
      'mardi': 'الثلاثاء',
      'mercredi': 'الأربعاء',
      'jeudi': 'الخميس',
      'vendredi': 'الجمعة',
      'samedi': 'السبت',
      'dimanche': 'الأحد',
      'janvier': 'يناير',
      'février': 'فبراير',
      'mars': 'مارس',
      'avril': 'أبريل',
      'mai': 'مايو',
      'juin': 'يونيو',
      'juillet': 'يوليو',
      'août': 'أغسطس',
      'septembre': 'سبتمبر',
      'octobre': 'أكتوبر',
      'novembre': 'نوفمبر',
      'décembre': 'ديسمبر',
      'Le serveur ne répond pas. Réessayez.':
          'الخادم لا يستجيب. حاول مرة أخرى.',
      'Impossible de joindre le serveur. Vérifiez la connexion et l\'adresse de l\'API.':
          'تعذر الاتصال بالخادم. تحقق من اتصالك وعنوان API.',
      'Session expirée. Veuillez vous reconnecter.':
          'انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.',
      'Accès non autorisé.': 'الوصول غير مصرح به.',
      'Élément introuvable.': 'العنصر غير موجود.',
      'Trop de tentatives. Patientez un instant.':
          'محاولات كثيرة. يرجى الانتظار لحظة.',
      'Erreur du serveur ({status}).': 'خطأ في الخادم ({status}).',
    },
  };
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => _supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

extension LocalizationContext on BuildContext {
  String tr(String key, [Map<String, String>? params]) =>
      AppLocalizations.of(this).t(key, params);
}

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final content = isWide
              ? Row(
                  children: [
                    Expanded(child: _LanguageBrandPanel(isWide: isWide)),
                    Expanded(child: _LanguageChoicesPanel(isWide: isWide)),
                  ],
                )
              : SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        _LanguageBrandPanel(isWide: isWide),
                        _LanguageChoicesPanel(isWide: isWide),
                      ],
                    ),
                  ),
                );

          return Stack(
            children: [
              Positioned(
                top: -90,
                right: -70,
                child: _DecorativeCircle(
                  size: 250,
                  color: const Color(0xFF8FE3C8).withValues(alpha: 0.22),
                ),
              ),
              Positioned(
                bottom: -140,
                left: -110,
                child: _DecorativeCircle(
                  size: 310,
                  color: const Color(0xFF0F766E).withValues(alpha: 0.08),
                ),
              ),
              content,
            ],
          );
        },
      ),
    );
  }
}

class _LanguageBrandPanel extends StatelessWidget {
  const _LanguageBrandPanel({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: isWide ? null : const BoxConstraints(minHeight: 270),
      padding: EdgeInsets.fromLTRB(
        isWide ? 64 : 28,
        isWide ? 56 : 38,
        isWide ? 64 : 28,
        isWide ? 56 : 36,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3F40), Color(0xFF0F766E)],
        ),
        borderRadius: isWide
            ? const BorderRadius.horizontal(right: Radius.circular(44))
            : const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              ),
              child: const Icon(
                Icons.language_rounded,
                size: 36,
                color: Color(0xFF8FE3C8),
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'Cabinet Médical',
              textAlign: TextAlign.left,
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Une expérience simple,\ndans votre langue.',
              textAlign: isWide ? TextAlign.left : TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 17,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChoicesPanel extends StatelessWidget {
  const _LanguageChoicesPanel({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SafeArea(
      top: !isWide,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 56 : 24,
              isWide ? 48 : 34,
              isWide ? 56 : 24,
              36,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Choisir la langue',
                  textAlign: isWide ? TextAlign.left : TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sélectionnez votre langue pour continuer.',
                  textAlign: isWide ? TextAlign.left : TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.62),
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 30),
                for (final option in const [
                  (Locale('en'), 'English', 'English', 'EN', Color(0xFF2563EB)),
                  (Locale('fr'), 'Français', 'French', 'FR', Color(0xFF0F766E)),
                  (Locale('ar'), 'العربية', 'Arabic', 'AR', Color(0xFFB45309)),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _LanguageOption(
                      locale: option.$1,
                      title: option.$2,
                      subtitle: option.$3,
                      code: option.$4,
                      color: option.$5,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 15,
                      color: colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Votre choix sera mémorisé',
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.48),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.locale,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.color,
  });

  final Locale locale;
  final String title;
  final String subtitle;
  final String code;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => localeController.setLocale(locale),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  code,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.52),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 19,
                  color: Color(0xFF0F766E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: localeController.locale?.languageCode,
      decoration: InputDecoration(
        labelText: context.tr('Langue'),
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.language_rounded),
      ),
      items: [
        DropdownMenuItem(value: 'en', child: Text(context.tr('English'))),
        DropdownMenuItem(value: 'fr', child: Text(context.tr('Français'))),
        DropdownMenuItem(value: 'ar', child: Text(context.tr('العربية'))),
      ],
      onChanged: (code) {
        if (code != null) localeController.setLocale(Locale(code));
      },
    );
  }
}
