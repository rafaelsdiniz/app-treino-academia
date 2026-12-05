import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

/// VIEW mostrada quando o app foi iniciado sem as chaves do Supabase
/// (faltou --dart-define-from-file=env.json). Evita uma tela vermelha.
class ConfigAusentePage extends StatelessWidget {
  const ConfigAusentePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configuração ausente')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(CupertinoIcons.lock_slash_fill,
                  size: 56, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              const Text(
                'As chaves do Supabase não foram informadas.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text('1. Copie env.example.json para env.json.'),
              const Text('2. Preencha SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY.'),
              const Text('3. Rode o app assim:'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(
                    'flutter run -d chrome --web-port 3000 '
                    '--dart-define-from-file=env.json',
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
