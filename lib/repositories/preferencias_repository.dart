import 'package:shared_preferences/shared_preferences.dart';

/// Preferências guardadas só no aparelho (SharedPreferences), por usuário:
/// se já viu a introdução e se já abriu o catálogo de exercícios (usado nos
/// "Primeiros passos" do Painel). Nada disso vai para o Supabase.
class PreferenciasRepository {
  static String _chaveIntroducao(String usuarioId) =>
      'introducao_vista_$usuarioId';
  static String _chaveCatalogo(String usuarioId) =>
      'catalogo_explorado_$usuarioId';

  Future<bool> introducaoVista(String usuarioId) =>
      _ler(_chaveIntroducao(usuarioId));

  Future<void> marcarIntroducaoVista(String usuarioId) =>
      _gravar(_chaveIntroducao(usuarioId));

  Future<bool> catalogoExplorado(String usuarioId) =>
      _ler(_chaveCatalogo(usuarioId));

  Future<void> marcarCatalogoExplorado(String usuarioId) =>
      _gravar(_chaveCatalogo(usuarioId));

  Future<bool> _ler(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(chave) ?? false;
  }

  Future<void> _gravar(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(chave, true);
  }
}
