import 'package:material_ui/material_ui.dart';

/// Resposta de toque estilo iOS: encolhe e desvanece um pouco enquanto
/// pressionado, sem ripple. Usado no lugar de InkWell nos cartões do app.
class ToqueEscala extends StatefulWidget {
  const ToqueEscala({super.key, required this.child, this.aoTocar});

  final Widget child;
  final VoidCallback? aoTocar;

  @override
  State<ToqueEscala> createState() => _ToqueEscalaState();
}

class _ToqueEscalaState extends State<ToqueEscala> {
  var _pressionado = false;

  void _definir(bool valor) {
    if (widget.aoTocar == null) return;
    setState(() => _pressionado = valor);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: widget.aoTocar,
    onTapDown: (_) => _definir(true),
    onTapCancel: () => _definir(false),
    onTapUp: (_) => _definir(false),
    child: AnimatedScale(
      scale: _pressionado ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _pressionado ? 0.75 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    ),
  );
}
