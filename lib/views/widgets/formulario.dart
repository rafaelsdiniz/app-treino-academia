import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/tema.dart';

/// Peças dos formulários do app (treino, exercício e perfil), para todos
/// terem a mesma cara: rótulo em caixa alta em cima, campo branco com
/// cantos arredondados e o botão de salvar fixo no rodapé.

/// Rótulo de seção/campo em caixa alta ("NOME", "DIA DA SEMANA").
class RotuloCampo extends StatelessWidget {
  const RotuloCampo(this.texto, {super.key, this.detalhe});

  final String texto;

  /// Texto menor à direita, como "opcional".
  final String? detalhe;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto.toUpperCase(),
              style: tema.textTheme.labelMedium?.copyWith(
                color: cores.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
          ),
          if (detalhe != null)
            Text(
              detalhe!,
              style: tema.textTheme.labelMedium?.copyWith(
                color: cores.outline,
              ),
            ),
        ],
      ),
    );
  }
}

/// Campo de texto padrão. O visual (fundo branco, borda, foco laranja)
/// vem do inputDecorationTheme do Tema.
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.controller,
    required this.rotulo,
    this.dica,
    this.sufixo,
    this.validator,
    this.onChanged,
    this.habilitado = true,
    this.teclado,
    this.formatos,
    this.maxLength,
    this.maxLines = 1,
    this.capitalizacao = TextCapitalization.none,
    this.acaoTeclado,
    this.autofill,
    this.centralizado = false,
  });

  final TextEditingController controller;

  /// Lido pelo leitor de tela (o rótulo visível fica acima do campo).
  final String rotulo;
  final String? dica;
  final String? sufixo;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool habilitado;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formatos;
  final int? maxLength;
  final int maxLines;
  final TextCapitalization capitalizacao;
  final TextInputAction? acaoTeclado;
  final Iterable<String>? autofill;

  /// Para números curtos (séries, repetições, carga).
  final bool centralizado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Semantics(
      label: rotulo,
      child: TextFormField(
        controller: controller,
        enabled: habilitado,
        validator: validator,
        onChanged: onChanged,
        keyboardType: teclado,
        inputFormatters: formatos,
        maxLength: maxLength,
        maxLines: maxLines,
        minLines: 1,
        textCapitalization: capitalizacao,
        textInputAction: acaoTeclado,
        autofillHints: autofill,
        textAlign: centralizado ? TextAlign.center : TextAlign.start,
        style: centralizado
            ? Tema.numeros(
                tema.colorScheme.onSurface,
                tamanho: 18,
                peso: FontWeight.w600,
              )
            : tema.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: dica,
          suffixText: sufixo,
          // O limite continua valendo; só esconde o "0/80" embaixo.
          counterText: '',
          errorMaxLines: 2,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

/// Pílula selecionável (objetivo, duração rápida, nível).
class Pilula extends StatelessWidget {
  const Pilula({
    super.key,
    required this.rotulo,
    required this.selecionada,
    required this.aoTocar,
  });

  final String rotulo;
  final bool selecionada;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Semantics(
      button: true,
      selected: selecionada,
      child: GestureDetector(
        onTap: aoTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selecionada ? cores.primary : cores.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selecionada
                  ? cores.primary
                  : cores.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Text(
            rotulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.labelLarge?.copyWith(
              color: selecionada ? cores.onPrimary : cores.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Mensagem de erro de um campo que não é texto (grupo, dia).
class ErroCampo extends StatelessWidget {
  const ErroCampo(this.texto, {super.key});

  final String? texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (texto == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        texto!,
        style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.error),
      ),
    );
  }
}

/// Botão de salvar fixo no rodapé, acima do teclado. Mostra o indicador
/// de progresso enquanto salva.
class BarraSalvar extends StatelessWidget {
  const BarraSalvar({
    super.key,
    required this.texto,
    required this.salvando,
    required this.aoSalvar,
    this.erro,
  });

  final String texto;
  final bool salvando;
  final VoidCallback aoSalvar;

  /// Erro vindo do banco (ex.: sem internet), logo acima do botão.
  final String? erro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cores.surface,
        border: Border(
          top: BorderSide(color: cores.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  erro!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cores.error),
                ),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              onPressed: salvando ? null : aoSalvar,
              child: salvando
                  ? CupertinoActivityIndicator(color: cores.onPrimary)
                  : Text(texto),
            ),
          ],
        ),
      ),
    );
  }
}
