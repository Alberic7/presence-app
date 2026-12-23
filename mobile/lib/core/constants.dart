class AppConstants {
  AppConstants._();

  static const String appName = 'Gestion des présences';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int otpLength = 6;
  static const Duration otpValidity = Duration(minutes: 5);
  static const String loginEndpoint = '/login';
  static const String logoutEndpoint = '/logout';
  static const String meEndpoint = '/me';
  static const String otpSendEndpoint = '/otp/send';
  static const String otpVerifyEndpoint = '/otp/verify';
  static const String dashboardEtudiantEndpoint = '/dashboard/etudiant';
  static const String seancesEndpoint = '/seances';
  static const String mesPresencesEndpoint = '/mes-presences';
  static const String appareilsEndpoint = '/appareils';
  static const String dashboardEnseignantEndpoint = '/dashboard/enseignant';
  static const String dashboardAdminEndpoint = '/dashboard/admin';
  static const String coursEndpoint = '/cours';
  static const String etudiantsEndpoint = '/etudiants';
  static const String sallesEndpoint = '/salles';
  static const String filieresEndpoint = '/filieres';
  static const String enseignantsEndpoint = '/enseignants';
  static const String importEndpoint = '/import/emploi-temps';
}
