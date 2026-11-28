import 'package:flutter/foundation.dart';
import 'package:app_treino_academia/viewmodels/mensagem_falha_treino.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';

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

  Future<void> carregar() async {
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      treinos = await _repositorio.listar(filtro: filtro);
      estado = treinos.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (e) {
      mensagemErro = mensagemFalhaTreino(e, 'carregar os treinos');
      estado = EstadoTela.erro;
    }
    _notificar();
  }

  /// Troca o filtro e consulta o Supabase de novo (requisito 7).
  Future<void> aplicarFiltro(TreinoFiltro novo) {
    filtro = novo;
    return carregar();
  }

  // TODO(João Vitor Araújo): limparFiltros() e, na busca por texto, esperar
  //   ~400 ms depois da última tecla (debounce com Timer) antes de consultar.

  final _excluindo = <int>{};

  bool excluindo(Treino treino) => _excluindo.contains(treino.id);

  Future<void> excluir(Treino treino) async {
    final id = treino.id;
    if (id == null || !_excluindo.add(id)) return;
    _notificar();
    try {
      await _repositorio.excluir(id);
      treinos = treinos.where((item) => item.id != id).toList();
      if (estado == EstadoTela.sucesso && treinos.isEmpty) {
        estado = EstadoTela.vazio;
      }
      mensagem = 'Treino excluído.';
    } catch (e) {
      mensagem = mensagemFalhaTreino(e, 'excluir o treino');
    } finally {
      _excluindo.remove(id);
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
