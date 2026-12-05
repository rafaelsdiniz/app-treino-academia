/// MODEL: um exercício dentro de um treino (tabela
/// public.exercicios_do_treino). Pode ter vindo do catálogo da wger
/// ([wgerExercicioId]) ou ter sido digitado pelo usuário.
class ExercicioDoTreino {
  const ExercicioDoTreino({
    this.id,
    required this.treinoId,
    required this.nome,
    this.series = 3,
    this.repeticoes = 12,
    this.cargaKg,
    this.wgerExercicioId,
    this.ordem = 0,
  });

  /// null enquanto ainda não foi gravado no banco.
  final int? id;
  final int treinoId;
  final String nome;
  final int series;
  final int repeticoes;
  final double? cargaKg;
  final int? wgerExercicioId;
  final int ordem;

  factory ExercicioDoTreino.fromMap(Map<String, dynamic> map) =>
      ExercicioDoTreino(
        id: (map['id'] as num?)?.toInt(),
        treinoId: (map['treino_id'] as num).toInt(),
        nome: map['nome'] as String,
        series: (map['series'] as num).toInt(),
        repeticoes: (map['repeticoes'] as num).toInt(),
        cargaKg: (map['carga_kg'] as num?)?.toDouble(),
        wgerExercicioId: (map['wger_exercicio_id'] as num?)?.toInt(),
        ordem: (map['ordem'] as num?)?.toInt() ?? 0,
      );

  /// Campos enviados no insert/update (id e created_at vêm do banco).
  Map<String, dynamic> toMap() => {
        'treino_id': treinoId,
        'nome': nome.trim(),
        'series': series,
        'repeticoes': repeticoes,
        'carga_kg': cargaKg,
        'wger_exercicio_id': wgerExercicioId,
        'ordem': ordem,
      };

  ExercicioDoTreino copyWith({int? id, int? ordem}) => ExercicioDoTreino(
        id: id ?? this.id,
        treinoId: treinoId,
        nome: nome,
        series: series,
        repeticoes: repeticoes,
        cargaKg: cargaKg,
        wgerExercicioId: wgerExercicioId,
        ordem: ordem ?? this.ordem,
      );

  /// "4 × 10 • 40 kg" (a carga só aparece quando foi informada).
  String get resumo {
    final carga = cargaKg;
    final series = '${this.series} × $repeticoes';
    return carga == null ? series : '$series • ${formatarCarga(carga)} kg';
  }

  /// 40 -> "40", 12.5 -> "12,5" (vírgula, como se escreve no Brasil).
  static String formatarCarga(double carga) => carga == carga.roundToDouble()
      ? carga.toStringAsFixed(0)
      : '$carga'.replaceAll('.', ',');
}
