abstract class AppConfig {
  static const String backendBaseUrl = String.fromEnvironment(
    'VIDDROP_API_URL',
    defaultValue: 'https://dimaserlan.my.id/downloader',
  );

  static const String hmacSecret = String.fromEnvironment(
    'VIDDROP_HMAC_SECRET',
    defaultValue: 'vd_prod_9f8e7d6c5b4a3210fedcba9876543210',
  );
}

