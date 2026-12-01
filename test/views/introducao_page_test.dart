import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/views/introducao/introducao_page.dart';

void main() {
  testWidgets('introdução passa pelos 4 passos sem overflow em 360x640',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var concluiu = 0;
    await tester.pumpWidget(MaterialApp(
      home: IntroducaoPage(nome: 'Ana', aoConcluir: () => concluiu++),
    ));

    expect(find.text('Bora treinar,\nAna?'), findsOneWidget);
    await tester.tap(find.text('Conhecer o app'));
    await tester.pumpAndSettle();
    expect(find.text('Monte sua semana'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Descubra exercícios novos'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Seu dia em um olhar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Começar a treinar'));
    expect(concluiu, 1);
  });

  testWidgets('Pular conclui na hora', (tester) async {
    var concluiu = 0;
    await tester.pumpWidget(MaterialApp(
      home: IntroducaoPage(aoConcluir: () => concluiu++),
    ));
    await tester.tap(find.text('Pular'));
    expect(concluiu, 1);
  });
}
