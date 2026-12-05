import 'package:cupertino_ui/cupertino_ui.dart';

/// Alerta "Tem certeza?" no estilo iOS. Devolve true só se o usuário
/// tocar no botão de [acao] (em vermelho, por ser uma ação destrutiva).
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  required String acao,
}) async {
  final resposta = await showCupertinoDialog<bool>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
