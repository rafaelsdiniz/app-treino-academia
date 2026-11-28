import 'package:material_ui/material_ui.dart';

/// VIEW: informações do trabalho (disciplina, integrantes, créditos).
class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  static const versao = '1.0.0';
  static const repositorio = 'github.com/rafaelsdiniz/app-treino-academia';

  static const integrantes = [
    'Rafael Diniz',
    'Pedro Lucas',
    'Guilherme Valadares',
    'João Vitor Araújo',
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Image.asset(
                tema.brightness == Brightness.dark
                    ? 'assets/marca/logo-horizontal-negativo.png'
                    : 'assets/marca/logo-horizontal.png',
                width: 160,
                semanticLabel: 'muque',
              ),
            ),
            const SizedBox(height: 8),
            Text('Versão $versao',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: cores.onSurfaceVariant)),
            const SizedBox(height: 8),
            const Text(
              'Organize os treinos da semana e consulte exercícios.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _titulo(context, 'Trabalho'),
            const Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.school_outlined),
                    title: Text('Programação para Dispositivos Móveis I'),
                    subtitle: Text('Unitins – 2026/2'),
                  ),
                  Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.code_rounded),
                    title: Text('Repositório'),
                    subtitle: SelectableText(repositorio),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _titulo(context, 'Integrantes'),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < integrantes.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: Text(integrantes[i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _titulo(context, 'Créditos'),
            const Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.public_rounded),
                    title: Text('Exercícios: API pública wger'),
                    subtitle: Text('wger.de – dados sob licença CC-BY-SA'),
                  ),
                  Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.storage_rounded),
                    title: Text('Login e banco: Supabase'),
                    subtitle: Text('Login com Google e PostgreSQL com RLS'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titulo(BuildContext context, String texto) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Text(
          texto.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.8,
              ),
        ),
      );
}
