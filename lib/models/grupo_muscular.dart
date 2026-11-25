/// Grupos musculares aceitos na coluna treinos.grupo_muscular.
/// Os valores ([valor]) precisam ser iguais ao CHECK do supabase/schema.sql.
enum GrupoMuscular {
  peito('peito', 'Peito'),
  costas('costas', 'Costas'),
  pernas('pernas', 'Pernas'),
  ombros('ombros', 'Ombros'),
  bracos('bracos', 'Braços'),
  abdomen('abdomen', 'Abdômen'),
  gluteos('gluteos', 'Glúteos'),
  cardio('cardio', 'Cardio'),
  corpoInteiro('corpo_inteiro', 'Corpo inteiro');

  const GrupoMuscular(this.valor, this.rotulo);

  /// Valor gravado no banco.
  final String valor;

  /// Texto exibido na tela.
  final String rotulo;

  static GrupoMuscular deValor(String valor) => GrupoMuscular.values.firstWhere(
        (g) => g.valor == valor,
        orElse: () => throw ArgumentError('Grupo muscular desconhecido: $valor'),
      );
}
