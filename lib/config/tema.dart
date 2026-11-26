import 'package:material_ui/material_ui.dart';

/// Cores da marca e componentes compartilhados do muque.
class Tema {
  Tema._();

  static const corPrincipal = Color(0xFFA5411B);
  static const corDestaque = Color(0xFFF9E7DD);
  static const corSemente = corPrincipal;

  static const _fundoClaro = Color(0xFFF4F4F6);
  static const _fundoEscuro = Color(0xFF1C1C1F);

  // Usa o builder que o próprio material_ui fornece para iOS.
  static final _transicoes = PageTransitionsTheme(
    builders: {
      for (final plataforma in TargetPlatform.values)
        plataforma: const PageTransitionsTheme().builders[TargetPlatform.iOS]!,
    },
  );

  static ThemeData get claro => _criar(Brightness.light);
  static ThemeData get escuro => _criar(Brightness.dark);

  static ThemeData _criar(Brightness brilho) {
    final escuro = brilho == Brightness.dark;
    final fundo = escuro ? _fundoEscuro : _fundoClaro;
    final superficie = escuro ? const Color(0xFF262629) : Colors.white;
    final texto = escuro ? const Color(0xFFF7F7F8) : const Color(0xFF202124);
    final textoSecundario = escuro
        ? const Color(0xFFC7C8CF)
        : const Color(0xFF585B63);
    final principal = escuro ? const Color(0xFFFFAE87) : corPrincipal;
    final sobrePrincipal = escuro ? const Color(0xFF202124) : Colors.white;
    final destaque = escuro ? const Color(0xFF4C3025) : corDestaque;
    final cores = ColorScheme.fromSeed(
      seedColor: corSemente,
      brightness: brilho,
      primary: principal,
      onPrimary: sobrePrincipal,
      primaryContainer: destaque,
      onPrimaryContainer: principal,
      secondary: principal,
      onSecondary: sobrePrincipal,
      secondaryContainer: destaque,
      onSecondaryContainer: principal,
      tertiary: principal,
      onTertiary: sobrePrincipal,
      tertiaryContainer: destaque,
      onTertiaryContainer: principal,
      surface: superficie,
      onSurface: texto,
      onSurfaceVariant: textoSecundario,
      surfaceContainerLowest: superficie,
      surfaceContainerLow: fundo,
      surfaceContainer: superficie,
      surfaceContainerHigh: escuro
          ? const Color(0xFF303034)
          : const Color(0xFFEDEDF0),
      surfaceContainerHighest: escuro
          ? const Color(0xFF3B3B40)
          : const Color(0xFFE4E4E8),
      outline: escuro ? const Color(0xFF8A8D96) : const Color(0xFF858891),
      outlineVariant: escuro
          ? const Color(0xFF45454B)
          : const Color(0xFFDFE0E5),
      error: escuro ? const Color(0xFFFFB3B7) : const Color(0xFFA52932),
      onError: escuro ? const Color(0xFF202124) : Colors.white,
    );

    const raioCard = BorderRadius.all(Radius.circular(16));
    const bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    final botao = FilledButton.styleFrom(
      minimumSize: const Size(0, 48),
      visualDensity: VisualDensity.standard,
      shape: const RoundedRectangleBorder(borderRadius: raioCard),
    );

    return ThemeData(
      colorScheme: cores,
      scaffoldBackgroundColor: fundo,
      pageTransitionsTheme: _transicoes,
      cardTheme: CardThemeData(
        color: superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: raioCard),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fundo,
        foregroundColor: texto,
        centerTitle: false,
        titleSpacing: 16,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: texto,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: superficie,
        surfaceTintColor: Colors.transparent,
        height: 64,
        elevation: 0,
        indicatorColor: destaque,
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? principal
                : textoSecundario,
            size: 24,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: bordaCampo,
        enabledBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: cores.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: botao),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          visualDensity: VisualDensity.standard,
          shape: const RoundedRectangleBorder(borderRadius: raioCard),
        ),
      ),
    );
  }
}
