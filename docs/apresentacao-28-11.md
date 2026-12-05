# Roteiro da apresentação – 28/11 (Parte 2: requisitos 4, 5 e 6)

Tempo estimado: 10 a 12 minutos. Um computador só, com o app já aberto e logado
**antes** de começar (o login do Google às vezes demora).

## Antes de começar (30 min antes)

- [ ] `git switch main && git pull` (ou `develop`, se a `main` ainda não tiver o merge).
- [ ] `flutter pub get` e `flutter test` (58 testes passando).
- [ ] `env.json` na raiz do projeto (pedir ao Rafael em mensagem privada).
- [ ] Rodar: `flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json`.
- [ ] Abas abertas no navegador: o app, o painel do Supabase (Authentication > Users,
      Table Editor > `treinos`, Authentication > Policies) e um terminal para o `curl`.
- [ ] Conferir que a conta da demonstração tem treinos. Se alguém apagou tudo, tocar em "Usar plano sugerido" no Painel.
- [ ] DevTools do Chrome em modo celular (360x640) para mostrar que não há overflow.
- [ ] **Nunca** mostrar o `env.json` nem a chave na tela. No `curl`, já deixar a chave numa variável.

## Ordem da demonstração

### 1. Abertura e telas (João Vitor, ~1 min) – requisito 1
- Apresentar o **muque**: organizar os treinos da semana e consultar exercícios.
- Mostrar a barra inferior (Treinos, Exercícios, Perfil) e a tela Sobre (Perfil > Sobre o app).
- Arquitetura MVVM: pastas `models`, `services`, `repositories`, `viewmodels` e `views`.

### 2. Login com Google (Rafael, ~2 min) – requisito 4
- Fazer **Sair da conta** na aba Perfil: o `AuthGate` volta para o login sozinho.
- Tentar abrir o app sem login: só aparece a tela de login.
- Entrar com Google. Mostrar o usuário em **Authentication > Users** no Supabase.
- Explicar "Manter-me conectado" (SharedPreferences) e o F5 no navegador.
- Arquivos: `services/auth_service.dart`, `views/auth/auth_gate.dart`, `views/auth/login_page.dart`.

### 3. CRUD de treinos (Pedro, ~4 min) – requisito 5
1. **Listar**: a aba Treinos mostra os cards (dia, grupo muscular, duração), vindos do Supabase.
2. **Validação**: tocar em "Novo treino" e em **Salvar** com tudo vazio: aparecem as
   mensagens embaixo de cada campo. Testar nome com 1 letra e duração "3".
3. **Criar**: preencher (ex.: "Treino Apresentação", Peito, Sexta-feira, 45 min) e salvar.
   O SnackBar confirma e o treino aparece na lista. Atualizar o **Table Editor**: está lá,
   com o `criado_por_email` preenchido pelo banco.
4. **Detalhe**: tocar no card: grupo, dia, duração, observações, quem cadastrou e quando.
5. **Editar**: no detalhe, "Editar treino", mudar a duração e salvar: a lista recarrega.
6. **Excluir**: menu ⋮ do card > Excluir > confirmar no "Excluir treino?". Some da lista e do Table Editor.
7. **Dados compartilhados**: (se houver uma segunda conta) o treino criado por uma aparece para a outra.
- Arquivos: `repositories/treino_repository.dart` (`listar`, `criar`, `atualizar`, `excluir`),
  `viewmodels/treino_form_view_model.dart` (validações), `views/treinos/*`.

### 3b. Bônus: filtros na consulta (João Vitor, ~1 min) – requisito 7 (adiantado de 05/12)
- Ícone de filtro > escolher "Peito" > Aplicar: só treinos de peito, e o ícone mostra o número 1.
- Digitar "treino" na busca: a consulta sai 400 ms depois da última tecla.
- **DevTools > Network**, filtrar por `treinos`: a URL tem `grupo_muscular=eq.peito` e `nome=ilike.%25treino%25`
  (quem filtra é o Supabase, não a lista no Dart). Guardar esse print.
- Escolher um dia sem treino: estado vazio com o botão "Limpar filtros".
- Arquivo: `TreinoRepository.aplicarFiltros`.

### 4. Segurança (Rafael, ~2 min) – requisito 6
- No Supabase, **Authentication > Policies**: RLS ligado em `treinos`, 4 políticas só para `authenticated`.
- No terminal, sem login (só com a publishable key):
  ```bash
  curl "$SUPABASE_URL/rest/v1/treinos" -H "apikey: $SUPABASE_PUBLISHABLE_KEY"
  ```
  Resultado esperado: `permission denied for table treinos` (HTTP 401).
- Chaves fora do repositório: `lib/config/env.dart` + `--dart-define-from-file`, `env.json` no
  `.gitignore`, `env.example.json` só com exemplo.

### 5. Ajustes da parte 1 e API (Guilherme, ~2 min) – requisito 3
- Aba Exercícios: chips de categoria, busca "supino", busca "xyz" (estado **vazio**),
  "Carregar mais", detalhe com imagem, músculos em português e crédito da wger.
- Estado de **erro**: desligar o Wi-Fi e trocar de categoria, depois "Tentar novamente".
- Caminho de uma requisição: `WgerService` → `ExercicioRepository` → `CatalogoViewModel` → `CatalogoPage`.

## Perguntas prováveis (todos devem saber responder)

| Pergunta | Resposta curta |
|---|---|
| Por que a View não chama o Supabase? | MVVM: a View só desenha e navega. A consulta fica no Repository e a regra no ViewModel. Assim dá para testar o ViewModel com um repositório falso (`test/fakes.dart`). |
| Onde está a validação? | `TreinoFormViewModel.validarNome/validarDuracao/validarObservacoes`, ligadas ao `validator` dos `TextFormField`. Os mesmos limites estão nos `CHECK` do `schema.sql`. |
| E se alguém pular a validação do app? | O banco recusa pelo `CHECK` (erro 23514) e o app mostra "algum campo está fora do permitido". |
| Como a lista atualiza depois de salvar? | O formulário faz `Navigator.pop(context, true)` e a lista chama `carregar()` quando recebe `true`. |
| Como funciona o "Tem certeza?" ao excluir? | `AlertDialog` na View (`confirmarExclusaoTreino`); só se o usuário confirmar a View chama `_vm.excluir`. |
| Por que todos veem os mesmos treinos? | O repository não filtra por usuário e as políticas usam `using (true)` para `authenticated`. |
| O que impede um usuário sem login? | RLS + políticas só para `authenticated` + `revoke` do papel `anon`. O `curl` mostra isso. |
| Publishable key x secret key? | A publishable vai no app e só tem o que o RLS deixa. A secret ignora o RLS e nunca sai do servidor. |
| O filtro é feito no app ou no banco? | No banco: `aplicarFiltros` acrescenta `ilike`/`eq` na consulta, e a URL `/rest/v1/treinos?...` mostra isso. O teste `test/repositories/treino_repository_test.dart` confere a URL. |
| Como evita salvar duas vezes? | Botão desabilitado enquanto `salvando` e o ViewModel ignora uma segunda chamada. Na exclusão, o id fica em `excluindo`. |

## Se algo der errado

- Login do Google não volta para o app: conferir se está na porta **3000** (`--web-port 3000`).
- "Configuração ausente": faltou `--dart-define-from-file=env.json`.
- Sem internet na sala: mostrar os testes (`flutter test`) e os prints de `docs/prints/`.
