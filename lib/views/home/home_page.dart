import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/views/catalogo/catalogo_page.dart';
import 'package:app_treino_academia/views/perfil/perfil_page.dart';
import 'package:app_treino_academia/views/treinos/treinos_page.dart';

/// VIEW: "casca" do app depois do login, com a barra de navegação
/// inferior (Treinos, Exercícios, Perfil). Sem ViewModel: só guarda
/// qual aba está aberta.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.usuario, required this.deps});

  final User usuario;
  final Dependencias deps;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        // IndexedStack mantém o estado de cada aba ao trocar.
        body: IndexedStack(
          index: _aba,
          children: [
            TreinosPage(repositorio: widget.deps.treinos),
            CatalogoPage(repositorio: widget.deps.exercicios),
            PerfilPage(usuario: widget.usuario, auth: widget.deps.auth),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _aba,
          onDestinationSelected: (i) => setState(() => _aba = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note),
                label: 'Treinos'),
            NavigationDestination(
                icon: Icon(Icons.fitness_center_outlined),
                selectedIcon: Icon(Icons.fitness_center),
                label: 'Exercícios'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil'),
          ],
        ),
      );
}
