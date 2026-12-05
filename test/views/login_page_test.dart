import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/views/auth/login_page.dart';

/// A tela só é desenhada aqui; nenhum método do AuthService é chamado.
class _AuthFalso implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthService _authSemRede() => _AuthFalso();

void main() {
  testWidgets('login e cadastro sem overflow em 360x640', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _authSemRede())));
    expect(find.text('Entre no muque'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Criar conta'));
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();
    expect(find.text('Crie sua conta'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Como quer ser chamado(a)'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('olho da senha mostra e esconde o texto', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _authSemRede())));
    TextField senha() =>
        tester.widget(find.widgetWithText(TextField, 'Mínimo de 6 caracteres'));

    expect(senha().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(senha().obscureText, isFalse);
  });
}
