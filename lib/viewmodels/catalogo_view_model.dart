import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/categoria_exercicio.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';

/// VIEWMODEL do catálogo de exercícios (API wger, requisito 3).
/// Controla os 4 estados: carregando, sucesso, vazio e erro.
class CatalogoViewModel extends ChangeNotifier {
  /// [rotuloInicial]: categoria já selecionada ao abrir (ex.: "Costas",
  /// quando o catálogo é aberto por um treino de costas).
  CatalogoViewModel(this._repositorio, {String? rotuloInicial})
      : _rotuloPendente = rotuloInicial;

  /// Aplicado uma vez, assim que as categorias chegam da API.
  String? _rotuloPendente;

  static const tamanhoPagina = 20;

  final ExercicioRepository _repositorio;

  EstadoTela estado = EstadoTela.carregando;
  List<CategoriaExercicio> categorias = const [];

  /// null = todas as categorias.
  CategoriaExercicio? categoriaSelecionada;

  /// Tudo o que já foi baixado da API (todas as páginas carregadas).
  List<Exercicio> exercicios = const [];
  String? mensagemErro;

  /// Texto da busca por nome (filtro local sobre [exercicios]).
  String busca = '';

  /// A API ainda tem mais páginas para baixar?
  bool temMais = false;
  bool carregandoMais = false;

  /// Mensagem de falha ao carregar mais (a lista já carregada continua).
  String? erroCarregarMais;

  int _offset = 0;
  bool _descartado = false;

  // Conta as requisições para ignorar respostas atrasadas quando o usuário
  // troca de categoria rápido (a resposta antiga não pode sobrescrever a nova).
  int _requisicaoAtual = 0;

  /// Exercícios que passam pela busca por nome.
  List<Exercicio> get exerciciosVisiveis {
    final termo = busca.trim().toLowerCase();
    if (termo.isEmpty) return exercicios;
    return exercicios
        .where((e) => e.nome.toLowerCase().contains(termo))
        .toList();
  }

  Future<void> carregar() async {
    final requisicao = ++_requisicaoAtual;
    estado = EstadoTela.carregando;
    mensagemErro = null;
    erroCarregarMais = null;
    carregandoMais = false;
    _offset = 0;
    _notificar();
    try {
      if (categorias.isEmpty) {
        categorias = await _repositorio.listarCategorias();
      }
      final rotulo = _rotuloPendente;
      if (rotulo != null) {
        _rotuloPendente = null;
        categoriaSelecionada =
            categorias.where((c) => c.rotulo == rotulo).firstOrNull;
      }
      final pagina = await _repositorio.listarExercicios(
        categoriaId: categoriaSelecionada?.id,
        limite: tamanhoPagina,
      );
      if (requisicao != _requisicaoAtual) return;
      exercicios = pagina.itens;
      temMais = pagina.temMais;
      _offset = pagina.recebidos;
      _atualizarEstado();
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

  /// Busca por nome, sem nova chamada à API. Sem resultado = estado vazio.
  void buscar(String texto) {
    busca = texto;
    // Só mexe no estado se a lista já foi carregada com sucesso.
    if (estado == EstadoTela.sucesso || estado == EstadoTela.vazio) {
      _atualizarEstado();
    }
    _notificar();
  }

  void limparBusca() => buscar('');

  /// Baixa a próxima página e junta no fim da lista.
  Future<void> carregarMais() async {
    if (carregandoMais || !temMais || estado == EstadoTela.carregando) return;
    final requisicao = _requisicaoAtual;
    carregandoMais = true;
    erroCarregarMais = null;
    _notificar();
    try {
      final pagina = await _repositorio.listarExercicios(
        categoriaId: categoriaSelecionada?.id,
        limite: tamanhoPagina,
        offset: _offset,
      );
      // Mudou a categoria durante a espera: descarta esta página.
      if (requisicao != _requisicaoAtual) return;
      exercicios = [...exercicios, ...pagina.itens];
      temMais = pagina.temMais;
      _offset += pagina.recebidos;
      _atualizarEstado();
    } on WgerException catch (e) {
      if (requisicao != _requisicaoAtual) return;
      erroCarregarMais = e.mensagem;
    } catch (e) {
      if (requisicao != _requisicaoAtual) return;
      erroCarregarMais = 'Erro inesperado ao carregar mais exercícios.';
      debugPrint('CatalogoViewModel.carregarMais: $e');
    }
    carregandoMais = false;
    _notificar();
  }

  void _atualizarEstado() {
    estado =
        exerciciosVisiveis.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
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
