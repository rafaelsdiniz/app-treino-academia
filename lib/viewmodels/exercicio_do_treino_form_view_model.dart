import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL do formulário de um exercício do treino. As validações
/// seguem os CHECKs de exercicios_do_treino no supabase/schema.sql.
class ExercicioDoTreinoFormViewModel extends ChangeNotifier {
  ExercicioDoTreinoFormViewModel(this._repositorio, {required this.inicial});

  final ExercicioDoTreinoRepository _repositorio;

  /// Exercício a editar, ou um rascunho (sem id) com o treino e a ordem
  /// de um exercício novo.
  final ExercicioDoTreino inicial;

  bool get editando => inicial.id != null;

  bool salvando = false;
  String? mensagemErro;
  bool _descartado = false;

  static const nomeMaximo = 120;
  static const seriesMaximo = 20;
  static const repeticoesMaximo = 100;
  static const cargaMaxima = 1000;

  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Informe o nome do exercício.';
    if (nome.runes.length < 2) return 'O nome precisa de pelo menos 2 letras.';
    if (nome.runes.length > nomeMaximo) {
      return 'O nome pode ter no máximo $nomeMaximo caracteres.';
    }
    return null;
  }

  String? validarSeries(String? valor) =>
      _inteiroEntre(valor, 1, seriesMaximo, 'séries');

  String? validarRepeticoes(String? valor) =>
      _inteiroEntre(valor, 1, repeticoesMaximo, 'repetições');

  /// Carga é opcional; aceita vírgula ou ponto (ex.: 12,5).
  String? validarCarga(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return null;
    final carga = lerCarga(texto);
    if (carga == null) return 'Use um número, como 20 ou 12,5.';
    if (carga < 0 || carga > cargaMaxima) {
      return 'A carga deve ficar entre 0 e $cargaMaxima kg.';
    }
    return null;
  }

  static double? lerCarga(String texto) =>
      double.tryParse(texto.trim().replaceAll(',', '.'));

  String? _inteiroEntre(String? valor, int minimo, int maximo, String campo) {
    final numero = int.tryParse(valor?.trim() ?? '');
    if (numero == null) return 'Informe as $campo.';
    if (numero < minimo || numero > maximo) {
      return 'As $campo devem ficar entre $minimo e $maximo.';
    }
    return null;
  }

  /// Grava no Supabase. Retorna true se deu certo.
  Future<bool> salvar(ExercicioDoTreino exercicio) async {
    if (salvando) return false; // evita gravar duas vezes no duplo toque
    salvando = true;
    mensagemErro = null;
    _notificar();
    try {
      if (editando) {
        await _repositorio.atualizar(exercicio.copyWith(id: inicial.id));
      } else {
        await _repositorio.criar(exercicio);
      }
      return true;
    } catch (e) {
      mensagemErro = mensagemAmigavel(e, acao: 'salvar o exercício');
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
