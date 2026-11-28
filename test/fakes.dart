import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';

/// TreinoRepository em memória para os testes: não acessa a internet.
/// O SupabaseClient falso só existe porque o construtor pede um.
class TreinoRepositoryFalso extends TreinoRepository {
  TreinoRepositoryFalso([List<Treino> iniciais = const []])
      : treinos = [...iniciais],
        super(SupabaseClient('http://localhost', 'chave-falsa',
            // sem timer de renovação do token (atrapalha os testes de tela)
            authOptions: const AuthClientOptions(autoRefreshToken: false)));

  final List<Treino> treinos;

  /// Quando preenchido, todas as operações lançam este erro.
  Object? erro;

  int _proximoId = 100;
  final List<String> chamadas = [];

  void _talvezFalhar() {
    if (erro != null) throw erro!;
  }

  @override
  Future<List<Treino>> listar(
      {TreinoFiltro filtro = const TreinoFiltro()}) async {
    chamadas.add('listar');
    _talvezFalhar();
    return List.of(treinos);
  }

  @override
  Future<Treino> criar(Treino treino) async {
    chamadas.add('criar');
    _talvezFalhar();
    final novo = treino.copyWith(id: _proximoId++);
    treinos.add(novo);
    return novo;
  }

  @override
  Future<Treino> atualizar(Treino treino) async {
    chamadas.add('atualizar ${treino.id}');
    _talvezFalhar();
    final i = treinos.indexWhere((t) => t.id == treino.id);
    treinos[i] = treino;
    return treino;
  }

  @override
  Future<void> excluir(int id) async {
    chamadas.add('excluir $id');
    _talvezFalhar();
    treinos.removeWhere((t) => t.id == id);
  }
}
