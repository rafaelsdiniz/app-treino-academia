/// Objetivo de treino do usuário. [valor] precisa ser igual ao CHECK de
/// perfis.objetivo no supabase/schema.sql.
enum Objetivo {
  hipertrofia('hipertrofia', 'Ganhar massa'),
  emagrecimento('emagrecimento', 'Emagrecer'),
  condicionamento('condicionamento', 'Condicionamento'),
  forca('forca', 'Ganhar força'),
  saude('saude', 'Saúde e bem-estar');

  const Objetivo(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  static Objetivo? deValor(String? valor) =>
      Objetivo.values.where((o) => o.valor == valor).firstOrNull;
}

/// Nível de experiência. Mesmo esquema de [Objetivo].
enum NivelTreino {
  iniciante('iniciante', 'Iniciante'),
  intermediario('intermediario', 'Intermediário'),
  avancado('avancado', 'Avançado');

  const NivelTreino(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  static NivelTreino? deValor(String? valor) =>
      NivelTreino.values.where((n) => n.valor == valor).firstOrNull;
}

/// MODEL: uma linha de public.perfis (dados básicos do usuário logado).
/// Só o nome é obrigatório; o resto o usuário completa quando quiser.
class Perfil {
  const Perfil({
    required this.id,
    required this.nome,
    this.objetivo,
    this.nivel,
    this.pesoKg,
    this.alturaCm,
    this.dataNascimento,
  });

  /// O mesmo id do usuário no Supabase Auth.
  final String id;
  final String nome;
  final Objetivo? objetivo;
  final NivelTreino? nivel;
  final double? pesoKg;
  final int? alturaCm;
  final DateTime? dataNascimento;

  factory Perfil.fromMap(Map<String, dynamic> map) => Perfil(
        id: map['id'] as String,
        nome: map['nome'] as String,
        objetivo: Objetivo.deValor(map['objetivo'] as String?),
        nivel: NivelTreino.deValor(map['nivel'] as String?),
        pesoKg: (map['peso_kg'] as num?)?.toDouble(),
        alturaCm: (map['altura_cm'] as num?)?.toInt(),
        dataNascimento: map['data_nascimento'] == null
            ? null
            : DateTime.parse(map['data_nascimento'] as String),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome.trim(),
        'objetivo': objetivo?.valor,
        'nivel': nivel?.valor,
        'peso_kg': pesoKg,
        'altura_cm': alturaCm,
        'data_nascimento': dataNascimento == null
            ? null
            : '${dataNascimento!.year.toString().padLeft(4, '0')}-'
                '${dataNascimento!.month.toString().padLeft(2, '0')}-'
                '${dataNascimento!.day.toString().padLeft(2, '0')}',
      };

  /// Idade em anos completos na data [hoje] (null sem data de nascimento).
  int? idadeEm(DateTime hoje) {
    final nascimento = dataNascimento;
    if (nascimento == null) return null;
    final fezAniversario = hoje.month > nascimento.month ||
        (hoje.month == nascimento.month && hoje.day >= nascimento.day);
    return hoje.year - nascimento.year - (fezAniversario ? 0 : 1);
  }

  /// IMC (peso / altura²), só quando peso e altura estão preenchidos.
  double? get imc {
    final peso = pesoKg;
    final altura = alturaCm;
    if (peso == null || altura == null) return null;
    final metros = altura / 100;
    return peso / (metros * metros);
  }
}
