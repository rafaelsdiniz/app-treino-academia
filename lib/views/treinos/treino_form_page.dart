import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class TreinoFormPage extends StatefulWidget {
  const TreinoFormPage({super.key, required this.repositorio, this.original});

  final TreinoRepository repositorio;
  final Treino? original;

  @override
  State<TreinoFormPage> createState() => _TreinoFormPageState();
}

class _TreinoFormPageState extends State<TreinoFormPage> {
  final _form = GlobalKey<FormState>();
  late final _vm = TreinoFormViewModel(widget.repositorio, original: widget.original);
  late String _nome = widget.original?.nome ?? '';
  late String _duracao = (widget.original?.duracaoMinutos ?? 60).toString();
  late String _observacoes = widget.original?.observacoes ?? '';
  late GrupoMuscular _grupo = widget.original?.grupoMuscular ?? GrupoMuscular.values.first;
  late int _dia = widget.original?.diaSemana ?? 1;

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_vm.salvando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final salvou = await _vm.salvar(Treino(
      nome: _nome.trim(),
      grupoMuscular: _grupo,
      diaSemana: _dia,
      duracaoMinutos: int.parse(_duracao),
      observacoes: _observacoes.trim(),
    ));
    if (mounted && salvou) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => PopScope(
          canPop: !_vm.salvando,
          child: Scaffold(
            appBar: AppBar(title: Text(_vm.editando ? 'Editar treino' : 'Novo treino')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              initialValue: _nome,
                              enabled: !_vm.salvando,
                              decoration: const InputDecoration(labelText: 'Nome do treino'),
                              validator: _vm.validarNome,
                              onChanged: (valor) => _nome = valor,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<GrupoMuscular>(
                              initialValue: _grupo,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Grupo muscular'),
                              items: GrupoMuscular.values.map((grupo) =>
                                DropdownMenuItem(value: grupo, child: Text(grupo.rotulo))
                              ).toList(),
                              onChanged: _vm.salvando ? null : (valor) => _grupo = valor!,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<int>(
                              initialValue: _dia,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Dia da semana'),
                              items: DiaSemana.nomes.entries.map((dia) =>
                                DropdownMenuItem(value: dia.key, child: Text(dia.value))
                              ).toList(),
                              onChanged: _vm.salvando ? null : (valor) => _dia = valor!,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              initialValue: _duracao,
                              enabled: !_vm.salvando,
                              decoration: const InputDecoration(labelText: 'Duração (minutos)'),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: _vm.validarDuracao,
                              onChanged: (valor) => _duracao = valor,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              initialValue: _observacoes,
                              enabled: !_vm.salvando,
                              maxLines: 3,
                              decoration: const InputDecoration(labelText: 'Observações (opcional)'),
                              validator: _vm.validarObservacoes,
                              onChanged: (valor) => _observacoes = valor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_vm.mensagemErro case final erro?) ...[
                    const SizedBox(height: 16),
                    Text(erro, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _vm.salvando ? null : _salvar,
                    child: Text(_vm.salvando ? 'Salvando…' : 'Salvar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
