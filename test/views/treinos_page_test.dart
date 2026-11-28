import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/views/perfil/sobre_page.dart';
import 'package:app_treino_academia/views/treinos/treino_detalhe_page.dart';
import 'package:app_treino_academia/views/treinos/treinos_page.dart';

import '../fakes.dart';

final _treinos = [
  Treino(
    id: 1,
    nome: 'Treino A - Peito e tríceps com um nome bem comprido para testar',
    grupoMuscular: GrupoMuscular.peito,
    diaSemana: 1,
    duracaoMinutos: 60,
    observacoes: 'Supino reto, supino inclinado, crucifixo e tríceps corda.',
    criadoPorEmail: 'aluno.com.email.bem.comprido@unitins.br',
    criadoEm: DateTime.utc(2026, 11, 25, 13, 5),
  ),
  const Treino(
      id: 2,
      nome: 'Treino B - Costas',
      grupoMuscular: GrupoMuscular.costas,
      diaSemana: 2),
];

/// Simula um celular pequeno (360x640), como pede o requisito 1.
void _celularPequeno(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _abrirLista(WidgetTester tester, TreinoRepositoryFalso repo) async {
  await tester.pumpWidget(MaterialApp(home: TreinosPage(repositorio: repo)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lista mostra os cards sem overflow em 360x640', (tester) async {
    _celularPequeno(tester);
    await _abrirLista(tester, TreinoRepositoryFalso(_treinos));

    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(find.textContaining('Costas • Terça-feira • 60 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('excluir pede confirmação e só exclui se confirmar',
      (tester) async {
    final repo = TreinoRepositoryFalso(_treinos);
    await _abrirLista(tester, repo);

    await tester.tap(find.byTooltip('Opções do treino').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir treino?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.chamadas.where((c) => c.startsWith('excluir')), isEmpty);

    await tester.tap(find.byTooltip('Opções do treino').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(repo.chamadas, contains('excluir 2'));
    expect(find.text('Treino B - Costas'), findsNothing);
    expect(find.textContaining('excluído'), findsOneWidget); // SnackBar
  });

  testWidgets('painel de filtros aplica o grupo e mostra o Badge',
      (tester) async {
    _celularPequeno(tester);
    final repo = TreinoRepositoryFalso(_treinos);
    await _abrirLista(tester, repo);

    await tester.tap(find.byTooltip('Filtrar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'painel sem overflow');

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Costas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Costas'));
    await tester.pump();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(repo.ultimoFiltro?.grupoMuscular, GrupoMuscular.costas);
    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(find.textContaining('Treino A'), findsNothing);
    expect(find.text('1'), findsOneWidget); // Badge com 1 filtro ativo

    // Sem resultado: estado vazio com botão para limpar.
    await tester.tap(find.byTooltip('Filtrar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Dom'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dom'));
    await tester.pump();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum treino com esses filtros'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(repo.ultimoFiltro?.vazio, isTrue);
  });

  testWidgets('busca por nome consulta depois da espera', (tester) async {
    final repo = TreinoRepositoryFalso(_treinos);
    await _abrirLista(tester, repo);

    await tester.enterText(find.byType(TextField), 'costas');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(repo.ultimoFiltro?.busca, 'costas');
    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(find.textContaining('Treino A'), findsNothing);
  });

  testWidgets('detalhe do treino sem overflow em 360x640', (tester) async {
    _celularPequeno(tester);
    await tester.pumpWidget(
        MaterialApp(home: TreinoDetalhePage(treino: _treinos.first)));

    expect(find.text('Peito'), findsOneWidget);
    expect(find.text('Segunda-feira'), findsOneWidget);
    expect(find.text('aluno.com.email.bem.comprido@unitins.br'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Editar treino'), 200);
    expect(find.text('Editar treino'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('data do detalhe no formato brasileiro', () {
    final texto = TreinoDetalhePage.formatarData(DateTime(2026, 11, 5, 9, 7));
    expect(texto, '05/11/2026 às 09:07');
  });

  testWidgets('Sobre sem overflow em 360x640', (tester) async {
    _celularPequeno(tester);
    await tester.pumpWidget(const MaterialApp(home: SobrePage()));
    await tester.pumpAndSettle();

    expect(find.text('João Vitor Araújo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
