/// Dias da semana usados em treinos.dia_semana.
/// 1 = segunda ... 7 = domingo (mesma convenção de DateTime.weekday).
class DiaSemana {
  DiaSemana._();

  static const nomes = <int, String>{
    1: 'Segunda-feira',
    2: 'Terça-feira',
    3: 'Quarta-feira',
    4: 'Quinta-feira',
    5: 'Sexta-feira',
    6: 'Sábado',
    7: 'Domingo',
  };

  static String nome(int dia) => nomes[dia] ?? 'Dia $dia';

  /// Abreviação para chips e listas: "Seg", "Ter"...
  static String curto(int dia) => nome(dia).substring(0, 3);
}
