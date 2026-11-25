import 'package:material_ui/material_ui.dart';

/// VIEW: informações do trabalho.
///
/// TODO(João Vitor Araújo): completar com a disciplina, a versão do app, o
///   link do repositório e o crédito da API (wger.de, licença CC-BY-SA).
class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  static const integrantes = [
    'Rafael Diniz',
    'Pedro Lucas',
    'Guilherme Valadares',
    'João Vitor Araújo',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sobre')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Treino Academia',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            const Text('Programação para Dispositivos Móveis I – Unitins 2026-2'),
            const SizedBox(height: 16),
            const Text('Integrantes',
                style: TextStyle(fontWeight: FontWeight.bold)),
            for (final nome in integrantes)
              ListTile(
                  dense: true,
                  leading: const Icon(Icons.person_outline),
                  title: Text(nome)),
            const SizedBox(height: 16),
            const Text('Exercícios: API pública wger (wger.de).'),
          ],
        ),
      );
}
