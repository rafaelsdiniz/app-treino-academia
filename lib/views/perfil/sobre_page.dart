import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';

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
    return Scaffold(
      appBar: const BarraTopo(titulo: 'Sobre'),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 8),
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
                Text(
                  'Versão $versao',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Monte seus treinos da semana, com os exercícios de '
                    'cada um, e consulte o catálogo da wger.',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                CupertinoListSection.insetGrouped(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  decoration: Tema.cartao(Theme.of(context).colorScheme),
                  header: const Text('TRABALHO'),
                  children: const [
                    CupertinoListTile(
                      leading: Icon(CupertinoIcons.book_fill),
                      title: Text('Programação para Dispositivos Móveis I'),
                      subtitle: Text('Unitins – 2026/2'),
                    ),
                    CupertinoListTile(
                      leading: Icon(
                        CupertinoIcons.chevron_left_slash_chevron_right,
                      ),
                      title: Text('Repositório'),
                      subtitle: SelectableText(repositorio),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  decoration: Tema.cartao(Theme.of(context).colorScheme),
                  header: const Text('INTEGRANTES'),
                  children: [
                    for (final nome in integrantes)
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.person_fill),
                        title: Text(nome),
                      ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  decoration: Tema.cartao(Theme.of(context).colorScheme),
                  header: const Text('CRÉDITOS'),
                  children: const [
                    CupertinoListTile(
                      leading: Icon(CupertinoIcons.globe),
                      title: Text('Exercícios: API pública wger'),
                      subtitle: Text('wger.de – dados sob licença CC-BY-SA'),
                    ),
                    CupertinoListTile(
                      leading: Icon(CupertinoIcons.photo_fill),
                      title: Text('Fotos de capa: Wikimedia Commons'),
                      subtitle: Text('CC BY, CC BY-SA e domínio público'),
                    ),
                    CupertinoListTile(
                      leading: Icon(CupertinoIcons.cloud_fill),
                      title: Text('Login e banco: Supabase'),
                      subtitle: Text('Login com Google e PostgreSQL com RLS'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
