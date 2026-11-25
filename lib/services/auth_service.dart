import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// SERVICE: único ponto do app que conversa com o Supabase Auth
/// e com o armazenamento local (SharedPreferences).
///
/// Adaptado do tutorial "Login no Supabase com Conta Google" (Aula 13);
/// lá ele fica em models/, aqui fica em services/ para seguir a estrutura
/// pedida no requisito 2.
class AuthService {
  AuthService({GoTrueClient? auth})
      : _auth = auth ?? Supabase.instance.client.auth;

  final GoTrueClient _auth;

  /// Endereço para onde o Supabase devolve o usuário após o Google
  /// ou a confirmação de e-mail. Deve estar em Redirect URLs no Supabase.
  /// - Android: deep link (igual ao AndroidManifest.xml).
  /// - Navegador: o próprio endereço do app (ex.: http://localhost:3000).
  static const deepLinkAndroid = 'br.edu.unitins.apptreino://login-callback/';
  static String get retornoApp => kIsWeb ? Uri.base.origin : deepLinkAndroid;
  static const _chaveManterConectado = 'manter_conectado';

  Stream<AuthState> get mudancas => _auth.onAuthStateChange;
  User? get usuarioAtual => _auth.currentUser;

  Future<void> entrar({required String email, required String senha}) async {
    await _auth.signInWithPassword(email: email, password: senha);
  }

  /// Retorna true se o cadastro já iniciou uma sessão
  /// (false quando é preciso confirmar o e-mail antes de entrar).
  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final resposta = await _auth.signUp(
      email: email,
      password: senha,
      data: {'full_name': nome},
      emailRedirectTo: retornoApp,
    );
    return resposta.session != null;
  }

  Future<void> entrarComGoogle() async {
    await _auth.signInWithOAuth(OAuthProvider.google, redirectTo: retornoApp);
  }

  Future<void> sair() async {
    await _auth.signOut();
  }

  // ---------- "Manter-me conectado" ----------

  Future<void> salvarManterConectado(bool valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveManterConectado, valor);
  }

  /// Chamado ao abrir o app: se o usuário desmarcou a opção,
  /// encerra a sessão que o Supabase restaurou automaticamente.
  Future<void> aplicarManterConectado() async {
    final prefs = await SharedPreferences.getInstance();
    final manter = prefs.getBool(_chaveManterConectado) ?? true;
    // No navegador, a volta do Google recarrega a página com ?code=...
    // Nesse caso o login acabou de acontecer: não pode ser desfeito.
    final voltandoDoLogin =
        kIsWeb && Uri.base.queryParameters.containsKey('code');
    if (!manter && !voltandoDoLogin) await sair();
  }
}
