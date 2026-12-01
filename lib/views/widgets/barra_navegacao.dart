import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/icones.dart';

import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// Um item da [BarraNavegacao]: ícone (Hugeicons) + rótulo.
class ItemNavegacao {
  const ItemNavegacao({required this.icone, required this.rotulo});

  final IconeMuque icone;
  final String rotulo;
}

/// Barra de abas flutuante: cantos arredondados, desfoque do conteúdo que
/// passa por trás e uma pílula destacando a aba atual.
class BarraNavegacao extends StatelessWidget {
  const BarraNavegacao({
    super.key,
    required this.itens,
    required this.indiceAtual,
    required this.aoSelecionar,
  });

  final List<ItemNavegacao> itens;
  final int indiceAtual;
  final ValueChanged<int> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    const raio = BorderRadius.all(Radius.circular(28));
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: raio,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: raio,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: cores.surfaceContainerLowest.withValues(alpha: 0.88),
                borderRadius: raio,
                border: Border.all(
                    color: cores.outlineVariant.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < itens.length; i++)
                    Expanded(child: _item(context, i)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int indice) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final item = itens[indice];
    final ativo = indice == indiceAtual;
    final cor = ativo ? cores.primary : cores.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: ativo,
      label: item.rotulo,
      excludeSemantics: true,
      child: ToqueEscala(
        aoTocar: () => aoSelecionar(indice),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: ativo ? 52 : 32,
              height: 30,
              decoration: BoxDecoration(
                color: ativo ? cores.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: IconeDesenhado(item.icone, tamanho: 22, cor: cor, forte: ativo),
            ),
            const SizedBox(height: 3),
            Text(
              item.rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.labelSmall?.copyWith(
                color: cor,
                fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
