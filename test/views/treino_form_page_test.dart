import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/views/treinos/treino_form_page.dart';

import '../fakes.dart';

void main() {
  testWidgets('não salva com campos inválidos e mostra as mensagens',
      (tester) async {
    final repositorio = TreinoRepositoryFalso();
    await tester.pumpWidget(
        MaterialApp(home: TreinoFormPage(repositorio: repositorio)));

    await tester.tap(find.text('Salvar treino'));
    await tester.pump();

    expect(find.text('Informe o nome do treino.'), findsOneWidget);
    expect(find.text('Escolha o grupo muscular.'), findsOneWidget);
    expect(find.text('Escolha o dia da semana.'), findsOneWidget);
    expect(repositorio.chamadas, isEmpty);
  });

  testWidgets('em edição os campos começam preenchidos e salvar atualiza',
      (tester) async {
    const original = Treino(
      id: 5,
      nome: 'Treino D - Ombros',
      grupoMuscular: GrupoMuscular.ombros,
      diaSemana: 4,
      duracaoMinutos: 50,
    );
    final repositorio = TreinoRepositoryFalso([original]);
    await tester.pumpWidget(MaterialApp(
        home: TreinoFormPage(repositorio: repositorio, original: original)));

    expect(find.text('EDITAR TREINO'), findsOneWidget);
    // Prévia no topo e campos já preenchidos.
    expect(find.text('QUINTA-FEIRA • OMBROS'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Treino D - Ombros'),
        findsOneWidget);
    expect(find.widgetWithText(TextFormField, '50'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Treino D - Ombros'),
        'Treino D - Ombros e trapézio');
    await tester.ensureVisible(find.text('Salvar alterações'));
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(repositorio.chamadas, ['atualizar 5']);
    expect(repositorio.treinos.single.nome, 'Treino D - Ombros e trapézio');
  });

  testWidgets('sem overflow em celular pequeno (360x640)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        MaterialApp(home: TreinoFormPage(repositorio: TreinoRepositoryFalso())));
    await tester.tap(find.text('Salvar treino'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('escolher grupo, dia e duração rápida e salvar cria o treino',
      (tester) async {
    final repositorio = TreinoRepositoryFalso();
    await tester.pumpWidget(
        MaterialApp(home: TreinoFormPage(repositorio: repositorio)));

    await tester.enterText(find.byType(TextFormField).first, 'Pernas pesado');
    await tester.ensureVisible(find.text('Pernas'));
    await tester.tap(find.text('Pernas'));
    await tester.ensureVisible(find.text('SEX'));
    await tester.tap(find.text('SEX'));
    await tester.ensureVisible(find.text('90 min'));
    await tester.tap(find.text('90 min'));
    await tester.pump();
    await tester.tap(find.text('Salvar treino'));
    await tester.pumpAndSettle();

    final criado = repositorio.treinos.single;
    expect(criado.grupoMuscular, GrupoMuscular.pernas);
    expect(criado.diaSemana, 5);
    expect(criado.duracaoMinutos, 90);
  });
}
