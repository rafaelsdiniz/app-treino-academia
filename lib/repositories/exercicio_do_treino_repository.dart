import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';

/// REPOSITORY: CRUD da tabela public.exercicios_do_treino (os exercícios de
/// cada treino). O RLS só libera exercícios de treinos do usuário logado.
class ExercicioDoTreinoRepository {
  ExercicioDoTreinoRepository(this._supabase);

  final SupabaseClient _supabase;

  static const tabela = 'exercicios_do_treino';

  /// Exercícios do treino na ordem em que foram montados.
  Future<List<ExercicioDoTreino>> listar(int treinoId) async {
    final linhas = await _supabase
        .from(tabela)
        .select()
        .eq('treino_id', treinoId)
        .order('ordem')
        .order('id');
    return linhas.map(ExercicioDoTreino.fromMap).toList();
  }

  Future<ExercicioDoTreino> criar(ExercicioDoTreino exercicio) async {
    final linha = await _supabase
        .from(tabela)
        .insert(exercicio.toMap())
        .select()
        .single();
    return ExercicioDoTreino.fromMap(linha);
  }

  Future<ExercicioDoTreino> atualizar(ExercicioDoTreino exercicio) async {
    final id = exercicio.id;
    if (id == null) {
      throw ArgumentError('Só dá para atualizar um exercício que já tem id.');
    }
    final linha = await _supabase
        .from(tabela)
        .update(exercicio.toMap())
        .eq('id', id)
        .select()
        .single();
    return ExercicioDoTreino.fromMap(linha);
  }

  Future<void> excluir(int id) async {
    await _supabase.from(tabela).delete().eq('id', id);
  }
}
