import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/views/catalogo/exercicio_detalhe_page.dart';
import 'package:app_treino_academia/views/perfil/sobre_page.dart';
import 'package:app_treino_academia/views/treinos/treino_detalhe_page.dart';
import 'package:app_treino_academia/views/treinos/treino_form_page.dart';

/// Rotas nomeadas do app. A navegação é SEMPRE feita pelas Views
/// (Navigator.pushNamed), nunca pelos ViewModels (requisito 2).
///
/// A tela inicial não é rota: o AuthGate decide entre login e HomePage.
class Rotas {
  Rotas._();

  /// argumento: Treino? (null = novo). Retorna true se salvou.
  static const treinoForm = '/treinos/form';

  /// argumento: Treino.
  static const treinoDetalhe = '/treinos/detalhe';

  /// argumento: Exercicio.
  static const exercicioDetalhe = '/exercicios/detalhe';

  static const sobre = '/sobre';

  static Route<dynamic>? gerar(RouteSettings settings, Dependencias deps) {
    final argumento = settings.arguments;
    final Widget? tela = switch (settings.name) {
      treinoForm => TreinoFormPage(
          repositorio: deps.treinos, original: argumento as Treino?),
      treinoDetalhe => TreinoDetalhePage(treino: argumento! as Treino),
      exercicioDetalhe =>
        ExercicioDetalhePage(exercicio: argumento! as Exercicio),
      sobre => const SobrePage(),
      _ => null,
    };
    if (tela == null) return null;
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => tela);
  }
}
