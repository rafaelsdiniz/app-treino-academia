import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

/// Widgets reutilizáveis para os estados carregando / vazio / erro.
/// Usados no catálogo (wger) e na lista de treinos (Supabase).

class EstadoCarregando extends StatelessWidget {
  const EstadoCarregando({super.key, this.mensagem = 'Carregando...'});

  final String mensagem;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(radius: 14),
            const SizedBox(height: 16),
            Text(mensagem),
          ],
        ),
      );
}

class EstadoMensagem extends StatelessWidget {
  const EstadoMensagem({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
    this.textoBotao,
    this.aoPressionar,
  });

  /// Estado "vazio": nada para mostrar.
  const EstadoMensagem.vazio({
    super.key,
    required this.titulo,
    this.detalhe,
    this.textoBotao,
    this.aoPressionar,
  }) : icone = Icons.inbox_outlined;

  /// Estado "erro": com botão de tentar novamente.
  const EstadoMensagem.erro({
    super.key,
    required this.detalhe,
    required this.aoPressionar,
    this.titulo = 'Algo deu errado',
    this.textoBotao = 'Tentar novamente',
  }) : icone = Icons.cloud_off_outlined;

  final IconData icone;
  final String titulo;
  final String? detalhe;
  final String? textoBotao;
  final VoidCallback? aoPressionar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // SingleChildScrollView evita overflow em telas pequenas/teclado aberto.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, valor, filho) => Opacity(
            opacity: valor,
            child: Transform.scale(scale: 0.9 + 0.1 * valor, child: filho),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: tema.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, size: 40, color: tema.colorScheme.primary),
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 12),
              Text(titulo,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleMedium),
              if (detalhe != null) ...[
                const SizedBox(height: 8),
                Text(
                  detalhe!,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (textoBotao != null && aoPressionar != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: aoPressionar, child: Text(textoBotao!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
