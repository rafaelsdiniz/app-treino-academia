import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Seletor de data estilo iOS. Devolve null se o usuário cancelar.
Future<DateTime?> abrirSeletorData(
  BuildContext context, {
  required String titulo,
  required DateTime inicial,
  required DateTime minima,
  required DateTime maxima,
}) {
  var escolhida = inicial;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => _Folha(
      titulo: titulo,
      aoConcluir: () => Navigator.pop(context, escolhida),
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: inicial,
        minimumDate: minima,
        maximumDate: maxima,
        dateOrder: DatePickerDateOrder.dmy,
        onDateTimeChanged: (data) => escolhida = data,
      ),
    ),
  );
}

/// Folha que sobe de baixo com "Cancelar / título / Concluído".
class _Folha extends StatelessWidget {
  const _Folha({
    required this.titulo,
    required this.aoConcluir,
    required this.child,
  });

  final String titulo;
  final VoidCallback aoConcluir;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        height: 300,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  Text(titulo, style: Theme.of(context).textTheme.titleSmall),
                  CupertinoButton(
                    onPressed: aoConcluir,
                    child: const Text('Concluído'),
                  ),
                ],
              ),
              Expanded(child: child),
            ],
          ),
        ),
      );
}
