import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduz os erros do Supabase em frases que o usuário entende.
/// Fica nos ViewModels: a View só mostra o texto pronto.
String mensagemAmigavel(Object erro, {required String acao}) {
  if (erro is PostgrestException) {
    switch (erro.code) {
      case '23514': // violação de CHECK (ex.: nome curto, duração fora da faixa)
        return 'Não foi possível $acao: algum campo está fora do permitido.';
      case '42501': // RLS / permissão negada
        return 'Não foi possível $acao: sua sessão expirou. Entre de novo.';
      case 'PGRST116': // update/select.single() sem linha: alguém excluiu antes
        return 'Não foi possível $acao: o treino não existe mais.';
    }
    return 'Não foi possível $acao: ${erro.message}';
  }
  if (erro is AuthException) {
    return 'Não foi possível $acao: sua sessão expirou. Entre de novo.';
  }
  return 'Não foi possível $acao. Confira sua internet e tente novamente.';
}
