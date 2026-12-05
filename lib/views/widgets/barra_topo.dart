import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoButton;
import 'package:material_ui/material_ui.dart';

/// Barra de topo padrão do app: título centralizado em caixa alta (estilo
/// no AppBarTheme do Tema) e "voltar" com a seta do iOS quando a tela foi
/// aberta por cima de outra.
class BarraTopo extends StatelessWidget implements PreferredSizeWidget {
  const BarraTopo({super.key, required this.titulo, this.acoes = const []});

  final String titulo;
  final List<Widget> acoes;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        title: Text(titulo.toUpperCase()),
        leading: Navigator.canPop(context) ? const BotaoVoltar() : null,
        automaticallyImplyLeading: false,
        actions: [...acoes, const SizedBox(width: 8)],
      );
}

/// Seta de voltar no estilo iOS, com o tamanho de toque de 44 pt.
class BotaoVoltar extends StatelessWidget {
  const BotaoVoltar({super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'Voltar',
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.maybePop(context),
          child: Icon(CupertinoIcons.chevron_back,
              color: Theme.of(context).colorScheme.onSurface),
        ),
      );
}
