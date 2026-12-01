import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/views/painel/painel_page.dart';

import '../fakes.dart';

/// Só desenha a tela; nenhum método do AuthService é chamado.
class _AuthFalso implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Dependencias _deps(TreinoRepositoryFalso treinos) => Dependencias(
      auth: _AuthFalso(),
      treinos: treinos,
      exerciciosDoTreino: ExercicioDoTreinoRepositoryFalso([
        for (var dia = 1; dia <= 7; dia++)
          ExercicioDoTreino(
            id: dia,
            treinoId: dia,
            nome: 'Exercício com um nome bem comprido número $dia',
            series: 4,
            repeticoes: 12,
            cargaKg: 102.5,
          ),
      ]),
      perfis: PerfilRepositoryFalso(),
      exercicios: ExercicioRepository(WgerService()),
    );

Future<void> _abrir(WidgetTester tester, TreinoRepositoryFalso treinos) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: PainelPage(
      deps: _deps(treinos),
      ativa: true,
      aoAbrirAba: (_) {},
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('treino de hoje com exercícios, sem overflow em 360x640',
      (tester) async {
    // Um treino por dia: sempre há treino "hoje", seja qual for o dia.
    await _abrir(tester, TreinoRepositoryFalso([
      for (var dia = 1; dia <= 7; dia++)
        Treino(
          id: dia,
          nome: 'Treino de nome comprido para o dia $dia da semana',
          grupoMuscular: GrupoMuscular.corpoInteiro,
          diaSemana: dia,
          duracaoMinutos: 120,
          quantidadeExercicios: 1,
        ),
    ]));

    expect(find.text('PAINEL'), findsOneWidget);
    expect(find.text('TREINO DE HOJE'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('4 × 12 • 102,5 kg'), 200);
    expect(find.text('4 × 12 • 102,5 kg'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('PRÓXIMOS TREINOS'), 200);
    expect(find.text('840'), findsOneWidget); // 7 treinos de 120 min
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem treinos oferece o plano sugerido', (tester) async {
    final repositorio = TreinoRepositoryFalso();
    await _abrir(tester, repositorio);

    expect(find.text('Criar do zero'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Completar seu perfil'), 200);
    expect(find.text('PRIMEIROS PASSOS'), findsOneWidget);

    await tester.ensureVisible(find.text('Usar plano sugerido'));
    await tester.tap(find.text('Usar plano sugerido'));
    await tester.pumpAndSettle();

    expect(repositorio.chamadas, contains('plano sugerido'));
    await tester.scrollUntilVisible(find.text('SUA SEMANA'), 200);
    expect(find.text('SUA SEMANA'), findsOneWidget);
  });
}
