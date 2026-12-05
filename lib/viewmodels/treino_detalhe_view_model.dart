import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL do detalhe de um treino: os dados do treino e a lista de
/// exercícios dele (cadastrar e editar ficam no formulário; excluir, aqui).
/// Exercício ligado à wger pode ser aberto no catálogo para ver como faz.
class TreinoDetalheViewModel extends ChangeNotifier {
  TreinoDetalheViewModel(
    this._treinos,
    this._exercicios, {
    required this.treino,
    this._catalogo,
  });

  final TreinoRepository _treinos;
  final ExercicioDoTreinoRepository _exercicios;

  /// Sem ele (testes), o atalho para o catálogo não aparece.
  final ExercicioRepository? _catalogo;

  Treino treino;
  EstadoTela estado = EstadoTela.carregando;
  List<ExercicioDoTreino> exercicios = const [];
  String? mensagemErro;

  /// Mensagem única para SnackBar.
  String? mensagem;

  /// Ids dos exercícios sendo excluídos agora (a View desabilita o item).
  final Set<int> excluindo = {};
  bool excluindoTreino = false;

  /// Id do exercício cujo detalhe está sendo buscado na wger agora.
  int? abrindoNoCatalogo;

  /// Exercícios da wger ligados aos deste treino, pelo id da wger. Vão
  /// chegando depois da lista (a foto aparece quando o seu chega).
  final Map<int, Exercicio> doCatalogo = {};

  bool _descartado = false;

  int get _id => treino.id!;

  /// Recarrega o treino (pode ter sido editado) e os exercícios dele.
  Future<void> carregar() async {
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      final resultados = await Future.wait([
        _treinos.buscar(_id),
        _exercicios.listar(_id),
      ]);
      treino = resultados[0] as Treino;
      exercicios = resultados[1] as List<ExercicioDoTreino>;
      estado = exercicios.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (e) {
      mensagemErro = mensagemAmigavel(e, acao: 'carregar o treino');
      estado = EstadoTela.erro;
    }
    _notificar();
    unawaited(_carregarDoCatalogo());
  }

  /// Busca na wger (em paralelo) os exercícios ligados que ainda não
  /// chegaram. Se um falhar, o cartão dele só fica sem foto.
  Future<void> _carregarDoCatalogo() async {
    final catalogo = _catalogo;
    if (catalogo == null) return;
    final faltando = {
      for (final e in exercicios)
        if (e.wgerExercicioId != null && !doCatalogo.containsKey(e.wgerExercicioId))
          e.wgerExercicioId!,
    };
    await Future.wait(faltando.map((id) async {
      try {
        final encontrado = await catalogo.buscarPorId(id);
        if (encontrado != null) doCatalogo[id] = encontrado;
      } catch (_) {
        return; // sem internet ou wger fora: segue sem a foto
      }
      _notificar();
    }));
  }

  Future<void> excluirExercicio(ExercicioDoTreino exercicio) async {
    final id = exercicio.id;
    if (id == null || excluindo.contains(id)) return; // duplo toque
    excluindo.add(id);
    _notificar();
    try {
      await _exercicios.excluir(id);
      exercicios = exercicios.where((e) => e.id != id).toList();
      if (exercicios.isEmpty) estado = EstadoTela.vazio;
      mensagem = '"${exercicio.nome}" removido do treino.';
    } catch (e) {
      mensagem = mensagemAmigavel(e, acao: 'remover o exercício');
    } finally {
      excluindo.remove(id);
      _notificar();
    }
  }

  /// Tem como abrir este exercício no catálogo da wger?
  bool temNoCatalogo(ExercicioDoTreino exercicio) =>
      _catalogo != null && exercicio.wgerExercicioId != null;

  /// Busca na wger o exercício ligado a [exercicio]. Devolve null (com
  /// mensagem) se der erro; a View é quem navega para o detalhe.
  Future<Exercicio?> buscarNoCatalogo(ExercicioDoTreino exercicio) async {
    final wgerId = exercicio.wgerExercicioId;
    final catalogo = _catalogo;
    if (wgerId == null || catalogo == null) return null;
    final jaCarregado = doCatalogo[wgerId];
    if (jaCarregado != null) return jaCarregado;
    if (abrindoNoCatalogo != null) return null; // duplo toque
    abrindoNoCatalogo = exercicio.id;
    _notificar();
    try {
      final encontrado = await catalogo.buscarPorId(wgerId);
      if (encontrado == null) {
        mensagem = 'Este exercício não está mais disponível na wger.';
      } else {
        doCatalogo[wgerId] = encontrado;
      }
      return encontrado;
    } on WgerException catch (e) {
      mensagem = e.mensagem;
      return null;
    } catch (e) {
      mensagem = mensagemAmigavel(e, acao: 'abrir o exercício');
      return null;
    } finally {
      abrindoNoCatalogo = null;
      _notificar();
    }
  }

  /// Exclui o treino inteiro (os exercícios saem junto pelo cascade).
  /// Retorna true se deu certo, para a View fechar a tela.
  Future<bool> excluirTreino() async {
    if (excluindoTreino) return false;
    excluindoTreino = true;
    _notificar();
    try {
      await _treinos.excluir(_id);
      return true;
    } catch (e) {
      mensagem = mensagemAmigavel(e, acao: 'excluir o treino');
      return false;
    } finally {
      excluindoTreino = false;
      _notificar();
    }
  }

  String? consumirMensagem() {
    final texto = mensagem;
    mensagem = null;
    return texto;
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
