
class AppConstants {
  AppConstants._();

  static const String appName = 'Gestion des présences';

  // Adresse de l'API Laravel
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  // Délais de communication
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Authentification OTP
  static const int otpLength = 6;
  static const Duration otpValidity = Duration(minutes: 5);

  // Routes API
  static const String loginEndpoint = '/login';
  static const String logoutEndpoint = '/logout';
  static const String meEndpoint = '/me';
  static const String otpSendEndpoint = '/otp/send';
  static const String otpVerifyEndpoint = '/otp/verify';
}
