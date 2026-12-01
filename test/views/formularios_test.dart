import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/views/perfil/perfil_form_page.dart';
import 'package:app_treino_academia/views/treinos/exercicio_do_treino_form_page.dart';

import '../fakes.dart';

Future<void> _abrir(WidgetTester tester, Widget tela) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: tela));
}

void main() {
  testWidgets('exercício: erros aparecem sem overflow em 360x640',
      (tester) async {
    final repositorio = ExercicioDoTreinoRepositoryFalso();
    await _abrir(
      tester,
      ExercicioDoTreinoFormPage(
        repositorio: repositorio,
        inicial: const ExercicioDoTreino(treinoId: 1, nome: '', series: 0),
      ),
    );

    await tester.tap(find.text('Adicionar exercício'));
    await tester.pump();

    expect(repositorio.chamadas, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('perfil: escolher objetivo e nível e salvar', (tester) async {
    final repositorio = PerfilRepositoryFalso();
    await _abrir(
      tester,
      PerfilFormPage(
        repositorio: repositorio,
        original: const Perfil(id: 'u1', nome: 'Rafael'),
      ),
    );

    await tester.ensureVisible(find.text('Ganhar força'));
    await tester.tap(find.text('Ganhar força'));
    await tester.ensureVisible(find.text('Avançado'));
    await tester.tap(find.text('Avançado'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Salvar perfil'));
    await tester.pumpAndSettle();

    final salvo = repositorio.perfis['u1']!;
    expect(salvo.objetivo, Objetivo.forca);
    expect(salvo.nivel, NivelTreino.avancado);
  });
}
