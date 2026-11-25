import 'package:app_treino_academia/models/categoria_exercicio.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/services/wger_service.dart';

/// REPOSITORY: transforma o JSON da wger em Models para os ViewModels.
/// Não sabe nada de tela; não faz HTTP (isso é do WgerService).
class ExercicioRepository {
  ExercicioRepository(this._service);

  final WgerService _service;

  /// Guardadas em memória: as categorias da wger quase nunca mudam.
  List<CategoriaExercicio>? _categorias;

  Future<List<CategoriaExercicio>> listarCategorias() async {
    final emCache = _categorias;
    if (emCache != null) return emCache;
    final json = await _service.buscarCategorias();
    final categorias = json.map(CategoriaExercicio.fromJson).toList()
      ..sort((a, b) => a.rotulo.compareTo(b.rotulo));
    return _categorias = categorias;
  }

  /// [categoriaId] null = todas as categorias.
  ///
  /// TODO(Guilherme Valadares): devolver também `next`/`count` (ex.: uma classe
  /// PaginaExercicios) para a tela poder ter o botão "Carregar mais".
  Future<List<Exercicio>> listarExercicios({
    int? categoriaId,
    int limite = 20,
    int offset = 0,
  }) async {
    final json = await _service.buscarExercicios(
      categoriaId: categoriaId,
      limite: limite,
      offset: offset,
    );
    return (json['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Exercicio.deWger)
        .whereType<Exercicio>()
        .toList();
  }

  // TODO(Guilherme Valadares): Future<Exercicio?> buscarPorId(int id) usando
  // _service.buscarExercicioPorId, para a tela de detalhe.
}
