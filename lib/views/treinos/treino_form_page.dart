import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/formulario.dart';

/// VIEW: cadastro e edição de treino, com validação (requisitos 1 e 5).
///
/// As regras de validação ficam no TreinoFormViewModel; aqui só ligamos os
/// validators. Ao salvar com sucesso, volta `true` para a tela anterior
/// recarregar a lista (Navigator.pop(context, true)).
class TreinoFormPage extends StatefulWidget {
  const TreinoFormPage({
    super.key,
    required this.repositorio,
    this.original,
    this.diaInicial,
  });

  final TreinoRepository repositorio;
  final Treino? original;

  /// Dia da semana já marcado num treino novo (1 = segunda).
  final int? diaInicial;

  @override
  State<TreinoFormPage> createState() => _TreinoFormPageState();
}

class _TreinoFormPageState extends State<TreinoFormPage> {
  late final TreinoFormViewModel _vm;
  final _form = GlobalKey<FormState>();

  late final TextEditingController _nome;
  late final TextEditingController _duracao;
  late final TextEditingController _observacoes;
  GrupoMuscular? _grupo;
  int? _dia;

  static const _duracoesRapidas = [30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _vm = TreinoFormViewModel(widget.repositorio, original: widget.original);
    // Em edição, os campos já começam com os dados do treino.
    final original = widget.original;
    _nome = TextEditingController(text: original?.nome ?? '');
    _duracao = TextEditingController(
      text: (original?.duracaoMinutos ?? 60).toString(),
    );
    _observacoes = TextEditingController(text: original?.observacoes ?? '');
    _grupo = original?.grupoMuscular;
    _dia = original?.diaSemana ?? widget.diaInicial;
  }

  @override
  void dispose() {
    _nome.dispose();
    _duracao.dispose();
    _observacoes.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;

    final treino = Treino(
      nome: _nome.text,
      grupoMuscular: _grupo!,
      diaSemana: _dia!,
      duracaoMinutos: int.parse(_duracao.text.trim()),
      observacoes: _observacoes.text,
    );
    final salvou = await _vm.salvar(treino);
    if (!mounted || !salvou) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _vm.editando ? 'Treino atualizado.' : 'Treino cadastrado.',
        ),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BarraTopo(titulo: _vm.editando ? 'Editar treino' : 'Novo treino'),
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
                    _previa(),
                    const RotuloCampo('Nome'),
                    CampoTexto(
                      controller: _nome,
                      rotulo: 'Nome do treino',
                      dica: 'Ex.: Peito e tríceps',
                      habilitado: !_vm.salvando,
                      capitalizacao: TextCapitalization.sentences,
                      acaoTeclado: TextInputAction.next,
                      maxLength: TreinoFormViewModel.nomeMaximo,
                      validator: _vm.validarNome,
                    ),
                    const RotuloCampo('Grupo muscular'),
                    _grupos(),
                    const RotuloCampo('Dia da semana'),
                    _dias(),
                    const RotuloCampo('Duração'),
                    _duracaoCampos(),
                    const RotuloCampo('Observações', detalhe: 'opcional'),
                    CampoTexto(
                      controller: _observacoes,
                      rotulo: 'Observações',
                      dica: 'Ex.: aquecer bem os ombros antes',
                      habilitado: !_vm.salvando,
                      maxLines: 4,
                      maxLength: TreinoFormViewModel.observacoesMaximo,
                      capitalizacao: TextCapitalization.sentences,
                      validator: _vm.validarObservacoes,
                    ),
                  ],
                ),
              ),
            ),
            BarraSalvar(
              texto: _vm.editando ? 'Salvar alterações' : 'Salvar treino',
              salvando: _vm.salvando,
              aoSalvar: _salvar,
              erro: _vm.mensagemErro,
            ),
          ],
        ),
      ),
    ),
  );

  /// Como o treino vai aparecer na lista, atualizado enquanto digita.
  Widget _previa() {
    final tema = Theme.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: Tema.raioDestaque,
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Image.asset(
                  _grupo == null
                      ? Capas.treinoDeHoje
                      : Capas.doGrupoMuscular(_grupo!),
                  key: ValueKey(_grupo),
                  fit: BoxFit.cover,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x1A000000), Color(0xE6000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: ListenableBuilder(
                  listenable: Listenable.merge([_nome, _duracao]),
                  builder: (context, _) => Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          if (_dia != null) DiaSemana.nome(_dia!).toUpperCase(),
                          if (_grupo != null) _grupo!.rotulo.toUpperCase(),
                        ].join(' • ').ouSeVazio('PRÉVIA DO TREINO'),
                        style: tema.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _nome.text.trim().ouSeVazio('Seu novo treino'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_duracao.text.trim().ouSeVazio('—')} min',
                        style: Tema.numeros(Colors.white, tamanho: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Grade com a foto de cada grupo muscular.
  Widget _grupos() => FormField<GrupoMuscular>(
    initialValue: _grupo,
    validator: (grupo) => grupo == null ? 'Escolha o grupo muscular.' : null,
    builder: (campo) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final grupo in GrupoMuscular.values)
              _FotoOpcao(
                imagem: Capas.doGrupoMuscular(grupo),
                rotulo: grupo.rotulo,
                selecionada: grupo == _grupo,
                aoTocar: _vm.salvando
                    ? null
                    : () {
                        setState(() => _grupo = grupo);
                        campo.didChange(grupo);
                      },
              ),
          ],
        ),
        ErroCampo(campo.errorText),
      ],
    ),
  );

  /// Os 7 dias lado a lado, de segunda a domingo.
  Widget _dias() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return FormField<int>(
      initialValue: _dia,
      validator: (dia) => dia == null ? 'Escolha o dia da semana.' : null,
      builder: (campo) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var dia = 1; dia <= 7; dia++) ...[
                if (dia > 1) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: dia == _dia,
                    label: DiaSemana.nome(dia),
                    child: ExcludeSemantics(
                      child: GestureDetector(
                        onTap: _vm.salvando
                            ? null
                            : () {
                                setState(() => _dia = dia);
                                campo.didChange(dia);
                              },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dia == _dia
                                ? cores.primary
                                : cores.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: dia == _dia
                                  ? cores.primary
                                  : cores.outlineVariant.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            DiaSemana.curto(dia).toUpperCase(),
                            style: tema.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: dia == _dia
                                  ? cores.onPrimary
                                  : cores.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          ErroCampo(campo.errorText),
        ],
      ),
    );
  }

  /// Campo de minutos e atalhos para as durações mais comuns.
  Widget _duracaoCampos() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CampoTexto(
        controller: _duracao,
        rotulo: 'Duração em minutos',
        sufixo: 'min',
        habilitado: !_vm.salvando,
        teclado: TextInputType.number,
        formatos: [FilteringTextInputFormatter.digitsOnly],
        validator: _vm.validarDuracao,
      ),
      const SizedBox(height: 10),
      ListenableBuilder(
        listenable: _duracao,
        builder: (context, _) => Row(
          children: [
            for (final minutos in _duracoesRapidas) ...[
              if (minutos != _duracoesRapidas.first) const SizedBox(width: 8),
              Expanded(
                child: Pilula(
                  rotulo: '$minutos min',
                  selecionada: _duracao.text.trim() == '$minutos',
                  aoTocar: _vm.salvando
                      ? null
                      : () => _duracao.text = '$minutos',
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

/// Opção com foto (grupo muscular): borda laranja e ✓ quando escolhida.
class _FotoOpcao extends StatelessWidget {
  const _FotoOpcao({
    required this.imagem,
    required this.rotulo,
    required this.selecionada,
    required this.aoTocar,
  });

  final String imagem;
  final String rotulo;
  final bool selecionada;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selecionada,
      label: rotulo,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: aoTocar,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: Tema.raioCartao,
              border: Border.all(
                color: selecionada ? cores.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(imagem, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xCC000000)],
                        stops: [0.35, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Text(
                      rotulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selecionada)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: cores.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: cores.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on String {
  /// O próprio texto, ou [alternativa] quando vazio.
  String ouSeVazio(String alternativa) => isEmpty ? alternativa : this;
}
