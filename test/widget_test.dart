import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/views/config_ausente_page.dart';

// O teste padrão do flutter create (contador/MyApp) foi removido: o app usa
// TreinoApp e depende do Supabase inicializado. Este teste garante que o
// ambiente funciona e que o app avisa quando faltam as chaves.
void main() {
  testWidgets('Mostra instruções quando faltam as chaves do Supabase',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ConfigAusentePage()));
    expect(find.text('As chaves do Supabase não foram informadas.'),
        findsOneWidget);
    expect(find.textContaining('--dart-define-from-file=env.json'),
        findsOneWidget);
  });
}
