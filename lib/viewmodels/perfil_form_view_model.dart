import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL do formulário "Editar perfil". As faixas aceitas seguem os
/// CHECKs de public.perfis no supabase/schema.sql.
class PerfilFormViewModel extends ChangeNotifier {
  PerfilFormViewModel(this._repositorio);

  final PerfilRepository _repositorio;

  bool salvando = false;
  String? mensagemErro;
  bool _descartado = false;

  static const pesoMinimo = 20;
  static const pesoMaximo = 400;
  static const alturaMinima = 100;
  static const alturaMaxima = 250;

  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.runes.length < 2) return 'Informe seu nome (pelo menos 2 letras).';
    if (nome.runes.length > 80) return 'O nome pode ter no máximo 80 caracteres.';
    return null;
  }

  /// Opcional; aceita vírgula ou ponto (ex.: 72,5).
  String? validarPeso(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return null;
    final peso = lerDecimal(texto);
    if (peso == null || peso < pesoMinimo || peso > pesoMaximo) {
      return 'Peso entre $pesoMinimo e $pesoMaximo kg.';
    }
    return null;
  }

  /// Opcional, em centímetros (ex.: 175).
  String? validarAltura(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return null;
    final altura = int.tryParse(texto);
    if (altura == null || altura < alturaMinima || altura > alturaMaxima) {
      return 'Altura entre $alturaMinima e $alturaMaxima cm.';
    }
    return null;
  }

  static double? lerDecimal(String texto) =>
      double.tryParse(texto.trim().replaceAll(',', '.'));

  /// Grava no Supabase. Retorna true se deu certo.
  Future<bool> salvar(Perfil perfil) async {
    if (salvando) return false; // duplo toque
    salvando = true;
    mensagemErro = null;
    _notificar();
    try {
      await _repositorio.salvar(perfil);
      return true;
    } catch (e) {
      mensagemErro = mensagemAmigavel(e, acao: 'salvar o perfil');
      return false;
    } finally {
      salvando = false;
      _notificar();
    }
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
