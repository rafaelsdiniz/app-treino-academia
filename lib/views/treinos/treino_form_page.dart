import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';

/// VIEW: cadastro e edição de treino, com validação (requisitos 1 e 5).
///
/// TODO(Pedro Lucas): montar o formulário:
///   - `Form` + `GlobalKey<FormState>`;
///   - TextFormField nome (validator: _vm.validarNome);
///   - `DropdownButtonFormField<GrupoMuscular>` (GrupoMuscular.values);
///   - `DropdownButtonFormField<int>` dia da semana (DiaSemana.nomes);
///   - TextFormField duração (só números, validator: _vm.validarDuracao);
///   - TextFormField observações (maxLines: 3, validator: _vm.validarObservacoes);
///   - botão Salvar: se _form.currentState!.validate(), monta o Treino e chama
///     _vm.salvar; se true -> Navigator.pop(context, true).
///   - em edição (_vm.editando), preencher os campos com widget.original.
///   Critério de pronto: não salva com campos inválidos, mostra a mensagem
///   embaixo do campo, e sem overflow com o teclado aberto.
class TreinoFormPage extends StatefulWidget {
  const TreinoFormPage({super.key, required this.repositorio, this.original});

  final TreinoRepository repositorio;
  final Treino? original;

  @override
  State<TreinoFormPage> createState() => _TreinoFormPageState();
}

class _TreinoFormPageState extends State<TreinoFormPage> {
  late final TreinoFormViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = TreinoFormViewModel(widget.repositorio, original: widget.original);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(_vm.editando ? 'Editar treino' : 'Novo treino')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Formulário em construção (Pedro).',
                textAlign: TextAlign.center),
          ),
        ),
      );
}
