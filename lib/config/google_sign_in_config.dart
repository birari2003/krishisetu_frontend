class GoogleSignInConfig {
  // Android client ID from Google Cloud Console
  static const String clientId = '1067729183508-qlti1ktoo3vihkunfunrrtuaptmbi1b8.apps.googleusercontent.com';
  
  // Required scopes for Google Sign-In
  static const List<String> scopes = <String>[
    'email',
    'profile',
  ];

  // AppAuth configuration
  static const String redirectUrl = 'com.example.krishisetu:/oauth2redirect';
  static const String discoveryUrl = 'https://accounts.google.com/.well-known/openid-configuration';
  
  // Scopes for AppAuth
  static const List<String> appAuthScopes = <String>[
    'openid',
    'email',
    'profile',
  ];
}
