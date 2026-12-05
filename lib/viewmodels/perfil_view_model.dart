import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL da tela de perfil: carrega o perfil do usuário logado.
/// Se a conta ainda não tem perfil gravado, mostra um com o [nomePadrao]
/// (vindo do login) até o usuário salvar o dele. Também faz o logout.
class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(this._repositorio, this._auth,
      {required this.usuarioId, required this.nomePadrao});

  final PerfilRepository _repositorio;
  final AuthService _auth;
  final String usuarioId;
  final String nomePadrao;

  EstadoTela estado = EstadoTela.carregando;
  late Perfil perfil = Perfil(id: usuarioId, nome: nomePadrao);
  String? mensagemErro;
  bool _descartado = false;

  /// Encerra a sessão; o AuthGate percebe e volta para o login.
  Future<void> sair() => _auth.sair();

  Future<void> carregar() async {
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      perfil = await _repositorio.buscar(usuarioId) ??
          Perfil(id: usuarioId, nome: nomePadrao);
      estado = EstadoTela.sucesso;
    } catch (e) {
      mensagemErro = mensagemAmigavel(e, acao: 'carregar o perfil');
      estado = EstadoTela.erro;
    }
    _notificar();
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
