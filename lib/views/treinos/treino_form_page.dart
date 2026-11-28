import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';

/// VIEW: cadastro e edição de treino, com validação (requisitos 1 e 5).
///
/// As regras de validação ficam no TreinoFormViewModel; aqui só ligamos os
/// validators. Ao salvar com sucesso, volta `true` para a tela anterior
/// recarregar a lista (Navigator.pop(context, true)).
class TreinoFormPage extends StatefulWidget {
  const TreinoFormPage({super.key, required this.repositorio, this.original});

  final TreinoRepository repositorio;
  final Treino? original;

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

  @override
  void initState() {
    super.initState();
    _vm = TreinoFormViewModel(widget.repositorio, original: widget.original);
    // Em edição, os campos já começam com os dados do treino.
    final original = widget.original;
    _nome = TextEditingController(text: original?.nome ?? '');
    _duracao = TextEditingController(
        text: (original?.duracaoMinutos ?? 60).toString());
    _observacoes = TextEditingController(text: original?.observacoes ?? '');
    _grupo = original?.grupoMuscular;
    _dia = original?.diaSemana;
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
    if (!mounted) return;
    if (salvou) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_vm.editando ? 'Treino atualizado.' : 'Treino cadastrado.'),
      ));
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(_vm.editando ? 'Editar treino' : 'Novo treino')),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => Form(
              key: _form,
              // ListView rola com o teclado aberto: sem overflow.
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nome,
                            enabled: !_vm.salvando,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            maxLength: TreinoFormViewModel.nomeMaximo,
                            decoration: const InputDecoration(
                              labelText: 'Nome do treino',
                              hintText: 'Ex.: Treino A - Peito e tríceps',
                              prefixIcon: Icon(Icons.edit_note_rounded),
                            ),
                            validator: _vm.validarNome,
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<GrupoMuscular>(
                            initialValue: _grupo,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Grupo muscular',
                              prefixIcon: Icon(Icons.fitness_center_rounded),
                            ),
                            items: [
                              for (final g in GrupoMuscular.values)
                                DropdownMenuItem(value: g, child: Text(g.rotulo)),
                            ],
                            onChanged: _vm.salvando
                                ? null
                                : (g) => setState(() => _grupo = g),
                            validator: (g) =>
                                g == null ? 'Escolha o grupo muscular.' : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            initialValue: _dia,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Dia da semana',
                              prefixIcon: Icon(Icons.calendar_today_rounded),
                            ),
                            items: [
                              for (final dia in DiaSemana.nomes.entries)
                                DropdownMenuItem(
                                    value: dia.key, child: Text(dia.value)),
                            ],
                            onChanged: _vm.salvando
                                ? null
                                : (d) => setState(() => _dia = d),
                            validator: (d) =>
                                d == null ? 'Escolha o dia da semana.' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _duracao,
                            enabled: !_vm.salvando,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Duração',
                              suffixText: 'min',
                              helperText:
                                  'Entre ${TreinoFormViewModel.duracaoMinima} e '
                                  '${TreinoFormViewModel.duracaoMaxima} minutos',
                              prefixIcon: Icon(Icons.timer_outlined),
                            ),
                            validator: _vm.validarDuracao,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _observacoes,
                            enabled: !_vm.salvando,
                            maxLines: 3,
                            maxLength: TreinoFormViewModel.observacoesMaximo,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Observações (opcional)',
                              alignLabelWithHint: true,
                              prefixIcon: Icon(Icons.notes_rounded),
                            ),
                            validator: _vm.validarObservacoes,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_vm.mensagemErro != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _vm.mensagemErro!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    // Desabilitado enquanto salva: impede gravar duas vezes.
                    onPressed: _vm.salvando ? null : _salvar,
                    icon: _vm.salvando
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(_vm.salvando ? 'Salvando...' : 'Salvar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
