import 'package:material_ui/material_ui.dart';

/// VIEW mostrada quando o app foi iniciado sem as chaves do Supabase
/// (faltou --dart-define-from-file=env.json). Evita uma tela vermelha.
class ConfigAusentePage extends StatelessWidget {
  const ConfigAusentePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configuração ausente')),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.key_off_outlined, size: 56),
              SizedBox(height: 16),
              Text(
                'As chaves do Supabase não foram informadas.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('1. Copie env.example.json para env.json.'),
              Text('2. Preencha SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY.'),
              Text('3. Rode o app assim:'),
              SizedBox(height: 8),
              SelectableText(
                'flutter run -d chrome --web-port 3000 '
                '--dart-define-from-file=env.json',
                style: TextStyle(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      );
}
