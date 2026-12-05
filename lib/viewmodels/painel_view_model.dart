import 'package:flutter/foundation.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/repositories/preferencias_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/mensagens_erro.dart';

/// VIEWMODEL do painel inicial: o treino de hoje (com os exercícios), a
/// semana em números, os próximos treinos e os "Primeiros passos" de quem
/// acabou de chegar.
class PainelViewModel extends ChangeNotifier {
  PainelViewModel(
    this._treinos,
    this._exercicios, {
    DateTime Function()? agora,
    this._perfis,
    this._preferencias,
    this.usuarioId,
  }) : _agora = agora ?? DateTime.now;

  final TreinoRepository _treinos;
  final ExercicioDoTreinoRepository _exercicios;
  final DateTime Function() _agora;
  final PerfilRepository? _perfis;
  final PreferenciasRepository? _preferencias;
  final String? usuarioId;

  // ---------- Primeiros passos ----------

  /// Perfil com objetivo preenchido.
  bool perfilCompleto = false;

  /// Já abriu a aba Exercícios neste aparelho.
  bool catalogoExplorado = false;

  bool get semanaMontada => treinos.isNotEmpty;

  /// Passos feitos de 4 (criar a conta já conta como feito).
  int get passosFeitos =>
      1 +
      (semanaMontada ? 1 : 0) +
      (perfilCompleto ? 1 : 0) +
      (catalogoExplorado ? 1 : 0);

  static const totalPassos = 4;

  bool get primeirosPassosConcluidos => passosFeitos == totalPassos;

  EstadoTela estado = EstadoTela.carregando;
  String? mensagemErro;
  List<Treino> treinos = const [];

  /// Exercícios do [treinoDeHoje] (vazio se não houver treino hoje).
  List<ExercicioDoTreino> exerciciosDeHoje = const [];

  /// true enquanto o banco monta o plano sugerido.
  bool montandoPlano = false;

  bool _descartado = false;

  int get hoje => _agora().weekday;

  /// O primeiro treino do dia de hoje (null = dia de descanso).
  Treino? get treinoDeHoje =>
      treinos.where((t) => t.diaSemana == hoje).firstOrNull;

  /// Até 5 treinos dos próximos dias, na ordem da semana a partir de amanhã.
  List<Treino> get proximos {
    int distancia(Treino t) => (t.diaSemana - hoje + 7) % 7;
    final futuros = treinos.where((t) => t.diaSemana != hoje).toList()
      ..sort((a, b) => distancia(a).compareTo(distancia(b)));
    return futuros.take(5).toList();
  }

  /// Minutos de treino de cada dia: índice 0 = segunda ... 6 = domingo.
  List<int> get minutosPorDia {
    final minutos = List.filled(7, 0);
    for (final t in treinos) {
      minutos[t.diaSemana - 1] += t.duracaoMinutos;
    }
    return minutos;
  }

  int get diasDeTreino => minutosPorDia.where((m) => m > 0).length;

  int get totalExercicios =>
      treinos.fold(0, (soma, t) => soma + t.quantidadeExercicios);

  int get minutosNaSemana => minutosPorDia.fold(0, (soma, m) => soma + m);

  Future<void> carregar() async {
    estado = EstadoTela.carregando;
    mensagemErro = null;
    _notificar();
    try {
      treinos = await _treinos.listar();
      final deHoje = treinoDeHoje;
      exerciciosDeHoje =
          deHoje == null ? const [] : await _exercicios.listar(deHoje.id!);
      await _carregarPassos();
      estado = treinos.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (e) {
      mensagemErro = mensagemAmigavel(e, acao: 'carregar o painel');
      estado = EstadoTela.erro;
    }
    _notificar();
  }

  /// Os passos são um extra: se falharem, o painel abre do mesmo jeito.
  Future<void> _carregarPassos() async {
    final id = usuarioId;
    if (id == null) return;
    try {
      final perfil = await _perfis?.buscar(id);
      perfilCompleto = perfil?.objetivo != null;
    } catch (_) {}
    try {
      catalogoExplorado =
          await _preferencias?.catalogoExplorado(id) ?? catalogoExplorado;
    } catch (_) {}
  }

  /// Cria os 5 treinos do plano sugerido e recarrega o painel.
  Future<void> usarPlanoSugerido() async {
    montandoPlano = true;
    _notificar();
    try {
      await _treinos.usarPlanoSugerido();
      montandoPlano = false;
      await carregar();
    } catch (e) {
      montandoPlano = false;
      mensagemErro = mensagemAmigavel(e, acao: 'montar o plano sugerido');
      estado = EstadoTela.erro;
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
