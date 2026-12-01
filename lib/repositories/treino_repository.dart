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
    // Cada filtro vira um parâmetro na URL do Supabase, por exemplo
    // /rest/v1/treinos?nome=ilike.%25peito%25&grupo_muscular=eq.peito&dia_semana=eq.1
    // Ou seja: quem filtra é o banco, não um where na lista do Dart.
    final busca = filtro.busca.trim();
    if (busca.isNotEmpty) {
      consulta = consulta.ilike('nome', '%$busca%');
    }
    final grupo = filtro.grupoMuscular;
    if (grupo != null) consulta = consulta.eq('grupo_muscular', grupo.valor);
    final dia = filtro.diaSemana;
    if (dia != null) consulta = consulta.eq('dia_semana', dia);
    return consulta;
  }

  /// Cadastra um treino e devolve a linha gravada (com id e criado_por_email,
  /// que o banco preenche).
  Future<Treino> criar(Treino treino) async {
    final linha =
        await _supabase.from(tabela).insert(treino.toMap()).select().single();
    return Treino.fromMap(linha);
  }

  /// Atualiza o treino pelo id e devolve a linha atualizada.
  Future<Treino> atualizar(Treino treino) async {
    final id = treino.id;
    if (id == null) {
      throw ArgumentError('Só dá para atualizar um treino que já tem id.');
    }
    final linha = await _supabase
        .from(tabela)
        .update(treino.toMap())
        .eq('id', id)
        .select()
        .single();
    return Treino.fromMap(linha);
  }

  /// Exclui o treino pelo id. Os exercícios ligados a ele (tabela
  /// exercicios_do_treino) saem juntos pelo "on delete cascade" do schema.
  Future<void> excluir(int id) async {
    await _supabase.from(tabela).delete().eq('id', id).select('id').single();
  }
}
