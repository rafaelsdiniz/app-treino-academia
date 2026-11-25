import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/exercicio.dart';

/// VIEW: detalhe de um exercício da wger.
///
/// TODO(Guilherme Valadares): completar a tela:
///   - imagem (exercicio.imagemUrl) com Image.network + errorBuilder;
///   - descrição (exercicio.descricao), músculos e equipamentos em Chips;
///   - aviso "Dados: wger.de (licença CC-BY-SA)" no rodapé;
///   - (opcional) botão "Adicionar a um treino" -> tabela exercicios_do_treino.
///   Critério de pronto: nenhuma faixa amarela de overflow em tela de celular.
class ExercicioDetalhePage extends StatelessWidget {
  const ExercicioDetalhePage({super.key, required this.exercicio});

  final Exercicio exercicio;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(exercicio.nome)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(exercicio.nome,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Categoria: ${exercicio.categoria.rotulo}'),
            if (exercicio.musculos.isNotEmpty)
              Text('Músculos: ${exercicio.musculos.join(', ')}'),
            const SizedBox(height: 16),
            const Text('Tela em construção (Guilherme).'),
          ],
        ),
      );
}
