import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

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

  // Os limites são os mesmos dos CHECKs de supabase/schema.sql: a tela
  // avisa antes, e o banco garante mesmo que alguém pule a validação.
  static const nomeMinimo = 2;
  static const nomeMaximo = 80;
  static const duracaoMinima = 5;
  static const duracaoMaxima = 300;
  static const observacoesMaximo = 500;

  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Informe o nome do treino.';
    final tamanho = nome.runes.length;
    if (tamanho < nomeMinimo) {
      return 'O nome precisa ter pelo menos $nomeMinimo caracteres.';
    }
    if (tamanho > nomeMaximo) {
      return 'O nome pode ter no máximo $nomeMaximo caracteres.';
    }
    return null;
  }

  String? validarDuracao(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe a duração em minutos.';
    final minutos = int.tryParse(texto, radix: 10);
    if (minutos == null) return 'Use só números inteiros.';
    if (minutos < duracaoMinima || minutos > duracaoMaxima) {
      return 'A duração deve ficar entre $duracaoMinima e $duracaoMaxima minutos.';
    }
    return null;
  }

  String? validarObservacoes(String? valor) {
    if ((valor?.trim().runes.length ?? 0) > observacoesMaximo) {
      return 'As observações podem ter no máximo $observacoesMaximo caracteres.';
    }
    return null;
  }

  /// Grava no Supabase. Retorna true se deu certo (a View então faz
  /// Navigator.pop(context, true) para a lista recarregar).
  Future<bool> salvar(Treino treino) async {
    if (salvando) return false; // evita gravar duas vezes no duplo toque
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
      mensagemErro = mensagemAmigavel(e, acao: 'salvar o treino');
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
