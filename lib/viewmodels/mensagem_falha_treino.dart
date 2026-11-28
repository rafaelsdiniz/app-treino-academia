import 'package:supabase_flutter/supabase_flutter.dart';

String mensagemFalhaTreino(Object erro, String acao) {
  if (erro is PostgrestException) {
    switch (erro.code) {
      case '23514':
        return 'Confira os valores do treino e tente novamente.';
      case '42501':
      case 'PGRST301':
        return 'Confira se sua conta continua conectada.';
      case 'PGRST116':
        return 'O treino não está mais disponível. Atualize a lista.';
    }
  }
  return 'Não foi possível $acao. Confira sua conexão e tente novamente.';
}
