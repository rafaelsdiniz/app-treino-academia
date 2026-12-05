# muque

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="design/logo/png/logo-horizontal-negativo-1200.png">
  <img src="design/logo/png/logo-horizontal-1200.png" alt="muque" width="240">
</picture>

O **muque** é um aplicativo Flutter para organizar treinos de academia. É o trabalho final de *Programação para Dispositivos Móveis I* (Unitins, 2026-2).

Com o app, o usuário entra com a conta Google, monta os próprios treinos da semana com os exercícios de cada um (séries, repetições e carga), vê o treino do dia no painel, filtra por nome, grupo muscular e dia, completa o perfil e consulta um catálogo público de exercícios.

> Plano de trabalho, divisão de tarefas e checklist de entrega: [ROADMAP.md](ROADMAP.md).

[Guia de identidade visual](design/IDENTIDADE_VISUAL.md) · [Prancha de apresentação](design/identidade-visual.png)

## Integrantes

- Rafael Diniz
- Pedro Lucas
- Guilherme Valadares
- João Vitor Araújo

## Tecnologias e API

- Flutter (Android e Web), com o pacote `material_ui` no lugar do Material do SDK
- [Supabase](https://supabase.com): autenticação com Google (e e-mail/senha) e banco PostgreSQL
- `shared_preferences` para a opção "Manter-me conectado"
- `http` para a API REST pública
- **API pública: [wger](https://wger.de/api/v2/)** (Workout Manager), sem chave. Endpoints usados:
  - `GET https://wger.de/api/v2/exercisecategory/`: categorias de exercício
  - `GET https://wger.de/api/v2/exerciseinfo/?category=<id>&limit=20&offset=0`: exercícios com traduções, músculos, equipamentos e imagens
  - `GET https://wger.de/api/v2/exerciseinfo/<id>/`: um exercício, para mostrar a foto e o detalhe dos exercícios ligados a um treino
  - Dados da wger sob licença CC-BY-SA.

## Requisitos do trabalho

| # | Requisito | Onde está |
|---|---|---|
| 1 | Pelo menos 4 telas, navegação, formulários com validação | `lib/views/`, `lib/config/rotas.dart` |
| 2 | MVVM | `lib/models`, `lib/services`, `lib/repositories`, `lib/viewmodels`, `lib/views` |
| 3 | API REST pública com carregando/sucesso/vazio/erro | Aba **Exercícios** (wger) |
| 4 | Login Google (Supabase) e logout | `AuthGate`, `LoginPage`, aba **Perfil** |
| 5 | CRUD no Supabase (cada usuário com seus dados, como combinado com a professora) | Aba **Treinos** (tabelas `treinos` e `exercicios_do_treino`) e **Perfil** (`perfis`) |
| 6 | RLS + chaves fora do repositório | `supabase/schema.sql`, `lib/config/env.dart` |
| 7 | Filtro na consulta ao Supabase | Filtros da aba **Treinos** |

## Estrutura

```
lib/
├── main.dart                 inicializa o Supabase (chaves via --dart-define) e o tema
├── config/                   env (chaves), tema, rotas nomeadas, dependências
├── models/                   Treino, ExercicioDoTreino, Perfil, TreinoFiltro, GrupoMuscular, DiaSemana, Exercicio, CategoriaExercicio
├── services/                 AuthService (Supabase Auth), WgerService (HTTP da wger)
├── repositories/             Treino, ExercicioDoTreino e Perfil (Supabase), ExercicioRepository (wger)
├── viewmodels/               ChangeNotifiers com o estado e as regras de cada tela
└── views/                    telas (auth, home, painel, treinos, catalogo, perfil) e widgets
supabase/
└── schema.sql                tabelas, RLS, políticas e plano sugerido (rodar de novo migra a versão antiga)
test/                         testes de models, viewmodels e telas (sem internet; ver test/fakes.dart)
docs/                         roteiros das apresentações e prints
```

Regras do MVVM neste projeto: a View só desenha e repassa ações ao ViewModel, e também faz a navegação (`Navigator`). O ViewModel não conhece widgets. Só os repositories e services falam com o Supabase e com a wger.

## Como configurar

### 1. Supabase

1. Em <https://supabase.com/dashboard>, crie um projeto (New project).
2. Em **Project Settings > API** (ou **Connect**), copie a **Project URL** e a **Publishable key**. Use sempre a publishable key, nunca a secret/service_role.
3. Em **SQL Editor > New query**, cole e rode `supabase/schema.sql`. Se o banco já tinha a versão anterior (treinos compartilhados), rodar de novo migra: cada treino vai para quem o cadastrou. Toda conta começa com um plano sugerido de segunda a sexta (5 treinos com exercícios), criado pelo próprio banco no cadastro. Contas que já existiam e não tinham treino ganham o plano ao rodar o arquivo. Cada exercício do plano já vem ligado ao exercício correspondente da wger: no detalhe do treino, o botão (i) ao lado dele abre a descrição, os músculos e a ilustração. Rodar o arquivo de novo também liga os exercícios dos planos criados antes desse vínculo.
4. Em **Authentication > URL Configuration**:
   - Site URL: `http://localhost:3000`
   - Redirect URLs (2 itens):
     - `br.edu.unitins.apptreino://login-callback/` (Android, deep link)
     - `http://localhost:3000/**` (navegador)
5. Em **Authentication > Sign In / Providers > Email**, deixe o provedor de e-mail ativo (opcional).

### 2. Google Cloud (login com Google)

1. Em <https://console.cloud.google.com/>, crie ou selecione um projeto e abra **APIs e serviços > Tela de consentimento OAuth**.
2. Configure **Branding** (nome e e-mail de suporte) e **Público-alvo**. Em modo de teste, adicione em **Usuários de teste** as contas Google que vão entrar no app (integrantes e professora).
3. Em **Clientes > Criar cliente**, escolha **Aplicativo da Web**. Em **URIs de redirecionamento autorizados**, cole o *Callback URL (for OAuth)* que aparece no Supabase em **Authentication > Sign In / Providers > Google**. O formato é `https://<project-ref>.supabase.co/auth/v1/callback`. Não use o deep link do app aqui.
4. Copie o **Client ID** e o **Client Secret**, volte ao Supabase em **Authentication > Sign In / Providers > Google**, ative o provedor, cole os dois e salve.

> O Google devolve o usuário para o **Supabase**, e o Supabase devolve para o **app**. São dois retornos diferentes.

### 3. Chaves no projeto (fora do repositório)

As chaves **não** ficam no código. Copie o modelo e preencha com os dados do passo 1:

```bash
cp env.example.json env.json
```

```json
{
  "SUPABASE_URL": "<Project URL>",
  "SUPABASE_PUBLISHABLE_KEY": "<Publishable key>"
}
```

O `env.json` está no `.gitignore` e não pode ser commitado. Se o app abrir com a tela "Configuração ausente", é porque o `--dart-define-from-file` não foi passado.

## Como rodar

Requer Flutter 3.47 ou mais novo (exigência do pacote `material_ui`). Testado com Flutter 3.50.1.

```bash
flutter pub get
flutter analyze
flutter test

# Navegador (sempre na porta 3000, igual à Redirect URL do Supabase)
flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json

# Android (emulador ou celular)
flutter run --dart-define-from-file=env.json
```

Também dá para passar as chaves uma a uma:

```bash
flutter run -d chrome --web-port 3000 \
  --dart-define=SUPABASE_URL=<Project URL> \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<Publishable key>
```

No VS Code, as configurações "Chrome (porta 3000)" e "Android" do `.vscode/launch.json` já passam o `env.json`.

## Segurança do banco

- RLS ligado nas tabelas `perfis`, `treinos` e `exercicios_do_treino`.
- Cada usuário só vê e altera o que é dele: as políticas usam `user_id = auth.uid()` nos treinos, `id = auth.uid()` no perfil, e nos exercícios conferem se o treino pertence ao usuário. O papel `anon` não tem nenhum privilégio.
- O `user_id` é preenchido pelo banco (`default auth.uid()`), então o app nunca envia de quem é o treino.
- O perfil é criado sozinho no primeiro login (trigger em `auth.users`).
- Para conferir, rode as consultas do fim de `supabase/schema.sql`.

## Prints das telas

Capturas em 390×844 (tamanho de celular), feitas com dados de exemplo.

| Painel | Login | Treinos | Novo/editar treino |
|---|---|---|---|
| ![Painel](docs/prints/painel.png) | ![Login](docs/prints/login.png) | ![Treinos](docs/prints/treinos.png) | ![Formulário](docs/prints/treino_form.png) |

| Filtros | Detalhe do treino | Catálogo (wger) | Detalhe do exercício |
|---|---|---|---|
| ![Filtros](docs/prints/filtros.png) | ![Detalhe](docs/prints/treino_detalhe.png) | ![Catálogo](docs/prints/catalogo.png) | ![Exercício](docs/prints/exercicio_detalhe.png) |

| Perfil |
|---|
| ![Perfil](docs/prints/perfil.png) |

Estados do catálogo: carregando, sucesso, vazio e erro.

| Carregando | Sucesso | Vazio | Erro |
|---|---|---|---|
| ![](docs/prints/catalogo_carregando.png) | ![](docs/prints/catalogo_sucesso.png) | ![](docs/prints/catalogo_vazio.png) | ![](docs/prints/catalogo_erro.png) |

## Referências

- Tutorial da disciplina: *Login no Supabase com Conta Google* (Aula 13)
- Supabase – Login with Google: <https://supabase.com/docs/guides/auth/social-sign-in/auth-google>
- Supabase – Deep linking: <https://supabase.com/docs/guides/auth/native-mobile-deep-linking>
- Supabase – Row Level Security: <https://supabase.com/docs/guides/database/postgres/row-level-security>
- Flutter – Arquitetura recomendada: <https://docs.flutter.dev/app-architecture/guide>
- API wger: <https://wger.de/api/v2/>
