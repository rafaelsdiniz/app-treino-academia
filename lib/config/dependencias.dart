import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/services/wger_service.dart';

/// Cria UMA vez os services e repositories e entrega para as telas
/// pelo construtor (injeção de dependência simples, sem pacote extra).
/// As Views recebem repositories e criam seus próprios ViewModels.
///
/// TODO(Rafael Diniz): (opcional, até 04/12) registrar aqui o
///   ExercicioDoTreinoRepository da tabela exercicios_do_treino.
class Dependencias {
  Dependencias({
    required this.auth,
    required this.treinos,
    required this.exercicios,
  });

  /// Versão usada pelo app de verdade (Supabase já inicializado no main).
  factory Dependencias.padrao() {
    final supabase = Supabase.instance.client;
    return Dependencias(
      auth: AuthService(auth: supabase.auth),
      treinos: TreinoRepository(supabase),
      exercicios: ExercicioRepository(WgerService()),
    );
  }

  final AuthService auth;
  final TreinoRepository treinos;
  final ExercicioRepository exercicios;
}
