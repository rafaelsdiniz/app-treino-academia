import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTextThemeData, NoDefaultCupertinoThemeData;
import 'package:material_ui/material_ui.dart';

/// Identidade visual do muque: fundo creme quente, laranja-tijolo da marca,
/// cartões brancos com borda sutil e três fontes (títulos, texto e números).
class Tema {
  Tema._();

  static const corPrincipal = Color(0xFFA62901);

  static const fonteTitulo = 'WixMadeforDisplay';
  static const fonteTexto = 'InstrumentSans';

  /// Para números (datas, minutos, contadores): dígitos com largura fixa.
  static const fonteNumeros = 'RedHatMono';

  static const raioCartao = BorderRadius.all(Radius.circular(16));

  /// Fundo da barra de título fixa das telas: o pêssego de apoio da
  /// identidade (no escuro, um marrom quente bem fechado).
  static Color fundoTopo(ColorScheme cores) =>
      cores.brightness == Brightness.light
      ? const Color(0xFFF9E7DD)
      : const Color(0xFF2A1F1B);
  static const raioDestaque = BorderRadius.all(Radius.circular(24));

  /// Espaço no fim das listas para o conteúdo não ficar atrás da barra de
  /// navegação flutuante.
  static const espacoBarraInferior = 120.0;

  /// Números em Red Hat Mono (datas, minutos, séries, contadores).
  static TextStyle numeros(
    Color cor, {
    double tamanho = 13,
    FontWeight peso = FontWeight.w500,
  }) => TextStyle(
    fontFamily: fonteNumeros,
    fontSize: tamanho,
    fontWeight: peso,
    color: cor,
  );

  static const _claro = ColorScheme(
    brightness: Brightness.light,
    primary: corPrincipal,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDBD1),
    onPrimaryContainer: corPrincipal,
    secondary: Color(0xFF944934),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFD9D83),
    onSecondaryContainer: Color(0xFF773220),
    tertiary: Color(0xFF00599E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF0072C8),
    onTertiaryContainer: Color(0xFFF2F5FF),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1C1C19),
    onSurfaceVariant: Color(0xFF59413B),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F3EE),
    surfaceContainer: Color(0xFFF1EDE8),
    surfaceContainerHigh: Color(0xFFEBE8E3),
    surfaceContainerHighest: Color(0xFFE6E2DD),
    outline: Color(0xFF8D7069),
    outlineVariant: Color(0xFFE2BFB6),
    inverseSurface: Color(0xFF31302D),
    onInverseSurface: Color(0xFFF4F0EB),
    inversePrimary: Color(0xFFFFB5A1),
  );

  static const _escuro = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFB5A1),
    onPrimary: Color(0xFF601300),
    primaryContainer: Color(0xFF59413B),
    onPrimaryContainer: Color(0xFFFFB5A1),
    secondary: Color(0xFFFFB5A1),
    onSecondary: Color(0xFF591C0B),
    secondaryContainer: Color(0xFF793421),
    onSecondaryContainer: Color(0xFFFFA086),
    tertiary: Color(0xFFA2C9FF),
    onTertiary: Color(0xFF00315C),
    tertiaryContainer: Color(0xFF0072C8),
    onTertiaryContainer: Color(0xFFF2F5FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF141311),
    onSurface: Color(0xFFE6E2DD),
    onSurfaceVariant: Color(0xFFE2BFB6),
    surfaceContainerLowest: Color(0xFF0F0E0C),
    surfaceContainerLow: Color(0xFF1C1C19),
    surfaceContainer: Color(0xFF20201D),
    surfaceContainerHigh: Color(0xFF2B2A27),
    surfaceContainerHighest: Color(0xFF363531),
    outline: Color(0xFFA98A82),
    outlineVariant: Color(0xFF59413B),
    inverseSurface: Color(0xFFE6E2DD),
    onInverseSurface: Color(0xFF31302D),
    inversePrimary: Color(0xFFAF3008),
  );

  // Usa o builder que o próprio material_ui fornece para iOS.
  static final _transicoes = PageTransitionsTheme(
    builders: {
      for (final plataforma in TargetPlatform.values)
        plataforma: const PageTransitionsTheme().builders[TargetPlatform.iOS]!,
    },
  );

  static ThemeData get claro => _criar(_claro);
  static ThemeData get escuro => _criar(_escuro);

  /// Cartão branco com a borda sutil do mockup.
  static BoxDecoration cartao(ColorScheme cores) => BoxDecoration(
    color: cores.surfaceContainerLowest,
    borderRadius: raioCartao,
    border: Border.all(color: cores.outlineVariant.withValues(alpha: 0.4)),
  );

  static ThemeData _criar(ColorScheme cores) {
    final tipos = _criarTextTheme(cores.onSurface);
    final bordaCartao = BorderSide(
      color: cores.outlineVariant.withValues(alpha: 0.4),
    );
    const bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    const formaPilula = StadiumBorder();

    return ThemeData(
      colorScheme: cores,
      scaffoldBackgroundColor: cores.surface,
      fontFamily: fonteTexto,
      textTheme: tipos,
      splashFactory: NoSplash.splashFactory,
      pageTransitionsTheme: _transicoes,
      // Sem isso, os widgets Cupertino (título grande, botões de nav bar,
      // abas) caem na fonte padrão do sistema.
      cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
        primaryColor: cores.primary,
        barBackgroundColor: cores.surfaceContainerLowest.withValues(alpha: 0.9),
        textTheme: CupertinoTextThemeData(
          primaryColor: cores.primary,
          textStyle: TextStyle(fontFamily: fonteTexto, color: cores.onSurface),
          navTitleTextStyle: TextStyle(
            fontFamily: fonteTexto,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: cores.onSurface,
          ),
          navLargeTitleTextStyle: TextStyle(
            fontFamily: fonteTitulo,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: cores.onSurface,
          ),
          navActionTextStyle: TextStyle(
            fontFamily: fonteTexto,
            color: cores.primary,
          ),
          tabLabelTextStyle: const TextStyle(
            fontFamily: fonteTexto,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: cores.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: raioCartao,
          side: bordaCartao,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cores.surfaceContainerLowest,
        side: bordaCartao,
        shape: formaPilula,
        labelStyle: tipos.labelMedium,
      ),
      dividerTheme: DividerThemeData(color: cores.outlineVariant),
      // Títulos de topo centralizados e em caixa alta (ver BarraTopo).
      appBarTheme: AppBarTheme(
        backgroundColor: fundoTopo(cores),
        foregroundColor: cores.onSurface,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fonteTitulo,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.4,
          color: cores.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: cores.surfaceContainerLowest,
        border: bordaCampo,
        enabledBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: cores.outlineVariant),
        ),
        focusedBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: cores.primary, width: 1.5),
        ),
        labelStyle: tipos.bodyLarge?.copyWith(color: cores.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: formaPilula,
          textStyle: tipos.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: formaPilula,
          side: BorderSide(color: cores.outlineVariant),
          textStyle: tipos.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: tipos.labelLarge),
      ),
    );
  }

  /// Escala de texto do mockup: títulos em Wix Madefor Display, o resto em
  /// Instrument Sans.
  static TextTheme _criarTextTheme(Color texto) {
    TextStyle titulo(
      double tamanho,
      double altura,
      double espaco,
      FontWeight peso,
    ) => TextStyle(
      fontFamily: fonteTitulo,
      fontSize: tamanho,
      height: altura / tamanho,
      letterSpacing: espaco,
      fontWeight: peso,
      color: texto,
    );
    TextStyle corpo(
      double tamanho,
      double altura,
      double espaco,
      FontWeight peso,
    ) => TextStyle(
      fontFamily: fonteTexto,
      fontSize: tamanho,
      height: altura / tamanho,
      letterSpacing: espaco,
      fontWeight: peso,
      color: texto,
    );
    return TextTheme(
      displayLarge: titulo(36, 42, -0.75, FontWeight.w700),
      displayMedium: titulo(30, 36, -0.5, FontWeight.w700),
      headlineLarge: titulo(28, 34, -0.4, FontWeight.w700),
      headlineMedium: titulo(22, 28, -0.25, FontWeight.w600),
      headlineSmall: titulo(22, 28, -0.25, FontWeight.w600),
      titleLarge: titulo(18, 24, -0.1, FontWeight.w600),
      titleMedium: corpo(16, 22, 0, FontWeight.w600),
      titleSmall: corpo(14, 20, 0, FontWeight.w600),
      bodyLarge: corpo(15, 22, 0, FontWeight.w400),
      bodyMedium: corpo(14, 20, 0, FontWeight.w400),
      bodySmall: corpo(12, 16, 0.2, FontWeight.w400),
      labelLarge: corpo(14, 18, 0.1, FontWeight.w600),
      labelMedium: corpo(12, 16, 0.2, FontWeight.w500),
      labelSmall: corpo(11, 14, 0.3, FontWeight.w600),
    );
  }
}
