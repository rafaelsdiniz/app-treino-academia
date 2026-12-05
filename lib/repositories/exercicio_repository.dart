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

  /// Exercícios já buscados pelo id (os do treino), para não repetir a
  /// chamada a cada vez que a tela do treino abre.
  final Map<int, Exercicio> _porId = {};

  Future<List<CategoriaExercicio>> listarCategorias() async {
    final emCache = _categorias;
    if (emCache != null) return emCache;
    final json = await _service.buscarCategorias();
    final categorias = json.map(CategoriaExercicio.fromJson).toList()
      ..sort((a, b) => a.rotulo.compareTo(b.rotulo));
    return _categorias = categorias;
  }

  /// Uma página de exercícios. [categoriaId] null = todas as categorias.
  Future<PaginaExercicios> listarExercicios({
    int? categoriaId,
    int limite = 20,
    int offset = 0,
  }) async {
    final json = await _service.buscarExercicios(
      categoriaId: categoriaId,
      limite: limite,
      offset: offset,
    );
    final brutos = (json['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final itens = brutos.map(Exercicio.deWger).whereType<Exercicio>().toList();
    return PaginaExercicios(
      itens: itens,
      // A wger manda `next` (URL da próxima página) ou null na última.
      temMais: json['next'] != null,
      total: (json['count'] as num?)?.toInt() ?? itens.length,
      recebidos: brutos.length,
    );
  }

  /// Busca um exercício pelo id. Devolve null se não tiver nome/tradução.
  Future<Exercicio?> buscarPorId(int id) async {
    final emCache = _porId[id];
    if (emCache != null) return emCache;
    final exercicio = Exercicio.deWger(await _service.buscarExercicioPorId(id));
    if (exercicio != null) _porId[id] = exercicio;
    return exercicio;
  }
}

/// Uma página de resultados da wger.
class PaginaExercicios {
  const PaginaExercicios({
    required this.itens,
    required this.temMais,
    required this.total,
    required this.recebidos,
  });

  final List<Exercicio> itens;
  final bool temMais;
  final int total;

  /// Quantos itens a API devolveu (inclui os descartados por não terem
  /// tradução): é o quanto o offset da próxima página deve avançar.
  final int recebidos;
}
