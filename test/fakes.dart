import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';

/// Os repositories pedem um SupabaseClient no construtor; os falsos nunca
/// o usam. Sem timer de renovação do token (atrapalha os testes de tela).
SupabaseClient _clienteFalso() => SupabaseClient(
    'http://localhost', 'chave-falsa',
    authOptions: const AuthClientOptions(autoRefreshToken: false));

/// TreinoRepository em memória para os testes: não acessa a internet.
class TreinoRepositoryFalso extends TreinoRepository {
  TreinoRepositoryFalso([List<Treino> iniciais = const []])
      : treinos = [...iniciais],
        super(_clienteFalso());

  final List<Treino> treinos;

  /// Quando preenchido, todas as operações lançam este erro.
  Object? erro;

  int _proximoId = 100;
  final List<String> chamadas = [];
  TreinoFiltro? ultimoFiltro;

  void _talvezFalhar() {
    if (erro != null) throw erro!;
  }

  @override
  Future<List<Treino>> listar(
      {TreinoFiltro filtro = const TreinoFiltro()}) async {
    chamadas.add('listar');
    ultimoFiltro = filtro;
    _talvezFalhar();
    // Imita o que o Supabase faria com os filtros da consulta.
    final busca = filtro.busca.trim().toLowerCase();
    return treinos
        .where((t) => busca.isEmpty || t.nome.toLowerCase().contains(busca))
        .where((t) =>
            filtro.grupoMuscular == null ||
            t.grupoMuscular == filtro.grupoMuscular)
        .where((t) => filtro.diaSemana == null || t.diaSemana == filtro.diaSemana)
        .toList();
  }

  @override
  Future<void> usarPlanoSugerido() async {
    chamadas.add('plano sugerido');
    _talvezFalhar();
    if (treinos.isNotEmpty) return;
    for (var dia = 1; dia <= 5; dia++) {
      treinos.add(Treino(
        id: _proximoId++,
        nome: 'Treino $dia',
        grupoMuscular: GrupoMuscular.corpoInteiro,
        diaSemana: dia,
        quantidadeExercicios: 5,
      ));
    }
  }

  @override
  Future<Treino> buscar(int id) async {
    chamadas.add('buscar $id');
    _talvezFalhar();
    return treinos.firstWhere((t) => t.id == id);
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

/// ExercicioDoTreinoRepository em memória.
class ExercicioDoTreinoRepositoryFalso extends ExercicioDoTreinoRepository {
  ExercicioDoTreinoRepositoryFalso([List<ExercicioDoTreino> iniciais = const []])
      : exercicios = [...iniciais],
        super(_clienteFalso());

  final List<ExercicioDoTreino> exercicios;
  final List<String> chamadas = [];

  /// Quando preenchido, todas as operações lançam este erro.
  Object? erro;
  int _proximoId = 500;

  void _talvezFalhar() {
    if (erro != null) throw erro!;
  }

  @override
  Future<List<ExercicioDoTreino>> listar(int treinoId) async {
    chamadas.add('listar $treinoId');
    _talvezFalhar();
    return exercicios.where((e) => e.treinoId == treinoId).toList()
      ..sort((a, b) => a.ordem.compareTo(b.ordem));
  }

  @override
  Future<ExercicioDoTreino> criar(ExercicioDoTreino exercicio) async {
    chamadas.add('criar');
    _talvezFalhar();
    // Como o repository de verdade: vai para o fim do treino.
    final ordens = exercicios
        .where((e) => e.treinoId == exercicio.treinoId)
        .map((e) => e.ordem);
    final novo = exercicio.copyWith(
      id: _proximoId++,
      ordem: ordens.isEmpty ? 0 : ordens.reduce((a, b) => a > b ? a : b) + 1,
    );
    exercicios.add(novo);
    return novo;
  }

  @override
  Future<ExercicioDoTreino> atualizar(ExercicioDoTreino exercicio) async {
    chamadas.add('atualizar ${exercicio.id}');
    _talvezFalhar();
    final i = exercicios.indexWhere((e) => e.id == exercicio.id);
    exercicios[i] = exercicio;
    return exercicio;
  }

  @override
  Future<void> excluir(int id) async {
    chamadas.add('excluir $id');
    _talvezFalhar();
    exercicios.removeWhere((e) => e.id == id);
  }
}

/// PerfilRepository em memória.
class PerfilRepositoryFalso extends PerfilRepository {
  PerfilRepositoryFalso([Perfil? inicial]) : super(_clienteFalso()) {
    if (inicial != null) perfis[inicial.id] = inicial;
  }

  final Map<String, Perfil> perfis = {};
  Object? erro;

  @override
  Future<Perfil?> buscar(String usuarioId) async {
    if (erro != null) throw erro!;
    return perfis[usuarioId];
  }

  @override
  Future<Perfil> salvar(Perfil perfil) async {
    if (erro != null) throw erro!;
    return perfis[perfil.id] = perfil;
  }
}
