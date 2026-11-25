import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/categoria_exercicio.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';

/// VIEWMODEL do catálogo de exercícios (API wger, requisito 3).
/// Controla os 4 estados: carregando, sucesso, vazio e erro.
class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repositorio);

  final ExercicioRepository _repositorio;

  EstadoTela estado = EstadoTela.carregando;
  List<CategoriaExercicio> categorias = const [];

  /// null = todas as categorias.
  CategoriaExercicio? categoriaSelecionada;
  List<Exercicio> exercicios = const [];
  String? mensagemErro;

  bool _descartado = false;

  // Conta as requisições para ignorar respostas atrasadas quando o usuário
  // troca de categoria rápido (a resposta antiga não pode sobrescrever a nova).
  int _requisicaoAtual = 0;

  Future<void> carregar() async {
    final requisicao = ++_requisicaoAtual;
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      if (categorias.isEmpty) {
        categorias = await _repositorio.listarCategorias();
      }
      final resultado = await _repositorio.listarExercicios(
          categoriaId: categoriaSelecionada?.id);
      if (requisicao != _requisicaoAtual) return;
      exercicios = resultado;
      estado = exercicios.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } on WgerException catch (e) {
      if (requisicao != _requisicaoAtual) return;
      mensagemErro = e.mensagem;
      estado = EstadoTela.erro;
    } catch (e) {
      if (requisicao != _requisicaoAtual) return;
      mensagemErro = 'Erro inesperado ao carregar os exercícios.';
      estado = EstadoTela.erro;
      debugPrint('CatalogoViewModel.carregar: $e');
    }
    _notificar();
  }

  Future<void> selecionarCategoria(CategoriaExercicio? categoria) {
    categoriaSelecionada = categoria;
    return carregar();
  }

  // TODO(Guilherme Valadares): busca por nome (filtro local sobre
  //   `exercicios`, ex.: String busca + getter `exerciciosVisiveis`). Quando a
  //   busca não achar nada, o estado deve ser EstadoTela.vazio.
  // TODO(Guilherme Valadares): paginação "Carregar mais" (offset += 20).

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
