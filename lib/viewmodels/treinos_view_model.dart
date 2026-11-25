import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    } on PostgrestException catch (e) {
      mensagemErro = 'Erro no banco: ${e.message}';
      estado = EstadoTela.erro;
    } catch (e) {
      mensagemErro = 'Não foi possível carregar os treinos: $e';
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

  Future<void> excluir(Treino treino) async {
    // TODO(Pedro Lucas): chamar _repositorio.excluir(treino.id!), tirar o item
    //   de `treinos`, preencher `mensagem` ("Treino excluído") e notificar.
    //   Em erro (PostgrestException), preencher `mensagem` com o motivo.
    //   A confirmação ("Tem certeza?") é um AlertDialog na View, não aqui.
    mensagem = 'Excluir ainda não implementado (TODO Pedro Lucas).';
    _notificar();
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
