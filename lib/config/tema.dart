import 'package:material_ui/material_ui.dart';

/// Tema do app (claro e escuro), com a mesma base do tutorial:
/// cor semente + campos de texto com borda.
class Tema {
  Tema._();

  static const corSemente = Color(0xFFE8590C); // laranja "academia"

  static ThemeData get claro => _criar(Brightness.light);
  static ThemeData get escuro => _criar(Brightness.dark);

  static ThemeData _criar(Brightness brilho) => ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: corSemente, brightness: brilho),
        inputDecorationTheme:
            const InputDecorationTheme(border: OutlineInputBorder()),
      );
}
