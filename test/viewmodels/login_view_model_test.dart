import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/viewmodels/login_view_model.dart';

/// Falha o teste se o ViewModel chegar a chamar o Supabase.
class _AuthQueNaoPodeSerChamado implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      fail('O AuthService não deveria ser chamado: ${invocation.memberName}');
}

void main() {
  for (final nome in ['A', 'x' * 81]) {
    test('cadastro recusa nome com ${nome.length} caractere(s) antes do banco',
        () async {
      final vm = LoginViewModel(_AuthQueNaoPodeSerChamado())..alternarModo();
      await vm.enviar(nome: nome, email: 'a@b.com', senha: '123456');
      expect(vm.consumirMensagem(), 'O nome deve ter de 2 a 80 caracteres.');
    });
  }
}
