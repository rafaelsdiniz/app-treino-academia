/// Chaves do Supabase lidas em tempo de compilação (requisito 6).
///
/// Os valores NÃO ficam no código nem no repositório. Eles chegam pelo
/// comando de execução:
///
///   flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json
///
/// O arquivo env.json está no .gitignore; o modelo versionado é o
/// env.example.json. Use sempre a Publishable key (nunca a secret/service_role).
class Env {
  Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// true quando as duas chaves foram informadas e não são o texto de exemplo.
  static bool get configurado =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      !supabaseUrl.contains('COLE_AQUI') &&
      !supabasePublishableKey.contains('COLE_AQUI');
}
