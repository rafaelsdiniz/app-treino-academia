import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/services/auth_service.dart';

/// VIEWMODEL: guarda o estado da tela de login e as regras
/// (validação, tratamento de erros). Não conhece widgets.
/// Código do tutorial da Aula 13, com o import ajustado.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._auth);

  final AuthService _auth;

  bool ocupado = false;
  bool modoCadastro = false;
  bool manterConectado = true;
  String? mensagem;

  bool _descartado = false;

  void alternarModo() {
    modoCadastro = !modoCadastro;
    _notificar();
  }

  void alterarManterConectado(bool valor) {
    manterConectado = valor;
    _notificar();
  }

  /// Entra ou cadastra, conforme o modo atual.
  Future<void> enviar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final nomeLimpo = nome.trim();
    final emailLimpo = email.trim();
    if (emailLimpo.isEmpty ||
        senha.length < 6 ||
        (modoCadastro && nomeLimpo.isEmpty)) {
      mensagem = 'Informe os dados. A senha deve ter pelo menos 6 caracteres.';
      _notificar();
      return;
    }
    // Mesmo limite do CHECK de perfis.nome (char_length conta runes).
    final tamanhoNome = nomeLimpo.runes.length;
    if (modoCadastro && (tamanhoNome < 2 || tamanhoNome > 80)) {
      mensagem = 'O nome deve ter de 2 a 80 caracteres.';
      _notificar();
      return;
    }
    await _executar(() async {
      await _auth.salvarManterConectado(manterConectado);
      if (modoCadastro) {
        final logado = await _auth.cadastrar(
            nome: nomeLimpo, email: emailLimpo, senha: senha);
        if (!logado) {
          mensagem = 'Cadastro feito! Confirme o e-mail antes de entrar.';
        }
      } else {
        await _auth.entrar(email: emailLimpo, senha: senha);
      }
    });
  }

  Future<void> entrarComGoogle() => _executar(() async {
        await _auth.salvarManterConectado(manterConectado);
        await _auth.entrarComGoogle();
      });

  /// A View lê a mensagem uma única vez para exibir o SnackBar.
  String? consumirMensagem() {
    final texto = mensagem;
    mensagem = null;
    return texto;
  }

  /// Mostra o progresso, executa a ação e converte erros em mensagem.
  Future<void> _executar(Future<void> Function() acao) async {
    ocupado = true;
    mensagem = null;
    _notificar();
    try {
      await acao();
    } on AuthException catch (e) {
      mensagem = e.message;
    } catch (e) {
      mensagem = 'Não foi possível concluir: $e';
    } finally {
      ocupado = false;
      _notificar();
    }
  }

  // Após o login a tela sai de cena e o ViewModel é descartado;
  // evita notificar um objeto que já foi descartado.
  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
