/// MODEL: categoria de exercício da API wger (endpoint exercisecategory/).
class CategoriaExercicio {
  const CategoriaExercicio({required this.id, required this.nome});

  final int id;

  /// Nome original (inglês) vindo da API.
  final String nome;

  // A wger só devolve as categorias em inglês.
  static const _traducoes = {
    'Abs': 'Abdômen',
    'Arms': 'Braços',
    'Back': 'Costas',
    'Calves': 'Panturrilhas',
    'Cardio': 'Cardio',
    'Chest': 'Peito',
    'Legs': 'Pernas',
    'Shoulders': 'Ombros',
  };

  /// Nome em português para exibir na tela.
  String get rotulo => _traducoes[nome] ?? nome;

  factory CategoriaExercicio.fromJson(Map<String, dynamic> json) =>
      CategoriaExercicio(
        id: (json['id'] as num).toInt(),
        nome: json['name'] as String,
      );
}
