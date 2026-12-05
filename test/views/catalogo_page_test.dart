import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoActivityIndicator, CupertinoSearchTextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/views/catalogo/catalogo_page.dart';

import '../fixtures_wger.dart';

/// Monta a CatalogoPage com uma "API wger" falsa.
Widget _app(Future<http.Response> Function(http.Request) resposta) =>
    MaterialApp(
      home: CatalogoPage(
        repositorio:
            ExercicioRepository(WgerService(client: MockClient(resposta))),
      ),
    );

http.Response _ok(String corpo) => http.Response(corpo, 200,
    headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  testWidgets('Estados carregando -> sucesso', (tester) async {
    await tester.pumpWidget(_app((req) async => _ok(
        req.url.path.contains('category') ? categoriasJson : exerciciosJson)));
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Supino reto'), findsOneWidget);
    expect(find.text('Peito'), findsOneWidget); // chip da categoria
  });

  testWidgets('Estado vazio', (tester) async {
    await tester.pumpWidget(_app((req) async =>
        _ok(req.url.path.contains('category') ? categoriasJson : vazioJson)));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum exercício encontrado'), findsOneWidget);
  });

  testWidgets('Estado erro com botão de tentar novamente', (tester) async {
    var falhar = true;
    await tester.pumpWidget(_app((req) async {
      if (falhar) return http.Response('erro', 503);
      return _ok(
          req.url.path.contains('category') ? categoriasJson : exerciciosJson);
    }));
    await tester.pumpAndSettle();
    expect(find.text('Algo deu errado'), findsOneWidget);
    expect(find.textContaining('503'), findsOneWidget);

    falhar = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Supino reto'), findsOneWidget);
  });

  testWidgets('Busca "xyz" mostra o estado vazio e dá para limpar',
      (tester) async {
    await tester.pumpWidget(_app((req) async => _ok(
        req.url.path.contains('category') ? categoriasJson : exerciciosJson)));
    await tester.pumpAndSettle();

    // O campo de busca só vira o campo "ativo" de verdade depois de um
    // toque (ele some atrás do título grande antes disso).
    await tester.tap(find.byType(CupertinoSearchTextField), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoSearchTextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum exercício encontrado'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Supino reto'), findsOneWidget);
  });

  testWidgets('Botão Carregar mais aparece e traz a próxima página',
      (tester) async {
    await tester.pumpWidget(_app((req) async {
      if (req.url.path.contains('category')) return _ok(categoriasJson);
      return _ok(req.url.queryParameters['offset'] == '0'
          ? paginaUmJson
          : paginaDoisJson);
    }));
    await tester.pumpAndSettle();
    expect(find.text('Crucifixo'), findsNothing);

    await tester.tap(find.text('Carregar mais'));
    await tester.pumpAndSettle();
    expect(find.text('Crucifixo'), findsOneWidget);
    expect(find.text('Carregar mais'), findsNothing);
  });
}
