import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/viewmodels/perfil_form_view_model.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/formulario.dart';
import 'package:app_treino_academia/views/widgets/seletor.dart';

/// VIEW: editar os dados básicos do perfil. Ao salvar, volta true para a
/// tela de perfil recarregar.
class PerfilFormPage extends StatefulWidget {
  const PerfilFormPage({
    super.key,
    required this.repositorio,
    required this.original,
  });

  final PerfilRepository repositorio;
  final Perfil original;

  @override
  State<PerfilFormPage> createState() => _PerfilFormPageState();
}

class _PerfilFormPageState extends State<PerfilFormPage> {
  late final PerfilFormViewModel _vm;
  final _form = GlobalKey<FormState>();

  late final TextEditingController _nome;
  late final TextEditingController _peso;
  late final TextEditingController _altura;
  Objetivo? _objetivo;
  NivelTreino? _nivel;
  DateTime? _nascimento;

  @override
  void initState() {
    super.initState();
    final original = widget.original;
    _vm = PerfilFormViewModel(widget.repositorio);
    _nome = TextEditingController(text: original.nome);
    final peso = original.pesoKg;
    _peso = TextEditingController(
      text: peso == null
          ? ''
          : peso == peso.roundToDouble()
          ? peso.toStringAsFixed(0)
          : '$peso'.replaceAll('.', ','),
    );
    _altura = TextEditingController(text: original.alturaCm?.toString() ?? '');
    _objetivo = original.objetivo;
    _nivel = original.nivel;
    _nascimento = original.dataNascimento;
  }

  @override
  void dispose() {
    _nome.dispose();
    _peso.dispose();
    _altura.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _escolherNascimento() async {
    final hoje = DateTime.now();
    final escolha = await abrirSeletorData(
      context,
      titulo: 'Data de nascimento',
      inicial: _nascimento ?? DateTime(hoje.year - 20, hoje.month, hoje.day),
      minima: DateTime(1900),
      maxima: hoje,
    );
    if (escolha != null) setState(() => _nascimento = escolha);
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final perfil = Perfil(
      id: widget.original.id,
      nome: _nome.text,
      objetivo: _objetivo,
      nivel: _nivel,
      pesoKg: _peso.text.trim().isEmpty
          ? null
          : PerfilFormViewModel.lerDecimal(_peso.text),
      alturaCm: int.tryParse(_altura.text.trim()),
      dataNascimento: _nascimento,
    );
    final salvou = await _vm.salvar(perfil);
    if (!mounted || !salvou) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Perfil atualizado.')));
    Navigator.pop(context, true);
  }

  static String _data(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/${data.year}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BarraTopo(titulo: 'Editar perfil'),
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Form(
        key: _form,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const RotuloCampo('Nome'),
                    CampoTexto(
                      controller: _nome,
                      rotulo: 'Nome',
                      dica: 'Como quer ser chamado',
                      habilitado: !_vm.salvando,
                      capitalizacao: TextCapitalization.words,
                      acaoTeclado: TextInputAction.next,
                      autofill: const [AutofillHints.name],
                      validator: _vm.validarNome,
                    ),
                    const RotuloCampo('Nascimento', detalhe: 'opcional'),
                    _campoData(),
                    const RotuloCampo('Medidas', detalhe: 'opcional'),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CampoTexto(
                            controller: _peso,
                            rotulo: 'Peso em quilos',
                            dica: 'Peso',
                            sufixo: 'kg',
                            habilitado: !_vm.salvando,
                            teclado: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            formatos: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            acaoTeclado: TextInputAction.next,
                            validator: _vm.validarPeso,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CampoTexto(
                            controller: _altura,
                            rotulo: 'Altura em centímetros',
                            dica: 'Altura',
                            sufixo: 'cm',
                            habilitado: !_vm.salvando,
                            teclado: TextInputType.number,
                            formatos: [FilteringTextInputFormatter.digitsOnly],
                            validator: _vm.validarAltura,
                          ),
                        ),
                      ],
                    ),
                    const RotuloCampo('Objetivo'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final objetivo in Objetivo.values)
                          Pilula(
                            rotulo: objetivo.rotulo,
                            selecionada: objetivo == _objetivo,
                            aoTocar: _vm.salvando
                                ? null
                                : () => setState(() => _objetivo = objetivo),
                          ),
                      ],
                    ),
                    const RotuloCampo('Nível'),
                    Row(
                      children: [
                        for (final nivel in NivelTreino.values) ...[
                          if (nivel != NivelTreino.values.first)
                            const SizedBox(width: 8),
                          Expanded(
                            child: Pilula(
                              rotulo: nivel.rotulo,
                              selecionada: nivel == _nivel,
                              aoTocar: _vm.salvando
                                  ? null
                                  : () => setState(() => _nivel = nivel),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            BarraSalvar(
              texto: 'Salvar perfil',
              salvando: _vm.salvando,
              aoSalvar: _salvar,
              erro: _vm.mensagemErro,
            ),
          ],
        ),
      ),
    ),
  );

  /// Parece um campo de texto, mas abre o seletor de data (sem teclado).
  Widget _campoData() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final valor = _nascimento == null ? null : _data(_nascimento!);
    return Semantics(
      button: true,
      label: 'Data de nascimento: ${valor ?? 'não informada'}',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: _vm.salvando ? null : _escolherNascimento,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: cores.surfaceContainerLowest,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: cores.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valor ?? 'Escolher data',
                    style: valor == null
                        ? tema.textTheme.bodyLarge?.copyWith(
                            color: cores.onSurfaceVariant.withValues(
                              alpha: 0.6,
                            ),
                          )
                        : Tema.numeros(cores.onSurface, tamanho: 16),
                  ),
                ),
                Icon(CupertinoIcons.calendar, color: cores.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
