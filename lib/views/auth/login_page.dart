import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/services/auth_service.dart';
import 'package:app_treino_academia/viewmodels/login_view_model.dart';

/// VIEW: apenas desenha a tela e repassa as ações ao ViewModel.
/// Código do tutorial da Aula 13 (login, cadastro, Google e
/// "Manter-me conectado"), com o visual do app de treino.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginViewModel _vm;
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  var _senhaVisivel = false;

  @override
  void initState() {
    super.initState();
    _vm = LoginViewModel(widget.auth)..addListener(_mostrarMensagem);
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_mostrarMensagem)
      ..dispose();
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _mostrarMensagem() {
    final texto = _vm.consumirMensagem();
    if (texto != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
    }
  }

  void _enviar() => _vm.enviar(
        nome: _nome.text,
        email: _email.text,
        senha: _senha.text,
      );


  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          // Brilho suave atrás da logo, no topo da tela.
          Positioned(
            top: -220,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 560,
                height: 560,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    cores.primaryContainer.withValues(alpha: 0.5),
                    cores.primaryContainer.withValues(alpha: 0),
                  ]),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AutofillGroup(
                    child: ListenableBuilder(
                      listenable: _vm,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _cabecalho(context),
                          const SizedBox(height: 28),
                          _alternarModo(context),
                          const SizedBox(height: 16),
                          _cartaoFormulario(context),
                          const SizedBox(height: 24),
                          _divisor(context),
                          const SizedBox(height: 24),
                          _botaoGoogle(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabecalho(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cores.primaryContainer,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: cores.primary.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset('assets/marca/simbolo.png', semanticLabel: 'muque'),
        ),
        const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _vm.modoCadastro ? 'Crie sua conta' : 'Entre no muque',
            key: ValueKey(_vm.modoCadastro),
            textAlign: TextAlign.center,
            style: tema.textTheme.displayMedium,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _vm.modoCadastro
              ? 'Cadastre seus treinos e acompanhe sua semana.'
              : 'Seus treinos da semana e o catálogo de\nexercícios num só lugar.',
          textAlign: TextAlign.center,
          style:
              tema.textTheme.bodyLarge?.copyWith(color: cores.onSurfaceVariant),
        ),
      ],
    );
  }

  /// Seletor em pílula "Entrar | Criar conta", no estilo do iOS.
  Widget _alternarModo(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    Widget rotulo(String texto, bool ativo) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            texto,
            style: tema.textTheme.labelLarge?.copyWith(
              color: ativo ? cores.onSurface : cores.onSurfaceVariant,
            ),
          ),
        );
    return CupertinoSlidingSegmentedControl<bool>(
      groupValue: _vm.modoCadastro,
      backgroundColor: cores.surfaceContainer,
      thumbColor: cores.surfaceContainerLowest,
      padding: const EdgeInsets.all(4),
      onValueChanged: (cadastro) {
        if (_vm.ocupado || cadastro == null) return;
        if (cadastro != _vm.modoCadastro) _vm.alternarModo();
      },
      children: {
        false: rotulo('Entrar', !_vm.modoCadastro),
        true: rotulo('Criar conta', _vm.modoCadastro),
      },
    );
  }

  Widget _cartaoFormulario(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: cores.surfaceContainerLowest,
        borderRadius: Tema.raioDestaque,
        // Branco sobre fundo branco: o contorno quente e a sombra larga e
        // fraca separam o cartão sem escurecer a tela.
        border: Border.all(color: cores.outlineVariant.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: cores.primary.withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._campos(context),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _vm.ocupado ? null : _enviar,
            child: _vm.ocupado
                ? const CupertinoActivityIndicator(color: Colors.white)
                : Text(_vm.modoCadastro ? 'Criar conta' : 'Entrar'),
          ),
        ],
      ),
    );
  }

  /// Campo com o rótulo acima, fundo preenchido e sem contorno; a borda
  /// colorida só aparece com o campo em foco.
  Widget _campo(
    BuildContext context, {
    required String rotulo,
    required TextEditingController controller,
    required String dica,
    required IconData icone,
    TextInputType? teclado,
    TextInputAction acao = TextInputAction.next,
    Iterable<String>? autofill,
    TextCapitalization capitalizacao = TextCapitalization.none,
    bool oculto = false,
    Widget? sufixo,
    ValueChanged<String>? aoEnviar,
  }) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    const raio = BorderRadius.all(Radius.circular(14));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            rotulo,
            style: tema.textTheme.labelLarge
                ?.copyWith(color: cores.onSurfaceVariant),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: teclado,
          textInputAction: acao,
          autofillHints: autofill,
          textCapitalization: capitalizacao,
          obscureText: oculto,
          onSubmitted: aoEnviar,
          style: tema.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: dica,
            hintStyle: tema.textTheme.bodyLarge?.copyWith(
              color: cores.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            filled: true,
            fillColor: cores.surfaceContainerLow,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: Icon(icone, size: 20, color: cores.onSurfaceVariant),
            suffixIcon: sufixo,
            border: const OutlineInputBorder(
                borderRadius: raio, borderSide: BorderSide.none),
            enabledBorder: const OutlineInputBorder(
                borderRadius: raio, borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: raio,
              borderSide: BorderSide(color: cores.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _campos(BuildContext context) => [
        if (_vm.modoCadastro) ...[
          _campo(
            context,
            rotulo: 'Nome',
            dica: 'Como quer ser chamado(a)',
            controller: _nome,
            icone: CupertinoIcons.person,
            capitalizacao: TextCapitalization.words,
            autofill: const [AutofillHints.name],
          ),
          const SizedBox(height: 16),
        ],
        _campo(
          context,
          rotulo: 'E-mail',
          dica: 'voce@email.com',
          controller: _email,
          icone: CupertinoIcons.mail,
          teclado: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
        ),
        const SizedBox(height: 16),
        _campo(
          context,
          rotulo: 'Senha',
          dica: 'Mínimo de 6 caracteres',
          controller: _senha,
          icone: CupertinoIcons.lock,
          oculto: !_senhaVisivel,
          acao: TextInputAction.done,
          autofill: const [AutofillHints.password],
          aoEnviar: (_) => _vm.ocupado ? null : _enviar(),
          sufixo: IconButton(
            tooltip: _senhaVisivel ? 'Esconder senha' : 'Mostrar senha',
            onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
            icon: Icon(
              _senhaVisivel ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text('Manter-me conectado',
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
              Transform.scale(
                scale: 0.85,
                child: CupertinoSwitch(
                  value: _vm.manterConectado,
                  activeTrackColor: Theme.of(context).colorScheme.primary,
                  onChanged: _vm.ocupado
                      ? null
                      : (v) => _vm.alterarManterConectado(v),
                ),
              ),
            ],
          ),
        ),
      ];

  Widget _divisor(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'ou',
            style: tema.textTheme.labelMedium
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _botaoGoogle(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: _vm.ocupado ? null : _vm.entrarComGoogle,
      style: OutlinedButton.styleFrom(
        backgroundColor: cores.surfaceContainerLowest,
        foregroundColor: cores.onSurface,
        side: BorderSide(color: cores.outlineVariant.withValues(alpha: 0.6)),
      ),
      icon: Image.asset('assets/icones/google.png',
          width: 20, height: 20, excludeFromSemantics: true),
      label: const Text('Continuar com Google'),
    );
  }
}
