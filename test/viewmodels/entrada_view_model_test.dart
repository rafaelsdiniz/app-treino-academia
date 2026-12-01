import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_treino_academia/repositories/preferencias_repository.dart';
import 'package:app_treino_academia/viewmodels/entrada_view_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('mostra a introdução só na primeira vez de cada usuário', () async {
    final prefs = PreferenciasRepository();

    final primeira = EntradaViewModel(prefs, 'u1');
    await primeira.carregar();
    expect(primeira.mostrarIntroducao, isTrue);

    await primeira.concluirIntroducao();
    expect(primeira.mostrarIntroducao, isFalse);

    final depois = EntradaViewModel(prefs, 'u1');
    await depois.carregar();
    expect(depois.mostrarIntroducao, isFalse);

    final outroUsuario = EntradaViewModel(prefs, 'u2');
    await outroUsuario.carregar();
    expect(outroUsuario.mostrarIntroducao, isTrue);
  });
}
