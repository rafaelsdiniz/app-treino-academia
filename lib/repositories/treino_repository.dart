import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';

/// REPOSITORY: CRUD da tabela public.treinos no Supabase (requisito 5).
///
/// É a ÚNICA classe que monta consultas na tabela treinos. O SupabaseClient
/// faz o papel de "service" (é ele que faz o HTTP com o Supabase). Views e
/// ViewModels nunca usam Supabase.instance diretamente.
///
/// Os dados são compartilhados: NÃO filtre por usuário. Quem garante que só
/// usuários logados acessam é o RLS (supabase/schema.sql).
class TreinoRepository {
  TreinoRepository(this._supabase);

  final SupabaseClient _supabase;

  static const tabela = 'treinos';

  /// Lista os treinos aplicando os filtros NA CONSULTA (requisito 7).
  ///
  /// Já vem pronto na base para que o João possa trabalhar nos filtros
  /// sem esperar o restante do CRUD.
  Future<List<Treino>> listar({TreinoFiltro filtro = const TreinoFiltro()}) async {
    final consulta = aplicarFiltros(_supabase.from(tabela).select(), filtro);
    final linhas = await consulta.order('dia_semana').order('nome');
    return linhas.map(Treino.fromMap).toList();
  }

  /// Aplica os filtros do requisito 7 na consulta do Supabase.
  /// Fica separado de [listar] para Pedro e João não editarem o mesmo método.
  @visibleForTesting
  PostgrestFilterBuilder<PostgrestList> aplicarFiltros(
    PostgrestFilterBuilder<PostgrestList> consulta,
    TreinoFiltro filtro,
  ) {
    // TODO(João Vitor Araújo): implementar os filtros na consulta:
    //   if (filtro.busca.trim().isNotEmpty) consulta = consulta.ilike('nome', '%${filtro.busca.trim()}%');
    //   if (filtro.grupoMuscular != null) consulta = consulta.eq('grupo_muscular', filtro.grupoMuscular!.valor);
    //   if (filtro.diaSemana != null) consulta = consulta.eq('dia_semana', filtro.diaSemana!);
    // Critério de pronto: filtrando "peito" no app, só voltam treinos de peito
    // (conferir na aba Network/console que o filtro foi para a URL do Supabase).
    return consulta;
  }

  Future<Treino> criar(Treino treino) async {
    // TODO(Pedro Lucas): insert(treino.toMap()).select().single() e devolver Treino.fromMap.
    throw UnimplementedError('TODO(Pedro Lucas): TreinoRepository.criar');
  }

  Future<Treino> atualizar(Treino treino) async {
    // TODO(Pedro Lucas): update(treino.toMap()).eq('id', treino.id!).select().single().
    throw UnimplementedError('TODO(Pedro Lucas): TreinoRepository.atualizar');
  }

  Future<void> excluir(int id) async {
    // TODO(Pedro Lucas): delete().eq('id', id).
    throw UnimplementedError('TODO(Pedro Lucas): TreinoRepository.excluir');
  }
}
