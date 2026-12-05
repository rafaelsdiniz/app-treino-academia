import 'package:app_treino_academia/models/grupo_muscular.dart';

/// Fotos de capa por grupo muscular / categoria de exercício (Wikimedia
/// Commons, licenças livres; autores e licenças em docs/creditos-fotos.md).
/// Ficam no app para não depender de internet na apresentação.
class Capas {
  Capas._();

  static const _pasta = 'assets/capas';

  /// Foto grande do Painel (dia de descanso / conta nova) e da introdução:
  /// supino reto (Pexels, Andrea Piacquadio).
  static const treinoDeHoje = '$_pasta/supino.jpg';

  /// Usada quando a categoria da wger não tem foto própria.
  static const padrao = '$_pasta/corpo_inteiro.jpg';

  /// O nome do arquivo é o mesmo valor gravado no banco (grupo_muscular).
  static String doGrupoMuscular(GrupoMuscular grupo) =>
      '$_pasta/${grupo.valor}.jpg';

  static const _porCategoriaWger = {
    'Peito': '$_pasta/peito.jpg',
    'Costas': '$_pasta/costas.jpg',
    'Pernas': '$_pasta/pernas.jpg',
    'Panturrilhas': '$_pasta/pernas.jpg',
    'Ombros': '$_pasta/ombros.jpg',
    'Braços': '$_pasta/bracos.jpg',
    'Abdômen': '$_pasta/abdomen.jpg',
    'Cardio': '$_pasta/cardio.jpg',
  };

  static String daCategoriaWger(String rotulo) =>
      _porCategoriaWger[rotulo] ?? padrao;
}
