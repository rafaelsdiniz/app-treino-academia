import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/views/perfil/perfil_page.dart';

import '../fakes.dart';

/// Só desenha a tela; nenhum método do AuthService é chamado.
class _AuthFalso implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _abrir(WidgetTester tester, PerfilRepositoryFalso repo) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: PerfilPage(
      usuarioId: 'u1',
      email: 'aluno.com.email.bem.comprido@unitins.br',
      nomePadrao: 'Rafa',
      fotoUrl: null,
      repositorio: repo,
      auth: _AuthFalso(),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('perfil completo mostra medidas sem overflow em 360x640',
      (tester) async {
    await _abrir(
      tester,
      PerfilRepositoryFalso(Perfil(
        id: 'u1',
        nome: 'Rafael Diniz',
        objetivo: Objetivo.hipertrofia,
        nivel: NivelTreino.avancado,
        pesoKg: 78.5,
        alturaCm: 180,
        dataNascimento: DateTime(2003, 4, 9),
      )),
    );

    expect(find.text('PERFIL'), findsOneWidget);
    expect(find.text('Rafael Diniz'), findsOneWidget);
    expect(find.text('Ganhar massa'), findsOneWidget);
    expect(find.text('Avançado'), findsOneWidget);
    expect(find.text('IMC'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem perfil gravado usa o nome do login e convida a completar',
      (tester) async {
    await _abrir(tester, PerfilRepositoryFalso());

    expect(find.text('Rafa'), findsOneWidget);
    expect(find.text('Conte seu objetivo e nível'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4));
  });
}
