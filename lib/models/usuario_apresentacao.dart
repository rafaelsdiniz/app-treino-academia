import 'package:supabase_flutter/supabase_flutter.dart' show User;

/// Dados do usuário logado prontos para exibir na tela (Perfil e Painel
/// usam os dois igual, sem duplicar a leitura do userMetadata).
extension UsuarioApresentacao on User {
  String get primeiroNome {
    final dados = userMetadata ?? {};
    final nome = (dados['full_name'] ?? dados['name'] ?? email?.split('@').first ?? 'usuário')
        .toString();
    return nome.trim().split(' ').first;
  }

  String? get fotoUrl => userMetadata?['avatar_url'] as String?;
}
