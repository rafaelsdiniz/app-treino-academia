import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final vm = TreinoFormViewModel(
    TreinoRepository(SupabaseClient('http://localhost', 'chave-falsa')),
  );

  test('nome obrigatório, com 2 a 80 caracteres após remover espaços', () {
    for (final nome in [null, ' ', ' A ', 'a' * 81]) {
      expect(vm.validarNome(nome), isNotNull);
    }
    expect(vm.validarNome(' AB '), isNull);
    expect(vm.validarNome('a' * 80), isNull);
  });

  test('duração inteira entre 5 e 300 minutos', () {
    for (final valor in [null, '', 'abc', '4', '301', '5.5', '0x10']) {
      expect(vm.validarDuracao(valor), isNotNull);
    }
    expect(vm.validarDuracao('5'), isNull);
    expect(vm.validarDuracao('300'), isNull);
  });

  test('observações opcionais com até 500 caracteres', () {
    expect(vm.validarObservacoes(null), isNull);
    expect(vm.validarObservacoes(''), isNull);
    expect(vm.validarObservacoes('a' * 500), isNull);
    expect(vm.validarObservacoes('a' * 501), isNotNull);
  });
}
