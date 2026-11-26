# Identidade visual do muque

![Marca muque em laranja queimado e grafite](logo/png/logo-horizontal-1200.png#gh-light-mode-only)
![Marca muque em laranja claro e branco suave](logo/png/logo-horizontal-negativo-1200.png#gh-dark-mode-only)

O **muque** é um app para organizar e compartilhar treinos semanais e consultar exercícios. O nome vem da gíria brasileira para o bíceps contraído. O símbolo traduz o gesto em uma silhueta contínua com o punho erguido, o cotovelo baixo e uma curva larga para o bíceps.

[Prancha de apresentação em 1920 × 1080](identidade-visual.png) · [Explorações de conceito](exploracoes/LEIA-ME.md)

## Construção do símbolo

O símbolo foi desenhado à mão em uma malha de **64 × 64 unidades**. Um único contorno preenchido combina a diagonal do antebraço, o topo plano do punho e a curva do bíceps. A base horizontal une o cotovelo ao braço. Entre o punho e o bíceps, o espaço negativo aberto preserva a leitura do gesto em uma cor e nas reduções.

- **Área de proteção** — reserve 8 unidades ao redor do contorno visível da composição, medidas na escala do símbolo usado. A margem equivale a 8 px quando a malha do símbolo mede 64 px.
- **Tamanho mínimo digital** — use o símbolo a partir de **16 × 16 px**, a composição horizontal a partir de **120 px de largura** e a vertical a partir de **96 px de largura**. Nas reduções, preserve a área de proteção.
- **Logotipo** — escreva **muque** sempre em minúsculas, inclusive em início de frase. Em texto corrido, prefira começar com «O muque». As letras do logotipo vêm de Inter Display Bold, com espaçamento ajustado e convertido em curvas nos SVGs.

## Variações e aplicações

| Arquivo | Uso |
| --- | --- |
| [Símbolo](logo/simbolo.svg) | Favicons, avatares e espaços onde o nome já está presente. |
| [Horizontal](logo/logo-horizontal.svg) | Login, README, cabeçalhos e rodapés de apresentações. É a composição preferencial. |
| [Vertical](logo/logo-vertical.svg) | Capas, aberturas de slides e espaços em que a marca fica centralizada. |
| [Negativo](logo/logo-horizontal-negativo.svg) | Superfícies escuras uniformes. Usa laranja claro no símbolo e branco suave no nome. |
| [Monocromática preta](logo/logo-horizontal-mono-preto.svg) | Impressão em uma tinta, documentos e aplicações claras. |
| [Monocromática branca](logo/logo-horizontal-mono-branco.svg) | Fundos sólidos escuros ou laranja da marca. |

Os arquivos `simbolo`, `logo-horizontal` e `logo-vertical` têm os mesmos sufixos `-negativo`, `-mono-preto` e `-mono-branco`. Prefira os [SVGs](logo/) para materiais escaláveis. Os [PNGs transparentes](logo/png/) incluem o símbolo principal em 128, 256, 512 e 1024 px, suas variações em 512 px, as horizontais com 1200 px de largura e as verticais com 512 px de largura.

### Ícone do app

O [ícone comum](logo/icone-app.svg) tem o símbolo branco centralizado sobre um quadrado laranja de cantos contínuos. A silhueta ocupa aproximadamente 61% da largura. O ícone adaptativo do Android e o `maskable` da Web usam fundo laranja de ponta a ponta e mantêm a silhueta dentro do círculo seguro central. No favicon, o braço ocupa uma proporção maior do quadrado para preservar o recorte interno em 16 px.

## Paleta

O laranja queimado permanece como cor da marca. Ele dá presença à silhueta branca do ícone e oferece contraste para o texto dos botões. O pêssego sinaliza seleções e os cinzas neutros mantêm a separação entre o fundo e os grupos de conteúdo.

| Função | Hex | Aplicação |
| --- | --- | --- |
| Principal | `#A5411B` | Símbolo, ícone do app, ações principais e links. |
| Apoio | `#F9E7DD` | Fundo suave para uma seleção ou filtro ativo, com texto laranja queimado. |
| Fundo | `#F4F4F6` | Fundo de telas agrupadas. |
| Superfície | `#FFFFFF` | Cards, grupos de linhas e barra de navegação. |
| Texto | `#202124` | Títulos e conteúdo principal. |
| Texto auxiliar | `#585B63` | Legendas e metadados. |
| Sucesso | `#236640` | Confirmações, como «Treino salvo». |
| Erro | `#A52932` | Erros e validação de campos, como «Informe o e-mail». |
| Aviso | `#815114` | Avisos que pedem atenção, como «Conexão instável». |

No tema escuro, o fundo é `#1C1C1F`, a superfície é `#262629`, o texto principal é `#F7F7F8` e o auxiliar é `#C7C8CF`. Use laranja claro `#FFAE87` para ações e `#4C3025` como fundo de seleção. Nos botões de fundo laranja claro, use grafite `#202124` para o texto. Use `#FFB3B7` para erros sobre superfícies escuras.

### Contraste para texto

| Texto e fundo | Razão |
| --- | ---: |
| Grafite sobre branco / cinza claro | 16,10:1 / 14,66:1 |
| Texto auxiliar sobre branco / cinza claro | 6,79:1 / 6,18:1 |
| Branco sobre laranja queimado | 6,23:1 |
| Laranja queimado sobre cinza claro / pêssego | 5,67:1 / 5,19:1 |
| Sucesso / erro / aviso sobre branco | 6,89:1 / 7,09:1 / 6,73:1 |
| Texto principal / auxiliar sobre superfície escura | 14,09:1 / 9,05:1 |
| Laranja claro sobre superfície escura / grafite sobre laranja claro | 8,38:1 / 8,94:1 |
| Laranja claro sobre seleção escura / erro sobre superfície escura | 6,63:1 / 8,90:1 |

Essas combinações atendem ao nível AA para texto de tamanho normal, cujo mínimo é 4,5:1. Indique cada estado também com uma mensagem ou ícone com rótulo. [Critério 1.4.3 das WCAG](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)

## Tipografia e ícones

- **Logotipo** — Inter Display Bold, peso 700, com espaçamento ajustado entre as letras. Use os arquivos vetoriais com as letras em curvas.
- **Títulos em peças gráficas** — Inter Bold, peso 700. A família tem licença SIL Open Font License. [Inter no Google Fonts](https://fonts.google.com/specimen/Inter) · [Licença e projeto da fonte](https://github.com/rsms/inter)
- **Interface** — use a fonte resolvida pelo Flutter para a plataforma. O app usa peso 700 no título da barra e regular para textos corridos.
- **Ícones de interface** — prefira `CupertinoIcons` do pacote já presente no app. Para peças que adotem Material Symbols, use a família **Rounded**, com traço leve e sem preenchimento como padrão. Use a mesma família em toda a tela e mantenha nomes ou rótulos acessíveis nos controles. [Guia do Material Symbols](https://developers.google.com/fonts/docs/material_symbols)

## Interface no estilo iOS

- **Espaçamento** — use 8, 16, 24 e 32 dp. Adote 16 dp de margem lateral, 16 dp dentro de grupos e 24 dp entre seções.
- **Hierarquia** — títulos de tela de 28–32 sp em peso 700, alinhados à esquerda. Títulos de seção de 18–20 sp, corpo de 16 sp e legendas de 13–14 sp. Permita quebra de linha e ampliação do texto pelo sistema.
- **Superfícies** — use fundo cinza claro e cards brancos de raio 16 dp com sombra mínima ou zero. Agrupe itens por dia ou assunto em uma única superfície. Use divisórias finas e recuadas entre linhas do mesmo grupo.
- **Campos e botões** — campos com raio 12 dp e borda visível, botões com raio próximo de 16 dp e área de toque de pelo menos 48 dp. Use um `FilledButton` para a ação principal e `TextButton` ou `OutlinedButton` para as demais.
- **Login** — centralize a assinatura horizontal de 160 dp sobre os campos e selecione a versão da marca conforme o tema. Mantenha o formulário rolável para acomodar telas baixas e o teclado.
- **Navegação e destaque** — use ícones arredondados de cerca de 24 dp com rótulos curtos na barra inferior. Reserve o laranja para ações principais, foco e seleção. Use o pêssego como fundo de uma seleção ou filtro, em pequenas áreas. As telas devem ler as cores de `Theme.of(context).colorScheme`.
- **Evite** sobrepor cards, empilhar superfícies elevadas, alternar famílias de ícones ou usar gradientes, brilhos e várias cores de destaque.

## Usos corretos e incorretos

- **README** — use a horizontal com fundo transparente, nas versões principal e negativa conforme o modo de exibição.
- **Apresentação** — coloque a vertical sobre branco na abertura ou a negativa sobre grafite. Use a horizontal em cabeçalhos e mantenha a área de proteção.
- **App** — centralize a horizontal acima dos campos de login. No launcher, use o símbolo branco e o fundo laranja.
- **Evite** esticar, inclinar, recolorir, inverter a posição dos elementos, alterar a grafia, adicionar contornos ou sombras e sobrepor a marca a fotos movimentadas. Sobre uma fotografia, aplique uma superfície lisa com contraste suficiente antes de inserir a marca.
