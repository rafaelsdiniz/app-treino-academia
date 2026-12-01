import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/repositories/preferencias_repository.dart';

/// VIEWMODEL da entrada logo depois do login: decide se mostra a
/// introdução (só na primeira vez de cada usuário neste aparelho).
class EntradaViewModel extends ChangeNotifier {
  EntradaViewModel(this._preferencias, this.usuarioId);

  final PreferenciasRepository _preferencias;
  final String usuarioId;

  /// null enquanto lê a preferência.
  bool? mostrarIntroducao;

  bool _descartado = false;

  Future<void> carregar() async {
    try {
      mostrarIntroducao = !await _preferencias.introducaoVista(usuarioId);
    } catch (_) {
      // Sem acesso ao armazenamento local: segue direto para o app.
      mostrarIntroducao = false;
    }
    _notificar();
  }

  Future<void> concluirIntroducao() async {
    mostrarIntroducao = false;
    _notificar();
    try {
      await _preferencias.marcarIntroducaoVista(usuarioId);
    } catch (_) {
      // Se não gravar, a introdução só aparece de novo no próximo login.
    }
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
