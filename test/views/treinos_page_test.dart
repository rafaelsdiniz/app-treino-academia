import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDialogAction, CupertinoSearchTextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/views/catalogo/exercicio_detalhe_page.dart';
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

    // Agrupados por dia: o título do dia substitui o "Seg"/"Ter" antigo.
    expect(find.text('SEGUNDA-FEIRA'), findsOneWidget);
    expect(find.text('TERÇA-FEIRA'), findsOneWidget);
    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(find.text('60 min'), findsNWidgets(2));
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
    await tester.tap(find.widgetWithText(CupertinoDialogAction, 'Excluir'));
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

    // O campo de busca só vira o campo "ativo" de verdade depois de um
    // toque (ele some atrás do título grande antes disso).
    await tester.tap(find.byType(CupertinoSearchTextField), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoSearchTextField), 'costas');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(repo.ultimoFiltro?.busca, 'costas');
    expect(find.text('Treino B - Costas'), findsOneWidget);
    expect(find.textContaining('Treino A'), findsNothing);
  });

  testWidgets('detalhe do treino lista os exercícios sem overflow em 360x640',
      (tester) async {
    _celularPequeno(tester);
    final exercicios = ExercicioDoTreinoRepositoryFalso(const [
      ExercicioDoTreino(id: 7, treinoId: 1, nome: 'Supino reto',
          series: 4, repeticoes: 10, cargaKg: 40),
      ExercicioDoTreino(id: 8, treinoId: 1, nome: 'Crucifixo',
          series: 3, repeticoes: 12, cargaKg: 12.5, ordem: 1),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: TreinoDetalhePage(
        treinos: TreinoRepositoryFalso(_treinos),
        exercicios: exercicios,
        treino: _treinos.first,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('SEGUNDA-FEIRA'), findsOneWidget);
    expect(find.text('2 exercícios'), findsOneWidget);
    expect(find.text('Supino reto'), findsOneWidget);
    expect(find.text('4 × 10 • 40 kg'), findsOneWidget);
    expect(find.text('3 × 12 • 12,5 kg'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Excluir treino'), 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('remover exercício pede confirmação', (tester) async {
    final exercicios = ExercicioDoTreinoRepositoryFalso(const [
      ExercicioDoTreino(id: 7, treinoId: 1, nome: 'Supino reto'),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: TreinoDetalhePage(
        treinos: TreinoRepositoryFalso(_treinos),
        exercicios: exercicios,
        treino: _treinos.first,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Supino reto'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Remover exercício?'), findsOneWidget);
    await tester.tap(find.widgetWithText(CupertinoDialogAction, 'Remover'));
    await tester.pumpAndSettle();

    expect(exercicios.chamadas, contains('excluir 7'));
    expect(find.text('Supino reto'), findsNothing);
    expect(find.text('Nenhum exercício ainda'), findsOneWidget);
  });

  testWidgets('exercício ligado à wger abre o detalhe no toque',
      (tester) async {
    late Uri chamada;
    final catalogo = ExercicioRepository(WgerService(
      client: MockClient((req) async {
        chamada = req.url;
        return http.Response(
          '{"id":73,"category":{"id":11,"name":"Chest"},"muscles":[],'
          '"equipment":[],"images":[],"translations":[{"id":3,'
          '"name":"Supino reto","language":7,'
          '"description":"<p>Deite no banco e empurre.</p>"}]}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    ));
    await tester.pumpWidget(MaterialApp(
      home: TreinoDetalhePage(
        treinos: TreinoRepositoryFalso(_treinos),
        exercicios: ExercicioDoTreinoRepositoryFalso(const [
          ExercicioDoTreino(
              id: 7, treinoId: 1, nome: 'Supino reto', wgerExercicioId: 73),
          ExercicioDoTreino(id: 8, treinoId: 1, nome: 'Digitado', ordem: 1),
        ]),
        treino: _treinos.first,
        catalogo: catalogo,
      ),
      onGenerateRoute: (settings) => settings.name == Rotas.exercicioDetalhe
          ? MaterialPageRoute<void>(
              builder: (_) => ExercicioDetalhePage(
                  exercicio: settings.arguments! as Exercicio))
          : null,
    ));
    await tester.pumpAndSettle();

    // A wger já foi consultada para a foto; só o ligado ganha o lápis.
    expect(chamada.path, '/api/v2/exerciseinfo/73/');
    expect(find.byTooltip('Editar exercício'), findsOneWidget);
    await tester.tap(find.text('Supino reto'));
    await tester.pumpAndSettle();

    expect(chamada.path, '/api/v2/exerciseinfo/73/');
    expect(find.byType(ExercicioDetalhePage), findsOneWidget);
    expect(find.text('Deite no banco e empurre.'), findsOneWidget);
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

  testWidgets('sem treinos mostra a semana livre e monta o plano sugerido',
      (tester) async {
    _celularPequeno(tester);
    final repo = TreinoRepositoryFalso();
    await _abrirLista(tester, repo);

    expect(find.text('Sua semana está livre'), findsOneWidget);
    expect(find.text('SEGUNDA-FEIRA'), findsOneWidget);
    expect(find.text('Adicionar treino'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Usar plano sugerido'));
    await tester.pumpAndSettle();

    expect(repo.chamadas, contains('plano sugerido'));
    expect(find.text('Sua semana está livre'), findsNothing);
    expect(find.text('Treino 1'), findsOneWidget);
  });
}
