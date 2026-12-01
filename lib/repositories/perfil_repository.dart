import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/perfil.dart';

/// REPOSITORY: o perfil do usuário logado (tabela public.perfis).
/// O banco já cria o perfil no cadastro (trigger no schema.sql); o upsert
/// em [salvar] cobre contas antigas que ainda não tinham perfil.
class PerfilRepository {
  PerfilRepository(this._supabase);

  final SupabaseClient _supabase;

  static const tabela = 'perfis';

  /// null quando o usuário ainda não tem perfil gravado.
  Future<Perfil?> buscar(String usuarioId) async {
    final linha = await _supabase
        .from(tabela)
        .select()
        .eq('id', usuarioId)
        .maybeSingle();
    return linha == null ? null : Perfil.fromMap(linha);
  }

  Future<Perfil> salvar(Perfil perfil) async {
    final linha =
        await _supabase.from(tabela).upsert(perfil.toMap()).select().single();
    return Perfil.fromMap(linha);
  }
}
