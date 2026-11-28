import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';

import 'package:app_treino_academia/viewmodels/mensagem_falha_treino.dart';

/// VIEWMODEL do formulário de cadastro/edição de treino (requisitos 1 e 5).
/// As regras de validação ficam aqui; a View só liga os validators.
class TreinoFormViewModel extends ChangeNotifier {
  TreinoFormViewModel(this._repositorio, {this.original});

  final TreinoRepository _repositorio;

  /// null = cadastro novo; preenchido = edição.
  final Treino? original;

  bool get editando => original != null;

  bool salvando = false;
  String? mensagemErro;

  bool _descartado = false;

  // ---------- Validações (usadas no TextFormField.validator) ----------

  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Informe o nome do treino.';
    if (nome.runes.length < 2 || nome.runes.length > 80) {
      return 'Use de 2 a 80 caracteres.';
    }
    return null;
  }

  String? validarDuracao(String? valor) {
    final minutos = int.tryParse(valor?.trim() ?? '', radix: 10);
    if (minutos == null || minutos < 5 || minutos > 300) {
      return 'Informe um número inteiro de 5 a 300 minutos.';
    }
    return null;
  }

  String? validarObservacoes(String? valor) {
    if ((valor?.trim().runes.length ?? 0) > 500) {
      return 'Use até 500 caracteres nas observações.';
    }
    return null;
  }

  /// Grava no Supabase. Retorna true se deu certo (a View então faz
  /// Navigator.pop(context, true) para a lista recarregar).
  Future<bool> salvar(Treino treino) async {
    if (salvando) return false;
    salvando = true;
    mensagemErro = null;
    _notificar();
    try {
      if (editando) {
        await _repositorio.atualizar(treino.copyWith(id: original!.id));
      } else {
        await _repositorio.criar(treino);
      }
      return true;
    } catch (e) {
      mensagemErro = mensagemFalhaTreino(e, 'salvar o treino');
      return false;
    } finally {
      salvando = false;
      _notificar();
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
