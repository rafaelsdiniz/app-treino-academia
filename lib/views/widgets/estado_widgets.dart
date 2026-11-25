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
            const CircularProgressIndicator(),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 12),
            Text(titulo,
                textAlign: TextAlign.center, style: tema.textTheme.titleMedium),
            if (detalhe != null) ...[
              const SizedBox(height: 8),
              Text(detalhe!, textAlign: TextAlign.center),
            ],
            if (textoBotao != null && aoPressionar != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                  onPressed: aoPressionar, child: Text(textoBotao!)),
            ],
          ],
        ),
      ),
    );
  }
}
