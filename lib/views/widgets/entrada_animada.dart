import 'package:material_ui/material_ui.dart';

/// Anima a entrada de um item de lista: sobe e desvanece ao aparecer,
/// com um atraso maior para os itens mais abaixo (efeito cascata).
class EntradaAnimada extends StatelessWidget {
  const EntradaAnimada({super.key, required this.indice, required this.child});

  final int indice;
  final Widget child;

  static const _atrasoPorItem = Duration(milliseconds: 40);
  static const _duracaoBase = Duration(milliseconds: 260);
  static const _maxItensComAtraso = 10;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration:
        _duracaoBase +
        _atrasoPorItem * indice.clamp(0, _maxItensComAtraso),
    curve: Curves.easeOutCubic,
    builder: (context, valor, filho) => Opacity(
      opacity: valor,
      child: Transform.translate(
        offset: Offset(0, (1 - valor) * 16),
        child: filho,
      ),
    ),
    child: child,
  );
}
