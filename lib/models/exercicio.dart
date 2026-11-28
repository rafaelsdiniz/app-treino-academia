import 'package:app_treino_academia/models/categoria_exercicio.dart';

/// MODEL: exercício do catálogo público da API wger
/// (endpoint exerciseinfo/). Somente leitura: não vai para o Supabase.
class Exercicio {
  const Exercicio({
    required this.id,
    required this.nome,
    required this.categoria,
    this.musculos = const [],
    this.equipamentos = const [],
    this.descricao = '',
    this.imagemUrl,
  });

  final int id;
  final String nome;
  final CategoriaExercicio categoria;
  final List<String> musculos;
  final List<String> equipamentos;

  /// Descrição em texto simples (as tags HTML da API são removidas).
  final String descricao;
  final String? imagemUrl;

  /// Ids de idioma da wger (endpoint language/): 7 = português, 2 = inglês.
  static const idiomaPortugues = 7;
  static const idiomaIngles = 2;

  /// Converte um item de exerciseinfo/. Retorna null quando o exercício
  /// não tem nenhuma tradução com nome (acontece na base da wger).
  static Exercicio? deWger(Map<String, dynamic> json) {
    final traducoes = (json['translations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((t) => (t['name'] as String? ?? '').trim().isNotEmpty)
        .toList();
    if (traducoes.isEmpty) return null;

    Map<String, dynamic>? doIdioma(int idioma) {
      for (final t in traducoes) {
        if (t['language'] == idioma) return t;
      }
      return null;
    }

    final traducao = doIdioma(idiomaPortugues) ??
        doIdioma(idiomaIngles) ??
        traducoes.first;

    String nomeMusculo(dynamic m) {
      final mapa = m as Map<String, dynamic>;
      final ingles = (mapa['name_en'] as String? ?? '').trim();
      final nome = ingles.isNotEmpty ? ingles : (mapa['name'] as String? ?? '');
      return traduzirMusculo(nome);
    }

    final imagens = (json['images'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final principal = imagens.where((i) => i['is_main'] == true).firstOrNull ??
        imagens.firstOrNull;

    return Exercicio(
      id: (json['id'] as num).toInt(),
      nome: (traducao['name'] as String).trim(),
      categoria: CategoriaExercicio.fromJson(
          json['category'] as Map<String, dynamic>),
      musculos: (json['muscles'] as List? ?? const [])
          .map(nomeMusculo)
          .where((n) => n.isNotEmpty)
          .toList(),
      equipamentos: (json['equipment'] as List? ?? const [])
          .map((e) => (e as Map<String, dynamic>)['name'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .toList(),
      descricao: _semHtml(traducao['description'] as String? ?? ''),
      imagemUrl: principal?['image'] as String?,
    );
  }

  // A wger só devolve os músculos em inglês (name_en) ou em latim (name).
  static const _musculos = {
    'Abs': 'Abdômen',
    'Biceps': 'Bíceps',
    'Biceps brachii': 'Bíceps',
    'Biceps femoris': 'Posterior da coxa',
    'Brachialis': 'Braquial',
    'Calves': 'Panturrilhas',
    'Chest': 'Peito',
    'Glutes': 'Glúteos',
    'Hamstrings': 'Posterior da coxa',
    'Lats': 'Dorsais',
    'Obliques': 'Oblíquos',
    'Quads': 'Quadríceps',
    'Quadriceps femoris': 'Quadríceps',
    'Shoulders': 'Ombros',
    'Anterior deltoid': 'Ombros',
    'Traps': 'Trapézio',
    'Triceps': 'Tríceps',
    'Triceps brachii': 'Tríceps',
    'Soleus': 'Sóleo',
    'Serratus anterior': 'Serrátil',
    'Gastrocnemius': 'Panturrilhas',
    'Gluteus maximus': 'Glúteos',
    'Latissimus dorsi': 'Dorsais',
    'Obliquus externus abdominis': 'Oblíquos',
    'Pectoralis major': 'Peito',
    'Rectus abdominis': 'Abdômen',
    'Trapezius': 'Trapézio',
  };

  /// Nome do músculo em português; se não estiver no mapa, devolve o original.
  static String traduzirMusculo(String nome) => _musculos[nome] ?? nome;

  static String _semHtml(String html) => html
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
