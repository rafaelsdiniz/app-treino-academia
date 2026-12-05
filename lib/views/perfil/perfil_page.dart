import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/repositories/perfil_repository.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/perfil_view_model.dart';
import 'package:app_treino_academia/views/widgets/confirmacao.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: perfil do usuário logado (dados básicos e medidas), edição do
/// perfil e logout (requisito 4).
class PerfilPage extends StatefulWidget {
  const PerfilPage({
    super.key,
    required this.usuarioId,
    required this.email,
    required this.nomePadrao,
    required this.fotoUrl,
    required this.repositorio,
    required this.auth,
  });

  final String usuarioId;
  final String email;

  /// Nome do login (Google ou cadastro), usado enquanto não há perfil.
  final String nomePadrao;

  /// Foto da conta Google (null no cadastro por e-mail).
  final String? fotoUrl;
  final PerfilRepository repositorio;
  final AuthService auth;

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  late final PerfilViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = PerfilViewModel(widget.repositorio, widget.auth,
        usuarioId: widget.usuarioId, nomePadrao: widget.nomePadrao)
      ..carregar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  // ---------- Navegação (fica na View) ----------

  Future<void> _editar() async {
    final salvou = await Navigator.pushNamed(context, Rotas.perfilForm,
        arguments: _vm.perfil);
    if (salvou == true) await _vm.carregar();
  }

  Future<void> _sair() async {
    final confirmou = await confirmar(
      context,
      titulo: 'Sair da conta?',
      mensagem: 'Você vai precisar entrar de novo para ver seus treinos.',
      acao: 'Sair',
    );
    if (confirmou) await _vm.sair();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('PERFIL')),
        body: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => RefreshIndicator(
            onRefresh: _vm.carregar,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                  20, 8, 20, Tema.espacoBarraInferior),
              children: switch (_vm.estado) {
                EstadoTela.carregando => const [
                    Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: EstadoCarregando(),
                    ),
                  ],
                EstadoTela.erro => [
                    EstadoMensagem.erro(
                      detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
                      aoPressionar: _vm.carregar,
                    ),
                    const SizedBox(height: 16),
                    _linha(
                      icone: CupertinoIcons.square_arrow_right,
                      titulo: 'Sair da conta',
                      destrutiva: true,
                      aoTocar: _sair,
                    ),
                  ],
                EstadoTela.vazio || EstadoTela.sucesso => _conteudo(),
              },
            ),
          ),
        ),
      );

  List<Widget> _conteudo() {
    final perfil = _vm.perfil;
    return [
      _identidade(perfil),
      const SizedBox(height: 16),
      _medidas(perfil),
      const SizedBox(height: 24),
      _linha(
        icone: CupertinoIcons.person_crop_circle,
        titulo: 'Editar perfil',
        aoTocar: _editar,
      ),
      const SizedBox(height: 12),
      _linha(
        icone: CupertinoIcons.sparkles,
        titulo: 'Ver a introdução de novo',
        aoTocar: () => Navigator.pushNamed(context, Rotas.introducao),
      ),
      const SizedBox(height: 12),
      _linha(
        icone: CupertinoIcons.info_circle,
        titulo: 'Sobre o app',
        aoTocar: () => Navigator.pushNamed(context, Rotas.sobre),
      ),
      const SizedBox(height: 12),
      _linha(
        icone: CupertinoIcons.square_arrow_right,
        titulo: 'Sair da conta',
        destrutiva: true,
        aoTocar: _sair,
      ),
    ];
  }

  Widget _identidade(Perfil perfil) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final etiquetas = [
      if (perfil.objetivo != null) perfil.objetivo!.rotulo,
      if (perfil.nivel != null) perfil.nivel!.rotulo,
    ];
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: Tema.cartao(cores).copyWith(borderRadius: Tema.raioDestaque),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: cores.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: CircleAvatar(
              radius: 47,
              backgroundColor: cores.primaryContainer,
              foregroundColor: cores.primary,
              foregroundImage: widget.fotoUrl == null
                  ? null
                  : NetworkImage(widget.fotoUrl!),
              child: Text(
                perfil.nome.trim().isEmpty
                    ? '?'
                    : perfil.nome.trim()[0].toUpperCase(),
                style: tema.textTheme.displayMedium
                    ?.copyWith(color: cores.primary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(perfil.nome,
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(widget.email,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium
                  ?.copyWith(color: cores.onSurfaceVariant)),
          const SizedBox(height: 12),
          if (etiquetas.isEmpty)
            TextButton(
              onPressed: _editar,
              child: const Text('Conte seu objetivo e nível'),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final etiqueta in etiquetas)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: cores.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(etiqueta,
                        style: tema.textTheme.labelMedium
                            ?.copyWith(color: cores.primary)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// Peso, altura, idade e IMC ("—" no que ainda não foi preenchido).
  Widget _medidas(Perfil perfil) {
    final peso = perfil.pesoKg;
    final imc = perfil.imc;
    final idade = perfil.idadeEm(DateTime.now());
    String decimal(double valor) =>
        valor.toStringAsFixed(1).replaceAll('.', ',');
    return Row(
      children: [
        Expanded(
            child: _medida(peso == null ? '—' : decimal(peso), 'kg', 'Peso')),
        const SizedBox(width: 8),
        Expanded(
            child: _medida(
                perfil.alturaCm?.toString() ?? '—', 'cm', 'Altura')),
        const SizedBox(width: 8),
        Expanded(child: _medida(idade?.toString() ?? '—', 'anos', 'Idade')),
        const SizedBox(width: 8),
        Expanded(child: _medida(imc == null ? '—' : decimal(imc), '', 'IMC')),
      ],
    );
  }

  Widget _medida(String valor, String unidade, String rotulo) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Semantics(
      label: '$rotulo: $valor $unidade',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: Tema.cartao(cores),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  text: valor,
                  style: Tema.numeros(cores.onSurface,
                      tamanho: 18, peso: FontWeight.w600),
                  children: [
                    if (unidade.isNotEmpty && valor != '—')
                      TextSpan(
                        text: ' $unidade',
                        style: Tema.numeros(cores.onSurfaceVariant,
                            tamanho: 11),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(rotulo,
                style: tema.textTheme.labelMedium
                    ?.copyWith(color: cores.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  /// Linha de ação em cartão próprio; a destrutiva (sair) fica em vermelho.
  Widget _linha({
    required IconData icone,
    required String titulo,
    required VoidCallback aoTocar,
    bool destrutiva = false,
  }) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Semantics(
      button: true,
      child: ToqueEscala(
        aoTocar: aoTocar,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: Tema.cartao(cores),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: destrutiva
                      ? cores.errorContainer
                      : cores.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icone,
                    size: 20,
                    color:
                        destrutiva ? cores.onErrorContainer : cores.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(titulo,
                    style: tema.textTheme.titleMedium?.copyWith(
                        color: destrutiva ? cores.error : cores.onSurface)),
              ),
              if (!destrutiva)
                Icon(CupertinoIcons.chevron_right,
                    size: 18, color: cores.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
