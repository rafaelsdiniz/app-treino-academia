import 'package:app_treino_academia/models/grupo_muscular.dart';

/// MODEL: um registro da tabela public.treinos (requisito 5).
class Treino {
  const Treino({
    this.id,
    required this.nome,
    required this.grupoMuscular,
    required this.diaSemana,
    this.duracaoMinutos = 60,
    this.observacoes,
    this.criadoPorEmail,
    this.criadoEm,
    this.quantidadeExercicios = 0,
  });

  /// null enquanto o treino ainda não foi gravado no banco.
  final int? id;
  final String nome;
  final GrupoMuscular grupoMuscular;

  /// 1 = segunda ... 7 = domingo (ver DiaSemana).
  final int diaSemana;
  final int duracaoMinutos;
  final String? observacoes;
  final String? criadoPorEmail;
  final DateTime? criadoEm;

  /// Quantos exercícios o treino tem. Vem da contagem que o Supabase faz
  /// junto com a consulta (`exercicios_do_treino(count)`).
  final int quantidadeExercicios;

  /// Converte uma linha retornada pelo Supabase em Treino.
  factory Treino.fromMap(Map<String, dynamic> map) => Treino(
        id: (map['id'] as num?)?.toInt(),
        nome: map['nome'] as String,
        grupoMuscular: GrupoMuscular.deValor(map['grupo_muscular'] as String),
        diaSemana: (map['dia_semana'] as num).toInt(),
        duracaoMinutos: (map['duracao_minutos'] as num?)?.toInt() ?? 60,
        observacoes: map['observacoes'] as String?,
        criadoPorEmail: map['criado_por_email'] as String?,
        criadoEm: map['created_at'] == null
            ? null
            : DateTime.parse(map['created_at'] as String),
        quantidadeExercicios: _contagem(map['exercicios_do_treino']),
      );

  /// O Supabase devolve a contagem como [{"count": 4}].
  static int _contagem(Object? valor) => valor is List && valor.isNotEmpty
      ? ((valor.first as Map<String, dynamic>)['count'] as num).toInt()
      : 0;

  /// Campos enviados no insert/update. id, criado_por_email e datas
  /// são preenchidos pelo banco e por isso não entram aqui.
  Map<String, dynamic> toMap() => {
        'nome': nome.trim(),
        'grupo_muscular': grupoMuscular.valor,
        'dia_semana': diaSemana,
        'duracao_minutos': duracaoMinutos,
        'observacoes': (observacoes == null || observacoes!.trim().isEmpty)
            ? null
            : observacoes!.trim(),
      };

  Treino copyWith({
    int? id,
    String? nome,
    GrupoMuscular? grupoMuscular,
    int? diaSemana,
    int? duracaoMinutos,
    String? observacoes,
  }) =>
      Treino(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        grupoMuscular: grupoMuscular ?? this.grupoMuscular,
        diaSemana: diaSemana ?? this.diaSemana,
        duracaoMinutos: duracaoMinutos ?? this.duracaoMinutos,
        observacoes: observacoes ?? this.observacoes,
        criadoPorEmail: criadoPorEmail,
        criadoEm: criadoEm,
        quantidadeExercicios: quantidadeExercicios,
      );
}
