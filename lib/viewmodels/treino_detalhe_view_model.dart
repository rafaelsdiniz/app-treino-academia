import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL do detalhe de um treino: os dados do treino e a lista de
/// exercícios dele (cadastrar e editar ficam no formulário; excluir, aqui).
class TreinoDetalheViewModel extends ChangeNotifier {
  TreinoDetalheViewModel(this._treinos, this._exercicios, {required this.treino});

  final TreinoRepository _treinos;
  final ExercicioDoTreinoRepository _exercicios;

  Treino treino;
  EstadoTela estado = EstadoTela.carregando;
  List<ExercicioDoTreino> exercicios = const [];
  String? mensagemErro;

  /// Mensagem única para SnackBar.
  String? mensagem;

  /// Ids dos exercícios sendo excluídos agora (a View desabilita o item).
  final Set<int> excluindo = {};
  bool excluindoTreino = false;

  bool _descartado = false;

  int get _id => treino.id!;

  /// Ordem do próximo exercício adicionado (vai para o fim da lista).
  int get proximaOrdem =>
      exercicios.isEmpty ? 0 : exercicios.last.ordem + 1;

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
