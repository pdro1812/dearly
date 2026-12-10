# Dearly

> Menos tela. Mais conexão.

## Problema, público-alvo e objetivo

Conversamos o dia todo pelo celular, mas quase não criamos memórias que dá para guardar. O Dearly incentiva a troca de cartas escritas à mão.

- **Público-alvo:** quem troca (ou quer trocar) cartas com família, amigos ou pessoas de outros lugares.
- **Objetivo:** ser um caderno digital das cartas. A pessoa cadastra com quem troca cartas, registra cada carta enviada ou recebida, acompanha o status (rascunho, enviada, recebida) e guarda uma foto da carta como lembrança.

## Integrantes

- Pedro Ottoni
- Gabriel Maldaner

## Funcionalidades

- Lista de cartas ordenada por data, com resumo (enviadas, recebidas, rascunhos)
- Pesquisa por título ou nome do correspondente e filtro por status
- CRUD completo de cartas: criar, consultar (lista e detalhe), editar e excluir
- Estado e cidade do correspondente escolhidos a partir da API de Localidades do IBGE (nome padronizado, com busca sem acento)
- CRUD de correspondentes, com contagem de cartas trocadas e bloqueio de exclusão quando ainda há cartas
- Formulários com validação (campos obrigatórios, tamanho mínimo, data que não pode ser no futuro, limite de 300 caracteres)
- Indicadores de carregamento, botão de salvar desabilitado durante o envio, diálogo de confirmação antes de excluir, mensagens de sucesso e erro
- Foto da carta escolhida de um arquivo ou da câmera, conforme o navegador (recurso adicional)
- Dados salvos no navegador (`localStorage`) e recuperados ao reabrir o app

## Tecnologias e pacotes

- Flutter e Dart
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): persistência das cartas e correspondentes
- [`image_picker`](https://pub.dev/packages/image_picker): escolha da foto da carta
- [`path_provider`](https://pub.dev/packages/path_provider): dependência do `PhotoService` (não é usada no navegador)
- [`http`](https://pub.dev/packages/http): consulta à API de Localidades do IBGE
- [`intl`](https://pub.dev/packages/intl): datas no formato `dd/MM/yyyy`

## Estrutura do projeto

```
lib/
├── main.dart                         # MaterialApp e tema
├── models/
│   ├── correspondent.dart
│   ├── ibge_location.dart            # BrazilState e City (JSON do IBGE)
│   └── letter.dart                   # Letter e enum LetterStatus
├── services/
│   ├── correspondent_service.dart    # CRUD de correspondentes
│   ├── ibge_service.dart             # API do IBGE (só HTTP)
│   ├── letter_service.dart           # CRUD de cartas
│   └── photo_service.dart            # escolha da foto e conversão para base64
├── screens/
│   ├── home_screen.dart              # lista, pesquisa e filtro
│   ├── letter_form_screen.dart       # criar e editar carta
│   ├── letter_detail_screen.dart
│   ├── correspondents_screen.dart
│   └── correspondent_form_screen.dart
└── widgets/
    ├── letter_card.dart
    ├── letter_photo.dart             # mostra a foto da carta (base64)
    ├── status_chip.dart
    └── empty_message.dart
test/
└── models_test.dart                  # conversão JSON dos modelos
```

## Versão, plataforma e execução

- Flutter: 3.44.9 (stable) com Dart 3.12.2 (mínimo 3.35)
- Plataforma: **Flutter Web**. O layout se adapta a uma largura de celular (use as ferramentas do Chrome para simular, por exemplo 390 px)

```bash
git clone https://github.com/pdro1812/dearly.git
cd dearly
flutter pub get
flutter run -d chrome
```

## Acesso a dados

**Alternativa A: persistência local.**

Os dados ficam no `shared_preferences`, como listas em JSON:

| Chave | Conteúdo |
|---|---|
| `letters` | lista de cartas (`id`, `correspondentId`, `title`, `date`, `status`, `notes`, `photoPath`) |
| `correspondents` | lista de correspondentes (`id`, `name`, `city`, `uf`, `relation`, `notes`) |

As telas não acessam o `shared_preferences` diretamente: usam `LetterService` e `CorrespondentService`. No Flutter Web não existe pasta de arquivos, então a foto (reduzida) é salva dentro da própria carta, em base64, no campo `photoPath`.

### API de Localidades do IBGE

Além da persistência local, o formulário de correspondente consulta a [API de Localidades do IBGE](https://servicodados.ibge.gov.br/api/docs/localidades), pública e sem chave, para padronizar a cidade:

| Operação | Endpoint |
|---|---|
| Listar estados | `GET /api/v1/localidades/estados?orderBy=nome` |
| Listar municípios do estado | `GET /api/v1/localidades/estados/{UF}/municipios?orderBy=nome` |

O JSON vira objetos `BrazilState` e `City`. A cidade só é aceita se existir na lista da UF escolhida, e é salva com o nome oficial (ex.: digitar "sao paulo" salva "São Paulo"). As listas ficam em memória enquanto o app está aberto. Sem internet, o formulário mostra o erro e um botão "Tentar de novo". O `IbgeService` só faz HTTP; quem salva é o `CorrespondentService`.

Por privacidade, o app nunca guarda endereço, só a cidade do correspondente.

## Credenciais

Não há login nem credenciais.

## Prints das telas

| Tela inicial | Nova / editar carta | Detalhe da carta |
| :---: | :---: | :---: |
| <img src="docs/tela-inicial.png" alt="Tela inicial com lista, pesquisa e filtros" width="240" /> | <img src="docs/form.png" alt="Formulário de nova carta" width="240" /> | <img src="docs/detalhes.png" alt="Tela de detalhes da carta" width="240" /> |

## Fluxo de telas

```mermaid
flowchart TD
  H["Minhas cartas<br/>LetterCard · StatusChip · EmptyMessage"] -->|botão +| LF["Nova / editar carta"]
  H -->|toque na carta| LD["Detalhe da carta<br/>StatusChip"]
  LD -->|Editar| LF
  LD -->|Excluir| H
  H -->|ícone pessoas| C["Correspondentes<br/>EmptyMessage"]
  C -->|botão + ou toque| CF["Novo / editar correspondente"]
  LF -->|sem correspondentes: Cadastrar| CF
```

[Ver imagem do fluxo de telas (PNG)](docs/diagrama.png)

## Recurso adicional: foto da carta

- **Finalidade:** guardar a carta física como lembrança, junto com o registro.
- **Funcionamento:** no formulário, "Tirar foto" abre a câmera (ou o seletor de arquivos, dependendo do navegador) e "Galeria" permite escolher uma imagem. O `image_picker` devolve a imagem, que o `PhotoService` reduz (largura máxima de 1000 px e qualidade 70) e converte para base64, guardando o resultado na própria carta. A foto aparece na lista e no detalhe e some junto com a carta; ao trocar ou remover a foto, a imagem anterior deixa de ser usada.
- **Referências:** [image_picker](https://pub.dev/packages/image_picker), [path_provider](https://pub.dev/packages/path_provider), [Flutter cookbook: take a picture](https://docs.flutter.dev/cookbook/plugins/picture-using-camera).

## Limitações conhecidas

- Sem match por interesses, chat ou envio real de cartas
- Dados ficam só no navegador usado (sem backup ou sincronização; limpar os dados do site apaga tudo)
- Cadastrar ou editar correspondente exige internet (consulta ao IBGE); cartas e a lista funcionam offline
- Correspondentes cadastrados antes da integração com o IBGE aparecem só com a cidade, até serem editados
- As fotos ficam no armazenamento do navegador (cerca de 5 MB), então cabem poucas; em computadores, "Tirar foto" abre o seletor de arquivos

## Vídeo de apresentação

- [Apresentação do Dearly no YouTube (não listado)](https://youtu.be/VBdYf5m7bbE)

