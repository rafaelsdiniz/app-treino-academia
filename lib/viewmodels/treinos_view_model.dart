import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL da lista de treinos (requisitos 5 e 7).
class TreinosViewModel extends ChangeNotifier {
  TreinosViewModel(this._repositorio);

  final TreinoRepository _repositorio;

  EstadoTela estado = EstadoTela.carregando;
  List<Treino> treinos = const [];
  TreinoFiltro filtro = const TreinoFiltro();
  String? mensagemErro;

  /// Mensagem única para SnackBar (mesmo padrão do LoginViewModel).
  String? mensagem;

  bool _descartado = false;

  /// Só a resposta da consulta mais recente vale: se o filtro mudou
  /// enquanto uma consulta antiga estava no ar, ela é descartada.
  int _requisicaoAtual = 0;

  Future<void> carregar() async {
    final requisicao = ++_requisicaoAtual;
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      final resultado = await _repositorio.listar(filtro: filtro);
      if (requisicao != _requisicaoAtual) return;
      treinos = resultado;
      estado = treinos.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (e) {
      if (requisicao != _requisicaoAtual) return;
      mensagemErro = mensagemAmigavel(e, acao: 'carregar os treinos');
      estado = EstadoTela.erro;
    }
    _notificar();
  }

  /// Troca o filtro e consulta o Supabase de novo (requisito 7).
  Future<void> aplicarFiltro(TreinoFiltro novo) {
    _debounce?.cancel();
    filtro = novo;
    return carregar();
  }

  /// true enquanto o banco monta o plano sugerido.
  bool montandoPlano = false;

  /// Cria os 5 treinos do plano sugerido (conta sem treinos) e recarrega.
  Future<void> usarPlanoSugerido() async {
    if (montandoPlano) return;
    montandoPlano = true;
    _notificar();
    try {
      await _repositorio.usarPlanoSugerido();
      mensagem = 'Plano de segunda a sexta pronto. Ajuste do seu jeito!';
    } catch (e) {
      mensagem = mensagemAmigavel(e, acao: 'montar o plano sugerido');
    }
    montandoPlano = false;
    await carregar();
  }

  /// Desliga todos os filtros e volta a listar tudo.
  Future<void> limparFiltros() => aplicarFiltro(const TreinoFiltro());

  /// Espera da busca por texto: só consulta 400 ms depois da última tecla,
  /// para não mandar uma requisição ao Supabase a cada letra digitada.
  static const esperaBusca = Duration(milliseconds: 400);
  Timer? _debounce;

  /// Busca por nome direto na lista (campo acima dos cards).
  void buscar(String texto) {
    _debounce?.cancel();
    _debounce = Timer(esperaBusca, () {
      final novo = filtro.copyWith(busca: texto);
      if (novo != filtro) aplicarFiltro(novo);
    });
  }

  /// Ids dos treinos sendo excluídos agora (a View desabilita o item).
  final Set<int> excluindo = {};

  /// Exclui no Supabase e tira o item da lista sem recarregar tudo.
  /// A confirmação ("Tem certeza?") é um AlertDialog na View, não aqui.
  Future<void> excluir(Treino treino) async {
    final id = treino.id;
    if (id == null || excluindo.contains(id)) return; // duplo toque
    excluindo.add(id);
    _notificar();
    try {
      await _repositorio.excluir(id);
      treinos = treinos.where((t) => t.id != id).toList();
      if (treinos.isEmpty) estado = EstadoTela.vazio;
      mensagem = 'Treino "${treino.nome}" excluído.';
    } catch (e) {
      mensagem = mensagemAmigavel(e, acao: 'excluir o treino');
    } finally {
      excluindo.remove(id);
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
    _debounce?.cancel();
    _descartado = true;
    super.dispose();
  }
}
