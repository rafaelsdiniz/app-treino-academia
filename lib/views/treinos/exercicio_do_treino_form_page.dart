import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/viewmodels/exercicio_do_treino_form_view_model.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/formulario.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: adicionar ou editar um exercício do treino. O nome pode ser
/// digitado ou escolhido no catálogo da wger (requisito 3 ligado ao 5).
/// Ao salvar, volta true para o detalhe do treino recarregar.
class ExercicioDoTreinoFormPage extends StatefulWidget {
  const ExercicioDoTreinoFormPage({
    super.key,
    required this.repositorio,
    required this.inicial,
  });

  final ExercicioDoTreinoRepository repositorio;

  /// Exercício a editar, ou rascunho sem id (treino e ordem já definidos).
  final ExercicioDoTreino inicial;

  @override
  State<ExercicioDoTreinoFormPage> createState() =>
      _ExercicioDoTreinoFormPageState();
}

class _ExercicioDoTreinoFormPageState extends State<ExercicioDoTreinoFormPage> {
  late final ExercicioDoTreinoFormViewModel _vm;
  final _form = GlobalKey<FormState>();

  late final TextEditingController _nome;
  late final TextEditingController _series;
  late final TextEditingController _repeticoes;
  late final TextEditingController _carga;

  /// Preenchido quando o nome veio do catálogo; some se o nome for editado.
  int? _wgerId;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    _vm = ExercicioDoTreinoFormViewModel(widget.repositorio, inicial: inicial);
    _nome = TextEditingController(text: inicial.nome);
    _series = TextEditingController(text: '${inicial.series}');
    _repeticoes = TextEditingController(text: '${inicial.repeticoes}');
    final carga = inicial.cargaKg;
    _carga = TextEditingController(
      text: carga == null ? '' : ExercicioDoTreino.formatarCarga(carga),
    );
    _wgerId = inicial.wgerExercicioId;
  }

  @override
  void dispose() {
    _nome.dispose();
    _series.dispose();
    _repeticoes.dispose();
    _carga.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _escolherDoCatalogo() async {
    final escolhido = await Navigator.pushNamed(
      context,
      Rotas.escolherExercicio,
    );
    if (escolhido is! Exercicio || !mounted) return;
    setState(() {
      _nome.text = escolhido.nome;
      _wgerId = escolhido.id;
    });
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final inicial = widget.inicial;
    final exercicio = ExercicioDoTreino(
      treinoId: inicial.treinoId,
      nome: _nome.text,
      series: int.parse(_series.text.trim()),
      repeticoes: int.parse(_repeticoes.text.trim()),
      cargaKg: _carga.text.trim().isEmpty
          ? null
          : ExercicioDoTreinoFormViewModel.lerCarga(_carga.text),
      wgerExercicioId: _wgerId,
      ordem: inicial.ordem,
    );
    final salvou = await _vm.salvar(exercicio);
    if (!mounted || !salvou) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _vm.editando ? 'Exercício atualizado.' : 'Exercício adicionado.',
        ),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final apenasNumeros = [FilteringTextInputFormatter.digitsOnly];
    return Scaffold(
      appBar: BarraTopo(
        titulo: _vm.editando ? 'Editar exercício' : 'Novo exercício',
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => Form(
          key: _form,
          child: Column(
            children: [
              Expanded(
                // Rola com o teclado aberto. Column (e não ListView) para todos os
                // campos existirem e serem validados, mesmo fora da tela.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _botaoCatalogo(tema, cores),
                      const RotuloCampo('Nome'),
                      CampoTexto(
                        controller: _nome,
                        rotulo: 'Nome do exercício',
                        dica: 'Ex.: Supino reto',
                        habilitado: !_vm.salvando,
                        capitalizacao: TextCapitalization.sentences,
                        acaoTeclado: TextInputAction.next,
                        maxLength: ExercicioDoTreinoFormViewModel.nomeMaximo,
                        // Nome editado à mão deixa de ser o do catálogo.
                        onChanged: (_) {
                          if (_wgerId != null) setState(() => _wgerId = null);
                        },
                        validator: _vm.validarNome,
                      ),
                      const RotuloCampo('Volume'),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _numero(
                              'Séries',
                              CampoTexto(
                                controller: _series,
                                rotulo: 'Séries',
                                centralizado: true,
                                habilitado: !_vm.salvando,
                                teclado: TextInputType.number,
                                formatos: apenasNumeros,
                                acaoTeclado: TextInputAction.next,
                                validator: _vm.validarSeries,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _numero(
                              'Repetições',
                              CampoTexto(
                                controller: _repeticoes,
                                rotulo: 'Repetições',
                                centralizado: true,
                                habilitado: !_vm.salvando,
                                teclado: TextInputType.number,
                                formatos: apenasNumeros,
                                acaoTeclado: TextInputAction.next,
                                validator: _vm.validarRepeticoes,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _numero(
                              'Carga (kg)',
                              CampoTexto(
                                controller: _carga,
                                rotulo: 'Carga em quilos, opcional',
                                dica: '—',
                                centralizado: true,
                                habilitado: !_vm.salvando,
                                teclado: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                formatos: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.,]'),
                                  ),
                                ],
                                validator: _vm.validarCarga,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Carga é opcional. Para exercícios por tempo (prancha, '
                          'esteira), use as repetições como segundos ou minutos.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: cores.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              BarraSalvar(
                texto: _vm.editando
                    ? 'Salvar alterações'
                    : 'Adicionar exercício',
                salvando: _vm.salvando,
                aoSalvar: _salvar,
                erro: _vm.mensagemErro,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Campo numérico com a legenda pequena embaixo ("Séries").
  Widget _numero(String legenda, Widget campo) {
    final tema = Theme.of(context);
    return Column(
      children: [
        campo,
        const SizedBox(height: 6),
        Text(
          legenda,
          style: tema.textTheme.labelMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Atalho para escolher o exercício no catálogo da wger.
  Widget _botaoCatalogo(ThemeData tema, ColorScheme cores) => Semantics(
    button: true,
    child: ToqueEscala(
      aoTocar: _vm.salvando ? null : _escolherDoCatalogo,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cores.primaryContainer,
          borderRadius: Tema.raioCartao,
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.search, color: cores.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _wgerId == null
                        ? 'Escolher do catálogo'
                        : 'Escolhido do catálogo',
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: cores.primary,
                    ),
                  ),
                  Text(
                    _wgerId == null
                        ? 'Busque entre centenas de exercícios da wger.'
                        : 'Toque para trocar por outro exercício.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              _wgerId == null
                  ? CupertinoIcons.chevron_right
                  : CupertinoIcons.checkmark_circle_fill,
              color: cores.primary,
            ),
          ],
        ),
      ),
    ),
  );
}
