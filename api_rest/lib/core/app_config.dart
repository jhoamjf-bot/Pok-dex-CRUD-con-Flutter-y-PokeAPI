/// Configuración central de la app.
class AppConfig {
  AppConfig._();

  /// false  -> el equipo se guarda en el dispositivo (funciona sin backend).
  /// true   -> el equipo se guarda en TU API REST (GET/POST/PUT/DELETE con http).
  static const bool useRemoteBackend = false;

  /// URL base de tu API del proyecto formativo.
  /// Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  static const String backendUrl = 'http://10.0.2.2:3000/api';
}
