import 'package:material_ui/material_ui.dart';

/// Animação de abertura do app: o símbolo da marca entra com um leve
/// "bounce" e desvanece, revelando a tela de verdade logo atrás ([child]),
/// que já carrega por baixo enquanto a animação toca.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();
  var _visivel = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) setState(() => _visivel = false);
    });
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      IgnorePointer(
        ignoring: !_visivel,
        child: AnimatedOpacity(
          opacity: _visivel ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: ScaleTransition(
                scale:
                    CurvedAnimation(parent: _entrada, curve: Curves.easeOutBack),
                child: FadeTransition(
                  opacity: CurvedAnimation(
                      parent: _entrada, curve: const Interval(0.3, 1)),
                  child: Image.asset('assets/marca/simbolo.png',
                      width: 96, semanticLabel: 'muque'),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
