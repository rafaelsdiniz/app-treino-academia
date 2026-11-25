import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/treino_filtro.dart';

/// VIEW: painel de filtros da lista de treinos (requisito 7).
/// Devolve o novo filtro, ou null se o usuário fechou sem aplicar.
///
/// TODO(João Vitor Araújo): montar o painel:
///   - TextField "Buscar pelo nome";
///   - ChoiceChips/Dropdown de GrupoMuscular.values (com opção "Todos");
///   - ChoiceChips/Dropdown de dia da semana (DiaSemana.nomes, com "Todos");
///   - botões "Limpar" (devolve const TreinoFiltro()) e "Aplicar"
///     (Navigator.pop(context, filtroMontado)).
///   Use isScrollControlled: true e padding do teclado
///   (MediaQuery.viewInsetsOf(context).bottom) para não dar overflow.
Future<TreinoFiltro?> mostrarFiltroTreinos(
  BuildContext context,
  TreinoFiltro atual,
) =>
    showModalBottomSheet<TreinoFiltro>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Filtros em construção (João Vitor).'),
        ),
      ),
    );
