import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/services/auth_service.dart';

/// VIEW: dados do usuário logado e logout (requisito 4).
/// Sem ViewModel, como a HomePage do tutorial: só exibe dados e um botão.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key, required this.usuario, required this.auth});

  final User usuario;
  final AuthService auth;

  String get _primeiroNome {
    final dados = usuario.userMetadata ?? {};
    final nome = (dados['full_name'] ??
            dados['name'] ??
            usuario.email?.split('@').first ??
            'usuário')
        .toString();
    return nome.trim().split(' ').first;
  }

  String? get _foto => usuario.userMetadata?['avatar_url'] as String?;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Perfil')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 42,
                  foregroundImage: _foto == null ? null : NetworkImage(_foto!),
                  child: const Icon(Icons.person, size: 43),
                ),
                const SizedBox(height: 20),
                Text(
                  'Bem-vindo(a), $_primeiroNome!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(usuario.email ?? '', textAlign: TextAlign.center),
                const SizedBox(height: 28),
                // TODO(João Vitor Araújo): mais itens de perfil se fizer sentido
                //   (ex.: quantos treinos cadastrados, tema claro/escuro).
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, Rotas.sobre),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Sobre o app'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: auth.sair,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair da conta'),
                ),
              ],
            ),
          ),
        ),
      );
}
