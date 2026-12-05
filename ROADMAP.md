# ROADMAP – Trabalho Final (muque)

Programação para Dispositivos Móveis I – Unitins 2026-2
Grupo: **Rafael Diniz, Pedro Lucas, Guilherme Valadares, João Vitor Araújo**
Plano escrito em 25/11/2026. Última atualização: 27/11/2026 (CRUD, detalhe, sobre, filtros e roteiro de 28/11 prontos na `develop`; falta testar contra o Supabase real e tirar os prints).

---

## 1. Datas

| Data | O que acontece | Valor | Prazo interno do grupo |
|---|---|---|---|
| 21/11 | Parte 1: requisitos 1, 2 e 3 (telas, MVVM, API REST) | 1,0 | já passou (ver pergunta em aberto 1) |
| **28/11** | **Parte 2: requisitos 4, 5 e 6** (login Google, CRUD, segurança) + ajustes da parte 1 | 1,0 | **tudo em `main` até 27/11 às 22h** |
| **05/12** | **Trabalho completo + requisito 7** (filtros) + entrega no Classroom (repositório e README) | 3,0 | **tudo em `main` até 04/12 às 22h** |
| 12/12 | A2: defesa individual escrita | 4,0 | cada um estuda o app inteiro (seção 9) |

Depois do prazo interno só entram correções de erro, nada de funcionalidade nova.

---

## 2. O que já está pronto (base)

O repositório começou do zero em 25/11. A base já compila (`flutter analyze` sem problemas; hoje `flutter test` tem 58 testes passando) e contém:

- Projeto `flutter create --platforms=android,web`, pacote `app_treino_academia`, org `br.edu.unitins`.
- Dependências do tutorial: `supabase_flutter`, `shared_preferences`, `material_ui` (todos os imports usam `package:material_ui/material_ui.dart`) e `http`.
- Estrutura MVVM: `lib/models`, `lib/services`, `lib/repositories`, `lib/viewmodels`, `lib/views`, mais `lib/config`.
- Chaves fora do repositório: `lib/config/env.dart` lê `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` via `--dart-define-from-file=env.json` (`env.json` no `.gitignore`, `env.example.json` como modelo). Sem as chaves, o app mostra uma tela explicando como rodar.
- Login do tutorial (Aula 13): `AuthService`, `LoginViewModel`, `AuthGate`, `LoginPage` com e-mail/senha, Google e "Manter-me conectado". Logout na aba Perfil.
- `AndroidManifest.xml` com deep link `br.edu.unitins.apptreino://login-callback/` em `intent-filter` separado e permissão `INTERNET`.
- Navegação: `HomePage` com barra inferior (Treinos, Exercícios, Perfil) e rotas nomeadas em `lib/config/rotas.dart`.
- `supabase/schema.sql`: tabela `treinos` (CRUD), tabela opcional `exercicios_do_treino`, RLS ligado e políticas só para `authenticated`. Testado num Postgres local: o papel `anon` recebe "permission denied" e o `authenticated` consegue fazer o CRUD. `supabase/seed.sql` tem 7 treinos de exemplo.
- Catálogo da API wger funcionando (service, repository, viewmodel e tela com os 4 estados), com testes que não usam a internet.
- `TreinoRepository.listar()` funcionando, para o João trabalhar nos filtros sem esperar o restante do CRUD.
- Telas e métodos que faltam estão marcados com `// TODO(Nome): ...` dizendo quem faz o quê. Para listar todos:
  `git grep -n "TODO("`

---

## 3. Divisão do trabalho (resumo)

| Integrante | Responsável por | Requisitos | Revisa os PRs de |
|---|---|---|---|
| **Rafael Diniz** | Base/arquitetura, projeto Supabase (schema, RLS), Google Cloud, login Google no Chrome e no Android, integração e entrega | 2, 4, 6 | Pedro |
| **Pedro Lucas** | CRUD de treinos: repository (criar/editar/excluir), formulário com validação, lista com editar/excluir | 1, 5 | João Vitor |
| **Guilherme Valadares** | API wger: busca, detalhe do exercício, imagens, paginação, testes | 1, 3 | Rafael |
| **João Vitor Araújo** | Filtros na consulta e na tela, telas restantes (detalhe do treino, sobre), revisão de overflow, README com prints, roteiros das apresentações | 1, 7 | Guilherme |

Quem apresenta cada requisito (sugestão):
- 28/11: Rafael (4 e 6), Pedro (5), Guilherme (ajustes da parte 1 e requisito 3), João (navegação/telas, requisito 1).
- 05/12: João (7), Pedro (5), Guilherme (3), Rafael (visão geral, 2, 4 e 6).

**Design:** o app se chama **muque** e segue o visual de iPhone descrito na [seção 10](#10-design-muque-com-visual-de-iphone). Cada um aplica essas regras nas telas que já são suas.

---

## 4. Checklists por integrante

Regra para todos: **uma branch por tarefa**, PR para `main` (seção 6). Antes de abrir o PR: `flutter analyze` sem erros, `flutter test` passando e o app aberto no Chrome sem faixa amarela de overflow.

### 4.1 Rafael Diniz – base, Supabase, login e integração

**Até 26/11 (manhã) – desbloqueia o grupo**
- [x] Criar o projeto no Supabase (nome `app-treino-academia`). O formulário novo do Supabase só oferece regiões gerais; "Américas" caiu em Oregon (us-west-2), o que não muda nada para o trabalho. Project URL e Publishable key no `env.json` local.
- [ ] Mandar o conteúdo do `env.json` para os 3 colegas **em mensagem privada**. Nunca no repositório, em issue, em PR ou em print. *(Rafael enviando em 25/11.)*
- [x] SQL Editor: rodar `supabase/schema.sql` e depois `supabase/seed.sql`. Conferido pela API: sem login, `select` e `insert` em `treinos` retornam `permission denied` (HTTP 401).
- [ ] Rodar as 2 consultas de conferência do fim do `schema.sql` e guardar o print (RLS = true, roles = `{authenticated}`).
- [x] Authentication > URL Configuration: Redirect URLs `br.edu.unitins.apptreino://login-callback/` e `http://localhost:3000/**`; Site URL `http://localhost:3000`.
- [x] Google Cloud: tela de consentimento (Branding e Audience), cliente "Aplicativo da Web" com o callback do Supabase. Provedor Google ativado no Supabase com Client ID e Client Secret.
- [ ] Google Cloud > Público-alvo > **Test users**: conferir que estão os e-mails Google dos 4 integrantes e da professora (sem isso o Google barra o login).
- [x] Adicionar Pedro (`PedroFortaleza`), Guilherme (`guilhermevaladaress`) e João (`Araujo04`) como colaboradores. Convites enviados em 25/11: **cada um precisa aceitar** o convite no e-mail ou em github.com/rafaelsdiniz/app-treino-academia/invitations.

**Até 27/11 às 22h – parte 2**
- [ ] `test/login-chrome` *(25/11: login com Google, lista dos 7 treinos e "Sair da conta" funcionando; faltam e-mail/senha e "Manter-me conectado" com F5)*: rodar `flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json` e testar Google, e-mail/senha, "Manter-me conectado" marcado e desmarcado (F5) e "Sair da conta". Pronto quando os 6 passos do item 7 do tutorial passarem.
- [ ] `test/login-android`: mesmo teste no emulador ou celular (deep link volta para o app). Se der erro, ver a seção 8 do tutorial.
- [x] Demonstração do requisito 6 sem login: `curl "<URL>/rest/v1/treinos" -H "apikey: <PUBLISHABLE_KEY>"` deve falhar (permission denied). Guardar o print **com a chave borrada**. *(04/12: responde 401 "permission denied for table treinos".)*
- [x] Revisar e aprovar os PRs do Pedro (CRUD). Conferir que nenhuma View usa `Supabase.instance`.
- [ ] 27/11 à noite: com tudo em `main`, rodar o fluxo completo (login, CRUD, catálogo, logout) no Chrome e no Android.
- [x] Rodar `git grep -nE "supabase\.co|sb_publishable|eyJ"` na `main`: só podem aparecer textos de exemplo da documentação. *(04/12: só links e exemplos.)*

**Até 04/12 às 22h – trabalho completo**
- [ ] Aplicar os ajustes pedidos pela professora em 28/11 (criar uma issue por ajuste e distribuir).
- [x] (Opcional, junto com o Guilherme) `feat/exercicios-do-treino`: `lib/models/exercicio_do_treino.dart` + `lib/repositories/exercicio_do_treino_repository.dart` usando a tabela `exercicios_do_treino` já criada no schema, e o botão "Adicionar a um treino" no detalhe do exercício. *(Feito: exercícios do treino com vínculo à wger.)*
- [x] Atualizar este ROADMAP (marcar o que foi feito) e a tabela do requisito 2 no README se a estrutura mudar.
- [x] Adicionar a professora como colaboradora (ou confirmar outra forma de acesso, ver pergunta 3). *(04/12: repositório público.)*

**05/12 – entrega**
- [x] Conferência final da seção 8 (todos os requisitos), `git grep` das chaves e repositório acessível à professora.
- [x] Criar a tag `v1.0` (`git tag v1.0 && git push --tags`) e enviar o link no Classroom.

### 4.2 Pedro Lucas – CRUD de treinos (requisito 5)

Arquivos: `lib/repositories/treino_repository.dart` (só `criar`, `atualizar`, `excluir`), `lib/viewmodels/treino_form_view_model.dart`, `lib/viewmodels/treinos_view_model.dart` (só `excluir`), `lib/views/treinos/treino_form_page.dart`, `lib/views/treinos/treinos_page.dart` (só `_itemTreino`).

**Pode começar já, sem o Supabase**
- [x] `feat/validacoes-treino`: implementar `validarNome` (obrigatório, 2 a 80), `validarDuracao` (inteiro de 5 a 300) e `validarObservacoes` (até 500) no `TreinoFormViewModel`. Teste em `test/viewmodels/treino_form_view_model_test.dart` (para criar o ViewModel no teste: `TreinoRepository(SupabaseClient('http://localhost', 'chave-falsa'))`). Pronto quando os testes passarem.
- [x] `feat/form-treino`: montar a `TreinoFormPage` (Form, TextFormField, 2 DropdownButtonFormField, botão Salvar desabilitado enquanto `salvando`). Em edição, preencher os campos com `widget.original`. Pronto quando não salvar com campo inválido e não der overflow com o teclado aberto.

**Até 27/11 às 22h (precisa do `env.json` do Rafael)**
- [x] `feat/crud-repository`: implementar `criar` (`insert(...).select().single()`), `atualizar` (`update(...).eq('id', ...)`) e `excluir` (`delete().eq('id', ...)`). Pronto quando as mudanças feitas no app aparecerem no Table Editor do Supabase.
- [x] `feat/lista-treinos`: trocar o `ListTile` de `_itemTreino` por um Card com grupo, dia e duração; menu com "Editar" (abre o formulário com o treino) e "Excluir" (AlertDialog "Tem certeza?" na View, depois `_vm.excluir`). Implementar `TreinosViewModel.excluir` com SnackBar de sucesso ou erro.
- [x] Testar com 2 contas diferentes: cada uma só vê os próprios treinos (combinado com a professora; conferido com RLS em 04/12).
- [ ] Revisar e aprovar os PRs do João Vitor (os filtros mexem no repository).

**Até 04/12 às 22h**
- [x] Mensagens amigáveis para `PostgrestException` (sem internet, violação de CHECK) no formulário e na lista.
- [x] Impedir duplo toque em Salvar e Excluir.
- [ ] Mandar para o João os prints de lista, formulário com erro de validação, edição e confirmação de exclusão.

### 4.3 Guilherme Valadares – API wger (requisito 3)

Arquivos: `lib/services/wger_service.dart`, `lib/repositories/exercicio_repository.dart`, `lib/viewmodels/catalogo_view_model.dart`, `lib/views/catalogo/*`, `lib/models/exercicio.dart`, `lib/models/categoria_exercicio.dart`, `test/services/*`, `test/views/catalogo_page_test.dart`.

Não depende do Supabase: dá para começar hoje.

**Até 27/11 às 22h (ajustes da parte 1)**
- [ ] Ler o catálogo que já está pronto, do service até a tela, e conseguir explicar o caminho de uma requisição (é pergunta certa na apresentação e na A2).
- [x] `feat/catalogo-busca`: campo "Buscar exercício" acima da lista. A busca fica no ViewModel (filtro local sobre `exercicios`) e a tela mostra o estado **vazio** quando nada é encontrado. Adicionar o teste do estado vazio da busca. Pronto quando a busca "xyz" mostrar o estado vazio.
- [x] `feat/exercicio-detalhe`: completar a `ExercicioDetalhePage` (imagem com `errorBuilder`, descrição, músculos e equipamentos em Chips, crédito "wger.de – CC-BY-SA"). Pronto quando não houver overflow num celular pequeno.
- [x] `feat/catalogo-imagens`: miniatura na lista quando `imagemUrl` existir; ícone quando não existir.
- [ ] Revisar e aprovar os PRs do Rafael.

**Até 04/12 às 22h**
- [x] `feat/catalogo-paginacao`: `PaginaExercicios` (itens + `next`) no repository e botão "Carregar mais" no fim da lista.
- [x] Traduzir os nomes dos músculos para português (mapa no model, como em `CategoriaExercicio`).
- [x] Testes do `CatalogoViewModel`: troca de categoria, busca vazia e erro.
- [x] (Opcional, com o Rafael) botão "Adicionar a um treino" no detalhe.
- [x] Mandar para o João os prints do catálogo nos 4 estados (para o erro, desligue o Wi-Fi).

### 4.4 João Vitor Araújo – filtros, telas restantes, README e apresentações

Arquivos: `lib/repositories/treino_repository.dart` (só `aplicarFiltros`), `lib/models/treino_filtro.dart`, `lib/views/treinos/filtro_treinos_sheet.dart`, `lib/views/treinos/treino_detalhe_page.dart`, `lib/views/perfil/*`, `lib/viewmodels/treinos_view_model.dart` (só `limparFiltros`/debounce), `README.md`, `docs/prints/`.

**Até 27/11 às 22h**
- [x] `feat/detalhe-treino`: completar a `TreinoDetalhePage` (nome, chips de grupo e dia, duração, observações, "Cadastrado por" e data). Botão "Editar" abre `Rotas.treinoForm` e, se voltar `true`, faz `Navigator.pop(context, true)`.
- [x] `feat/sobre`: completar a `SobrePage` (disciplina, integrantes, link do repositório, crédito da wger).
- [ ] Revisar o overflow de todas as telas no Chrome com DevTools em modo celular (360x640), com o teclado aberto e na horizontal. Abrir uma issue para cada problema e marcar o dono da tela.
  *(27/11: lista, formulário, detalhe, sobre e painel de filtros já têm teste automático em 360x640 sem overflow; falta conferir no Chrome com o teclado aberto e na horizontal.)*
- [x] Criar `docs/prints/` e começar os prints (login, catálogo, perfil).
- [x] Roteiro da apresentação de 28/11 (em [`docs/apresentacao-28-11.md`](docs/apresentacao-28-11.md)): ordem da demonstração, quem fala cada requisito e o que mostrar no painel do Supabase (Users, Table Editor, políticas de RLS).
- [ ] Revisar e aprovar os PRs do Guilherme.

**Até 04/12 às 22h – requisito 7**
- [x] `feat/filtros-consulta`: implementar `aplicarFiltros` (`ilike('nome', '%texto%')`, `eq('grupo_muscular', ...)`, `eq('dia_semana', ...)`). O filtro tem que ir **na consulta ao Supabase**, não num `where` da lista no Dart. Pronto quando a aba Network do Chrome mostrar o filtro na URL `/rest/v1/treinos?...`. Guardar esse print para a apresentação.
- [x] `feat/filtros-ui`: completar `mostrarFiltroTreinos` (busca, grupo e dia, botões Limpar e Aplicar), `TreinoFiltro.copyWith`, Badge com a quantidade de filtros no ícone e `limparFiltros()` no ViewModel.
- [x] Debounce de 400 ms na busca por texto, se a busca ficar na própria lista.
- [x] README final: prints de todas as telas em `docs/prints/`, passo a passo conferido por alguém que não rodou o projeto ainda. *(04/12: prints em `docs/prints/`.)*
- [ ] Roteiro da apresentação de 05/12.

---

## 5. Dependências entre as partes

```
Rafael: projeto Supabase + env.json (26/11 manhã)
   ├─> Pedro: crud-repository, lista-treinos   (validações e formulário NÃO esperam)
   ├─> João: filtros-consulta                  (detalhe-treino e sobre NÃO esperam)
   └─> todos: testar login

Guilherme: não depende de ninguém (a wger não usa chave)

Pedro: form-treino ──> João: botão "Editar" do detalhe usa Rotas.treinoForm
Pedro: crud-repository ─┐
Guilherme: detalhe ─────┴─> (opcional) Rafael + Guilherme: exercicios-do-treino
```

Arquivos que duas pessoas mexem (cuidado com conflitos):
- `lib/repositories/treino_repository.dart`: Pedro mexe só em `criar`/`atualizar`/`excluir`; João só em `aplicarFiltros`.
- `lib/views/treinos/treinos_page.dart`: Pedro mexe só em `_itemTreino`; João só nos `actions` da AppBar (Badge do filtro).
- `lib/viewmodels/treinos_view_model.dart`: Pedro mexe em `excluir`; João em `limparFiltros`/debounce.
- `lib/config/rotas.dart`: só mudar se criar tela nova. Avise no grupo antes.

Se o Supabase atrasar, cada um continua nas tarefas que não dependem dele (marcadas acima).

---

## 6. Branches, commits e PRs

- `main` sempre compila e roda. Ninguém faz push direto na `main`.
- Uma branch por tarefa, criada a partir da `main` atualizada:
  ```bash
  git switch main && git pull
  git switch -c feat/form-treino
  ```
  Prefixos: `feat/` (funcionalidade), `fix/` (correção), `test/` (testes), `docs/` (README e prints), `chore/` (configuração).
- Commits pequenos, em português e no imperativo: "Adiciona validação do nome do treino".
- Antes do PR:
  ```bash
  flutter analyze
  flutter test
  git grep -nE "supabase\.co|sb_publishable|eyJ"   # nenhuma chave real
  ```
  Se o `flutter analyze` quebrar com `FormatException: Unexpected end of input`, é o caminho da pasta com acento (ex.: "Área de trabalho"): bug do analisador do Dart, não do código. Clone o projeto numa pasta sem acentos (ex.: `~/projetos/app-treino-academia`).
- PR para `main` com título claro e descrição contendo: o que foi feito, como testar, print da tela e `Fecha #<issue>` se houver issue.
- Cada PR precisa da aprovação do revisor da tabela da seção 3. O autor faz o merge depois da aprovação.
- Conflito: quem abriu o PR resolve (`git pull origin main` na branch, resolver, testar, push).
- O `env.json` **nunca** entra em commit. Se entrar por engano, avise o Rafael na hora: vai ser preciso gerar uma chave nova no Supabase, porque apagar o arquivo não tira a chave do histórico.

---

## 7. Perguntas em aberto

1. **O grupo já tem código da parte 1 (21/11)?** Este repositório começou do zero. Se existir código antigo, decidir até 26/11 se: (a) as telas antigas são trazidas para esta estrutura (cada dono traz as suas), ou (b) esta estrutura é levada para o repositório antigo. Não manter dois repositórios.
2. Quais ajustes a professora pediu na apresentação de 21/11? Anotar aqui e virar issues.
3. Qual é o usuário GitHub da professora (para dar acesso ao repositório privado)? Ou ela prefere que o repositório fique público na entrega? Se ficar público, conferir antes que não há chave em nenhum commit.
4. A apresentação vai ser no Chrome ou no Android? Testar nos dois, mas ensaiar no que for usado.
5. Quem envia no Classroom: um por grupo ou cada integrante?

---

## 8. Checklist final de entrega (05/12)

| # | Requisito | Onde está atendido | Dono | OK |
|---|---|---|---|---|
| 1 | Pelo menos 4 telas, navegação, sem overflow, formulário com validação | Telas: `views/auth/login_page.dart`, `views/home/home_page.dart`, `views/treinos/treinos_page.dart`, `treino_form_page.dart`, `treino_detalhe_page.dart`, `views/catalogo/catalogo_page.dart`, `exercicio_detalhe_page.dart`, `views/perfil/perfil_page.dart`, `sobre_page.dart`. Navegação: `config/rotas.dart` + NavigationBar. Validação: `TreinoFormViewModel.validar*` + `Form` | João / Pedro | [x] |
| 2 | MVVM: models/, services/, repositories/, viewmodels/, views/; View não chama http nem Supabase; navegação na View | Pastas em `lib/`. Conferir com `git grep -n "Supabase.instance\|package:http" lib/views lib/viewmodels` (não pode ter resultado). Navegação só em `lib/views` (`Navigator`) | Rafael | [x] |
| 3 | API REST pública ligada ao tema, com carregando/sucesso/vazio/erro | wger: `services/wger_service.dart` → `repositories/exercicio_repository.dart` → `viewmodels/catalogo_view_model.dart` (`EstadoTela`) → `views/catalogo/catalogo_page.dart`. Testes em `test/views/catalogo_page_test.dart` | Guilherme | [x] |
| 4 | Login Google pelo Supabase, só logado acessa, logout | `services/auth_service.dart`, `views/auth/auth_gate.dart`, `views/auth/login_page.dart`, botão "Sair da conta" em `views/perfil/perfil_page.dart`. Deep link no `AndroidManifest.xml` | Rafael | [x] |
| 5 | CRUD no Supabase, cada usuário com seus dados (combinado com a professora) | `repositories/treino_repository.dart` (listar, criar, atualizar, excluir), telas de treinos. O RLS separa por usuário | Pedro | [x] |
| 6 | RLS ligado, política só para autenticados, chaves fora do repositório | `supabase/schema.sql` (RLS + políticas `to authenticated` + `revoke ... from anon`), `lib/config/env.dart`, `env.json` no `.gitignore`, `env.example.json` | Rafael | [x] |
| 7 | Pelo menos um filtro aplicado na consulta ao Supabase | `TreinoRepository.aplicarFiltros` (nome com `ilike`, grupo e dia com `eq`), `views/treinos/filtro_treinos_sheet.dart` | João | [x] |

Entrega:
- [x] `flutter analyze` sem erros e `flutter test` passando na `main`. *(04/12: 93 testes.)*
- [x] `git grep -nE "supabase\.co|sb_publishable|eyJ"` sem chave real (só os exemplos da documentação).
- [x] Repositório acessível à professora. *(público desde 04/12)*
- [x] README com tema, integrantes, API usada, passos para rodar e prints de todas as telas.
- [x] Link do repositório enviado no Google Classroom até 05/12.
- [x] Tag `v1.0` criada.

---

## 9. O que cada um precisa estudar para a A2 (12/12)

A defesa é **individual e escrita**: cada um responde pelo app inteiro, não só pela sua parte. Todos devem saber:
- MVVM: o papel de Model, Service, Repository, ViewModel e View neste app, e por que a View não chama http nem Supabase.
- `ChangeNotifier` + `notifyListeners` + `ListenableBuilder`: como a tela redesenha sozinha.
- Navegação com `Navigator.pushNamed`/`pop` e devolução de resultado (`pop(context, true)`).
- `Form`, `TextFormField.validator` e `GlobalKey<FormState>`.
- `async`/`await`, `Future`, `try`/`catch` e os 4 estados de uma tela que busca dados.
- Supabase: Auth (Google, sessão, `onAuthStateChange`, "Manter-me conectado" com SharedPreferences), consultas (`select`, `insert`, `update`, `delete`, `eq`, `ilike`, `order`), RLS e políticas, e a diferença entre publishable key e secret key.
- Por que as chaves ficam fora do repositório e como o `--dart-define` funciona.
- Fluxo do login Google: app → Google → Supabase (callback) → app (deep link ou localhost:3000).

Foco de cada um (estudar principalmente o que **não** fez):
- **Rafael**: o CRUD do Pedro (consultas do repository, validação do formulário) e os filtros do João.
- **Pedro**: o catálogo da wger do Guilherme (http, `jsonDecode`, estados) e o fluxo do login Google.
- **Guilherme**: Supabase (CRUD, RLS, políticas) e o `AuthGate`.
- **João Vitor**: a cadeia da wger (service → repository → viewmodel) e o `AuthService`/"Manter-me conectado".

Sugestão: em 10/12, cada um explica em 5 minutos, para os outros três, uma parte que não fez.

---

## 10. Design: muque com visual de iPhone

O nome do app é **muque**, tudo em minúsculo, e a logo é um bíceps flexionado (o "muque"). Cor principal laranja queimado `#A5411B`, apoio pêssego `#F9E7DD`, fundo `#F4F4F6`, superfície `#FFFFFF`, texto `#202124`; no modo escuro o destaque é `#FFAE87`. A identidade completa está em [`design/IDENTIDADE_VISUAL.md`](design/IDENTIDADE_VISUAL.md): logo e variações em `design/logo/`, paleta, tipografia, prancha em `design/identidade-visual.png` e as regras de interface no estilo iOS. O ícone do app (Android e web), a cor do tema e a logo na tela de login já estão aplicados.

O nome do pacote (`app_treino_academia`), o repositório e o deep link `br.edu.unitins.apptreino://login-callback/` **continuam iguais**: trocar o deep link quebra o login com Google.

### Objetivo
Parecer um app de iPhone: limpo, com bastante respiro, títulos grandes, cantos bem arredondados, cards claros sobre fundo cinza bem leve (listas agrupadas do iOS), uma única cor de destaque e ícones de traço fino.

### Regras para quem faz telas (cada um nas suas)
- Use as cores do tema (`Theme.of(context).colorScheme`) e as constantes de `lib/config/tema.dart`. Nada de cor fixa (`Colors.red`, `Color(0xFF...)`) dentro das telas.
- Espaçamentos em múltiplos de 8 (8, 16, 24, 32). Margem lateral das telas: 16.
- Listas e formulários em **cards agrupados** (Card com cantos arredondados, sem sombra forte), como os Ajustes do iPhone.
- Um botão principal por tela (`FilledButton`), o resto como `TextButton` ou `OutlinedButton`.
- Ícones de um estilo só: `CupertinoIcons` (já está no pubspec) ou os Material arredondados (`Icons.*_rounded`). Não misturar.
- Estados vazio, erro e carregando usando os widgets de `lib/views/widgets/estado_widgets.dart`, com ícone, uma frase curta e, no erro, o botão "Tentar novamente".
- Sem faixa amarela de overflow em 360×640, com o teclado aberto.

### Quem faz o quê
| Integrante | Telas |
|---|---|
| Rafael | Login (logo já aplicada), Perfil, tema geral (`tema.dart`) |
| Pedro | Lista de treinos (cards) e formulário |
| Guilherme | Catálogo e detalhe do exercício |
| João Vitor | Detalhe do treino, Sobre, filtros e prints do README com o visual final |

