import 'package:material_ui/material_ui.dart';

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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                // Redesenha a tela sempre que o ViewModel notificar.
                child: ListenableBuilder(
                  listenable: _vm,
                  builder: (context, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          Theme.of(context).brightness == Brightness.dark
                              ? 'assets/marca/logo-horizontal-negativo.png'
                              : 'assets/marca/logo-horizontal.png',
                          width: 160,
                          semanticLabel: 'muque',
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_vm.modoCadastro) ...[
                        Text(
                          'Crie sua conta',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _nome,
                          decoration: const InputDecoration(labelText: 'Nome'),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'E-mail'),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _senha,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Senha'),
                      ),
                      CheckboxListTile(
                        value: _vm.manterConectado,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Manter-me conectado'),
                        onChanged: _vm.ocupado
                            ? null
                            : (v) => _vm.alterarManterConectado(v ?? true),
                      ),
                      FilledButton(
                        onPressed: _vm.ocupado ? null : _enviar,
                        child: Text(_vm.modoCadastro ? 'Cadastrar' : 'Entrar'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _vm.ocupado ? null : _vm.entrarComGoogle,
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Continuar com Google'),
                      ),
                      TextButton(
                        onPressed: _vm.ocupado ? null : _vm.alternarModo,
                        child: Text(
                          _vm.modoCadastro
                              ? 'Já tenho conta: entrar'
                              : 'Não tenho conta: cadastrar',
                        ),
                      ),
                      if (_vm.ocupado) const LinearProgressIndicator(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
