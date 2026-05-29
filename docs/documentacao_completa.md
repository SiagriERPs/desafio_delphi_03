# Controle de Negociação — Documentação Completa

> **Versão do documento:** 1.1
> **Última atualização:** Maio de 2026
> **Plataforma:** Windows 32-bit
> **Banco de dados:** Firebird 2.1

---

## Sumário

1. [Visão Geral](#1-visão-geral)
2. [Funcionamento do Sistema](#2-funcionamento-do-sistema)
3. [Arquitetura](#3-arquitetura)
4. [Camadas do Sistema](#4-camadas-do-sistema)
5. [Telas e Fluxos](#5-telas-e-fluxos)
6. [Banco de Dados](#6-banco-de-dados)
7. [Validações e Regras de Negócio](#7-validações-e-regras-de-negócio)
8. [Relatórios](#8-relatórios)
9. [Criptografia](#9-criptografia)
10. [Sistema de Migração](#10-sistema-de-migração)
11. [Testes](#11-testes)
12. [Concorrência e Threading](#12-concorrência-e-threading)
13. [Tecnologias e Dependências](#13-tecnologias-e-dependências)
14. [Práticas e Padrões](#14-práticas-e-padrões)
15. [Estrutura de Arquivos](#15-estrutura-de-arquivos)

---

## 1. Visão Geral

O **Controle de Negociação** é um sistema desktop Delphi para gestão de negociações entre **produtores rurais** e **distribuidores**. Cada produtor possui **limites de crédito** configuráveis por distribuidor, e as negociações passam por um fluxo de **aprovação**, **conclusão** ou **cancelamento**.

O sistema foi construído com **Delphi Community Edition 11 Alexandria** utilizando **FireDAC** para acesso ao **Firebird 2.1**, empregando uma **mini-ORM própria baseada em atributos RTTI**, além dos padrões **Repository**, **Service Layer**, e **Composition Root** para injeção de dependência manual.

### Principais Funcionalidades

- Cadastro de produtores (com CPF/CNPJ criptografado) e definição de limites de crédito por distribuidor
- Cadastro de distribuidores (com CNPJ criptografado)
- Cadastro de produtos com preço de venda
- Criação e edição de negociações com múltiplos itens
- Validação de saldo de crédito antes de aprovar uma negociação
- Fluxo de status: Pendente → Aprovada → Concluída, ou Pendente → Cancelada
- Relatório HTML com gráficos SVG (barras, rosca) e tabela detalhada
- Migrações automáticas de banco de dados via scripts SQL versionados

---

## 2. Funcionamento do Sistema

### 2.1 Inicialização

```
[Executável]
    |
    v
[TfrmSplash] — tela inicial sem borda, barra de progresso
    |
    v
[TServicoMigracao.ExecutarTodas]
    |— Cria/conecta ao banco Firebird
    |— Cria tabela MIGRACAO se necessário
    |— Executa scripts SQL pendentes da pasta migracoes/
    |— Ajusta colunas VARCHAR(64) para comportar dados criptografados
    |
    v
[TfrmMain] — janela principal com menu lateral
```

### 2.2 Navegação Principal

A janela principal (`TfrmMain`) possui um menu lateral esquerdo com seções expansíveis:

```
┌─────────────────────────────────────┐
│  Gestao Empresarial                 │  ← logo
├─────────────────────────────────────┤
│  ▼ Cadastros                        │  ← clica para expandir/recolher
│     P  Produtores                   │
│     D  Distribuidores               │
│     R  Produtos                     │
├─────────────────────────────────────┤
│  ▼ Negociacoes                      │  ← clica para expandir/recolher
│     N  Nova Negociacao              │
│     A  Aprovacao                    │
│     Q  Consulta                     │
├─────────────────────────────────────┤
│                          S  Sair    │  ← sempre visível no final
└─────────────────────────────────────┘
```

Cada item lateral abre o respectivo formulário como uma janela MDI-like (criada com `Application.CreateForm` exibida via `.Show`).

### 2.3 Fluxo de Negociação

```
1. Cadastrar Produtor
   |— Define nome, CPF/CNPJ
   |— Opcional: Define limites de crédito por distribuidor
   v
2. Cadastrar Distribuidor
   |— Define nome, CNPJ
   v
3. Cadastrar Produto
   |— Define nome, preço de venda
   v
4. Criar Negociação (status: Pendente)
   |— Seleciona produtor e distribuidor
   |— Adiciona itens (produto, qtd, preço unitário)
   |— Sistema verifica saldo de crédito ao salvar
   v
5. Aprovação (Pendente → Aprovada)
   |— Revalida crédito com lock pessimista (FOR UPDATE WITH LOCK)
   |— Atualiza status e data de aprovação
   v
6. Conclusão (Aprovada → Concluída)
   |— Atualiza status e data de conclusão
   |
   |— Cancelamento (Pendente → Cancelada)
       — Registra data de cancelamento
```

---

## 3. Arquitetura

### 3.1 Diagrama de Camadas

```
┌──────────────────────────────────────────────────────┐
│                    VIEW (Forms)                       │
│  frm.Main  frm.Produtor  frm.EditorProdutor  ...      │
│  frm.ListagemBase (Template Method)                   │
└──────────────────────────┬───────────────────────────┘
                           │  depende de
                           v
┌──────────────────────────────────────────────────────┐
│              COMPOSITION ROOT                         │
│  TCompositionRoot — fábrica estática do grafo de DI   │
└──────────────────────────┬───────────────────────────┘
                           │  instancia
                           v
┌──────────────────────────────────────────────────────┐
│                   SERVICE LAYER                       │
│  TServicoProdutor  TServicoDistribuidor               │
│  TServicoNegociacao  TRelatorioNegociacao             │
│  (Regras de negócio, criptografia, validação)         │
└──────────────────────────┬───────────────────────────┘
                           │  depende de
                           v
┌──────────────────────────────────────────────────────┐
│                 REPOSITORY LAYER                      │
│  TRepositorioBase<T>  (genérico, CRUD via ORM)        │
│  TRepositorioProdutor  TRepositorioDistribuidor       │
│  TRepositorioProduto  TRepositorioNegociacao          │
└──────────────────────────┬───────────────────────────┘
                           │  usa
                           v
┌──────────────────────────────────────────────────────┐
│              ORM — CAMADA DE DADOS                     │
│  uAtributosORM (atributos RTTI)                       │
│  uMapeador (leitura TFDQuery → objeto)                │
│  uGeradorConsulta (SQL fluente: Query/Update/Delete)  │
└──────────────────────────┬───────────────────────────┘
                           │  executa SQL via
                           v
┌──────────────────────────────────────────────────────┐
│            INFRASTRUCTURE — CONEXÃO                   │
│  Infra.Connection  (FireDAC + threadvar + transações) │
│  TConexao  TConexaoTransacao  ITransacaoGerenciada    │
└──────────────────────────┬───────────────────────────┘
                           │
                           v
┌──────────────────────────────────────────────────────┐
│                 FIREBIRD 2.1                          │
│  Tabelas: PRODUTOR, DISTRIBUIDOR, PRODUTO,            │
│  LIMITE_CREDITO, NEGOCIACAO, ITEM_NEGOCIACAO          │
│  Stored Procedure: SP_SALDO_CREDITO                   │
└──────────────────────────────────────────────────────┘
```

### 3.2 Injeção de Dependência (Manual)

O sistema não utiliza um container IoC. A injeção é feita manualmente através de:

1. **Construtores com parâmetros**: Serviços recebem interfaces de repositórios e transações no construtor.
2. **Composition Root** (`TCompositionRoot`): Classe estática com métodos fábrica que constroem o grafo completo de dependências.
3. **Fallback**: Formulários têm dois construtores — um sem parâmetros (usa `TCompositionRoot` internamente) e outro com interfaces injetadas (para testes).

```pascal
// Exemplo: criação de TServicoNegociacao
class function TCompositionRoot.ServicoNegociacao: IServicoNegociacao;
var
  LRepositorio: IRepositorioNegociacao;
begin
  LRepositorio := TRepositorioNegociacao.Create;
  Result := TServicoNegociacao.Create(
    LRepositorio,
    TCompositionRoot.ServicoProdutor,
    TCompositionRoot.ServicoDistribuidor
  );
end;
```

---

## 4. Camadas do Sistema

### 4.1 Model (Entidades com ORM)

Cada entidade utiliza **atributos customizados** para mapear tabelas e colunas:

| Atributo | Propósito |
|---|---|
| `[Tabela('PRODUTOR')]` | Nome da tabela no banco |
| `[Coluna('NOME')]` | Nome da coluna |
| `[Chave]` | Campo que é chave primária |
| `[Ignorar]` | Campo que não persiste no banco |

```pascal
type
  [Tabela('PRODUTOR')]
  TProdutor = class
  private
    [Chave]
    [Coluna('ID')]
    FId: Integer;
    [Coluna('NOME')]
    FNome: string;
    [Coluna('CPF_CNPJ')]
    FCPF_CNPJ: string;
    [Ignorar]
    FLimites: TObjectList<TLimiteCredito>;
  end;
```

**Modelos:**

| Classe | Tabela | Descrição |
|---|---|---|
| `TProdutor` | `PRODUTOR` | Produtor rural com lista embutida de limites |
| `TLimiteCredito` | `LIMITE_CREDITO` | Limite de crédito de um produtor para um distribuidor |
| `TDistribuidor` | `DISTRIBUIDOR` | Distribuidor (nome, CNPJ) |
| `TProduto` | `PRODUTO` | Produto agrícola (nome, preço) |
| `TNegociacao` | `NEGOCIACAO` | Negociação com enum `TStatusNegociacao` (P/A/C/X) |
| `TItemNegociacao` | `ITEM_NEGOCIACAO` | Item de negociação (produto, qtd, valor) |

### 4.2 Repository (CRUD Genérico)

**`TRepositorioBase<T: class, constructor>`** provê:

| Método | Descrição |
|---|---|
| `BuscarPorId` | SELECT por chave primária |
| `BuscarTodos` | SELECT de todos os registros |
| `Salvar` | INSERT se ID = 0, senão UPDATE |
| `Excluir` | DELETE por ID |
| `ParaCada` | Itera registros com callback |

Repositórios concretos adicionam operações específicas:

| Repositório | Operações Extras |
|---|---|
| `TRepositorioProdutor` | `CarregarLimites`, `SalvarLimites`, `ExcluirLimites`, `ObterLimite` (com `FOR UPDATE WITH LOCK`) |
| `TRepositorioDistribuidor` | `BuscarPorCNPJ` |
| `TRepositorioNegociacao` | `CarregarItens`, `SalvarItens`, `BuscarFiltrado`, `AlterarStatus` (com lock otimista), `TotalAprovado` |

### 4.3 Service (Regras de Negócio)

| Serviço | Responsabilidades |
|---|---|
| `TServicoProdutor` | CRUD com criptografia transparente de CPF/CNPJ, cálculo de saldo de crédito |
| `TServicoDistribuidor` | CRUD com criptografia de CNPJ |
| `TServicoNegociacao` | Salvar (valida itens, crédito), Aprovar (valida transição + crédito), Concluir, Cancelar, CalcularDesconto (Strategy) |
| `TRelatorioNegociacao` | Geração de relatório HTML estático com gráficos SVG |

### 4.4 ORM Customizado (RTTI)

O ORM próprio é composto por três unidades que trabalham em conjunto: atributos de mapeamento, leitor de resultados (mapper) e gerador de consultas SQL (fluent builder). Não há dependência de bibliotecas externas.

#### 4.4.1 Atributos de Mapeamento (`uAtributosORM.pas`)

Atributos customizados Delphi (descendentes de `TCustomAttribute`) aplicados via colchetes `[]` sobre a classe e seus campos:

| Atributo | Alvo | Propósito |
|---|---|---|
| `[Tabela('NOME_TABELA')]` | Classe | Nome da tabela no banco |
| `[Coluna('NOME_COLUNA')]` | Campo | Nome da coluna no banco |
| `[Chave]` | Campo | Marca o campo como chave primária |
| `[Ignorar]` | Campo | Campo calculado/transiente — não participa de SQL |

A leitura é feita via `TRttiContext` (`System.Rtti`). Exemplo do fluxo interno:

```pascal
var
  LCtx: TRttiContext;
  LTipo: TRttiType;
  LAtributo: TCustomAttribute;
begin
  LCtx := TRttiContext.Create;
  LTipo := LCtx.GetType(TProdutor);
  for LAtributo in LTipo.GetAttributes do
    if LAtributo is Tabela then
      FTabela := Tabela(LAtributo).Nome;
```

#### 4.4.2 Mapeador (`uMapeador.pas`)

`TMapeador.Mapear<T>(AQuery: TFDQuery): T` percorre os campos publicados da classe `T` via RTTI e popula cada um conforme o valor retornado pelo `TFDQuery`:

1. Obtém o `TRttiType` da classe `T`
2. Itera os campos publicados (propriedades com `[Coluna]`)
3. Para cada campo, localiza a coluna correspondente no `TFDQuery` pelo nome
4. Aplica conversão de tipos:

| Tipo Delphi | Como lê do banco | Exemplo |
|---|---|---|
| `Integer` | `AQuery.FieldByName(Nome).AsInteger` | `ID` |
| `Int64` | `AsLargeInt` | |
| `string` | `AsString` | `NOME` |
| `TDate` | `AsDateTime` | `DATA_CADASTRO` |
| `TDateTime` | `AsDateTime` | |
| `Currency` | `AsCurrency` | `VALOR_TOTAL` |
| `Double` | `AsFloat` | `PRECO_VENDA` |
| `Boolean` | `AsString[1] in ['S','s']` | campo CHAR(1) S/N |
| Enumeração | `AsString[1]` → `TRttiEnumerationType.GetValue` | campo CHAR(1) P/A/C/X |
| `TBytes` | `AsBytes` | (não usado no momento) |

5. Se `AQuery.FieldByName(Nome).IsNull`, o campo não é atribuído (mantém o valor default do Delphi)

**Uso típico:**

```pascal
var
  Repositorio: IRepositorioProdutor;
  Produtor: TProdutor;
begin
  Produtor := Repositorio.BuscarPorId(42);
  // Produtor já está populado com todos os campos mapeados
end;
```

O `TMapeador` também suporta listas: `MapearLista<T>` percorre um `TFDQuery` já aberto e retorna `TObjectList<T>`.

#### 4.4.3 Gerador de Consultas (`uGeradorConsulta.pas`)

Três builders fluentes que geram SQL dinamicamente a partir dos atributos:

**`TQueryBuilder<T>` — SELECT fluente:**

```pascal
TQueryBuilder<TProdutor>
  .Create
  .Select('p.*, l.LIMITE')
  .Join('LEFT JOIN LIMITE_CREDITO l ON l.PRODUTOR_ID = p.ID')
  .Where('p.NOME LIKE :NOME', '%Silva%')
  .OrderBy('p.NOME')
  .ObterQuery
  .Open;
```

**`TUpdateBuilder<T>` — UPDATE fluente:**

```pascal
TUpdateBuilder<TProdutor>
  .Create
  .SetValue('NOME', 'Novo Nome')
  .Where('ID = :ID', 42)
  .Executar;
```

**`TDeleteBuilder<T>` — DELETE fluente:**

```pascal
TDeleteBuilder<TProdutor>
  .Create
  .Where('ID = :ID', 42)
  .Executar;
```

**Geração de SQL interno:**

- `Tabela` → lê da classe via `TRttiContext`
- Colunas → lidas dos campos com `[Coluna]`
- Parâmetros → usando `ParamByName` (FireDAC), evitando SQL injection
- O SQL gerado é algo como: `SELECT * FROM PRODUTOR WHERE NOME LIKE :NOME`

#### 4.4.4 Uso no `TRepositorioBase<T>`

O repositório base combina mapeador e query builder para implementar CRUD genérico sem SQL manual:

```pascal
function TRepositorioBase<T>.BuscarPorId(const AId: Integer): T;
var
  LQuery: TFDQuery;
begin
  LQuery := TQueryBuilder<T>.Create
    .Where('ID = :ID', AId)
    .ObterQuery;
  LQuery.Open;
  Result := TMapeador.Mapear<T>(LQuery);
end;
```

#### 4.4.5 Limitações Conhecidas

- **Sem JOIN automático**: Joins devem ser escritos manualmente no `.Join()`
- **Sem lazy loading**: Relacionamentos (ex.: itens de uma negociação) são carregados explicitamente
- **Sem change tracking**: O repositório salva todos os campos, não apenas os alterados
- **Sem geração de migração**: Scripts SQL são mantidos manualmente na pasta `migracoes/`
- **Enumerações**: Suportam apenas campos CHAR(1); enumerações multi-caracter exigem adaptação
- **Sem cache de metadados**: O RTTI é consultado a cada operação (impacto desprezível em aplicações desktop)

### 4.5 Infrastructure (Conexão e Transações)

**`TConexao`** — Gerencia `TFDConnection` por thread (`threadvar`):

```pascal
threadvar
  FBancoDados: TFDConnection;
  FPilhaTransacao: TStack<TConexaoTransacao>;
```

**`TConexaoTransacao`** — Implementa `ITransacaoGerenciada` com suporte a transações aninhadas:

| Método | Descrição |
|---|---|
| `Start` | Inicia transação ou incrementa contador de aninhamento |
| `Commit` | Comita apenas se for a transação raiz |
| `Rollback` | Marca como rollback-only; propaga rollback na raiz |
| `RollbackOnly` | Impede commit futuro |

---

## 5. Telas e Fluxos

### 5.1 Splash Screen (`TfrmSplash`)

**Arquivo:** `src\View\frm.Splash.pas`

Tela inicial sem borda exibida durante a execução das migrações. Contém:
- Título "Controle de Negociacao"
- Label de status ("Preparando banco de dados pela primeira vez...")
- Barra de progresso (marquee enquanto o total é desconhecido, normal quando a contagem de migrations é obtida)

Auto-fecha após o término das migrações.

### 5.2 Menu Principal (`TfrmMain`)

**Arquivos:** `src\View\frm.Main.pas`, `frm.Main.dfm`

Janela principal maximizada com menu lateral esquerdo (220px) em tom escuro (`#1E293B`). O layout é **100% DFM** — sem código de posicionamento em tempo de execução.

**Estrutura do menu lateral:**

```
Categoria "Cadastros" (recolhível)
  ├── Produtores → TfrmProdutor
  ├── Distribuidores → TfrmDistribuidor
  └── Produtos → TfrmProduto

Categoria "Negociacoes" (recolhível)
  ├── Nova Negociacao → TfrmNegociacao (lista)
  ├── Aprovacao → TfrmManutencaoNegociacao
  └── Consulta → TfrmConsultaNegociacao

Sair → Close
```

**Comportamento:** Clicar em uma categoria alterna a visibilidade dos subitens (acordeão). A seta `▼`/`▶` indica o estado expandido/recolhido. A área de conteúdo à direita exibe uma mensagem de boas-vindas centralizada via `TGridPanel` 3×3.

**Estrutura interna (wrapper panels):** Cada grupo de subitens está encapsulado em um `TPanel` wrapper (`pnlBodyCadastros`, `pnlBodyNegociacoes`) com `Align = alTop` e `Margins.Left = 20` para indentação. O accordion alterna a propriedade `Visible` do wrapper inteiro (1 controle) em vez de manipular 3 subitens individualmente, eliminando qualquer risco de desalinhamento ou mistura entre categorias. Os subitens dentro do wrapper não possuem `AlignWithMargins` — a indentação é herdada do wrapper.

```
pnlMenuItems (alClient)
  ItemCadastros         alTop    44px
  pnlBodyCadastros      alTop   120px   (Margins.Left=20)  ← wrapper
    ItemProdutor        alTop    40px
    ItemDistribuidor    alTop    40px
    ItemProduto         alTop    40px
  ItemNegociacoes       alTop    44px
  pnlBodyNegociacoes    alTop   120px   (Margins.Left=20)  ← wrapper
    ItemNovaNegociacao  alTop    40px
    ItemAprovacao       alTop    40px
    ItemConsulta        alTop    40px
  ItemSair              alBottom 40px
```

**TabOrder corrigido:** Os 5 filhos diretos de `pnlMenuItems` possuem TabOrder sequencial (0–4), evitando saltos de navegação por teclado.

**Atalhos:** `Escape` fecha a aplicação.

### 5.3 Listagem Base (`TfrmListagemBase`)

**Arquivo:** `src\View\frm.ListagemBase.pas`

Classe base abstrata que constrói dinamicamente toda a interface (sem DFM). Provê:

- **Header**: Painel escuro com título branco
- **Grid**: `TStringGrid` com linhas zebradas (cores alternadas)
- **Busca**: Caixa de texto com filtro em tempo real (paralelo via `TParallel.For`)
- **Botões**: Novo, Editar, Excluir, Fechar
- **Atalhos**: `F2`=Novo, `F3`=Editar, `Del`=Excluir, `Esc`=Fechar, duplo clique=Editar

**Carregamento assíncrono:** Os dados são carregados em `TTask` (ThreadPool) e atualizados na UI via `TThread.Queue`, evitando congelamento da tela.

**Tratamento de erros:** Falhas de FK ao excluir são capturadas e exibidas em caixa de mensagem.

### 5.4 Formulários de Listagem (Herdeiros)

| Formulário | Colunas no Grid | Funcionalidade Extra |
|---|---|---|
| `TfrmProdutor` | ID, Nome, CPF/CNPJ | Filtro por nome ou documento |
| `TfrmDistribuidor` | ID, Nome, CNPJ | Destaca em vermelho CNPJs no formato antigo (criptografado, sem formatação); exibe `*` após ID e tooltip orientando a reabrir/salvar |
| `TfrmProduto` | ID, Nome, Preço Venda | — |
| `TfrmNegociacao` | 9 colunas: Cód., Produtor, Distribuidor, Status, Datas, Total | Impede edição de negociações concluídas |

### 5.5 Editor de Produtor (`TfrmEditorProdutor`)

**Arquivo:** `src\View\frm.EditorProdutor.pas`

Janela modal com `TPageControl` de duas abas:

**Aba "Dados":**
- Nome (filtro: apenas letras e acentos)
- CPF/CNPJ (`TMaskEdit` com troca automática de máscara: CPF `000.000.000-00` ou CNPJ `00.000.000/0000-00` conforme a quantidade de dígitos digitados)
- Validação: nome obrigatório, CPF/CNPJ validado (algoritmo de dígitos verificadores)

**Aba "Limites":**
- Grade com colunas: ID, Distribuidor, Limite
- Combobox para selecionar distribuidor
- Campo de valor formatado como `R$ #,##0.00`
- Botões Adicionar e Remover
- **Regra:** É necessário salvar o produtor antes de adicionar limites

### 5.6 Editor de Distribuidor (`TfrmEditorDistribuidor`)

**Arquivo:** `src\View\frm.EditorDistribuidor.pas`

Formulário simples com campos de nome (filtrado) e CNPJ (mascarado). Valida nome obrigatório e dígitos do CNPJ.

### 5.7 Editor de Produto (`TfrmEditorProduto`)

**Arquivo:** `src\View\frm.EditorProduto.pas`

Campos de nome (filtrado) e preço de venda (numérico, formatado como `R$ #,##0.00` ao sair do campo). Valida nome obrigatório e preço > 0.

### 5.8 Editor de Negociação (`TfrmEditorNegociacao`)

**Arquivo:** `src\View\frm.EditorNegociacao.pas`

Formulário mais complexo com três seções:

**Dados:** Código (só leitura), status, datas; comboboxes de produtor e distribuidor; exibição do saldo de crédito (verde se suficiente, vermelho se excedido).

**Itens:**
- Combobox de produto (exibe "Nome (R$ X.XX)")
- Quantidade e preço unitário
- Botões Adicionar / Remover
- Grade com colunas: ID, ProdID, Produto, Quantidade, Preço Unit., Total
- Ao selecionar um produto, o preço unitário é preenchido automaticamente

**Footer:** Campo de total (recalculado a cada alteração).

**Ações:** Salvar (`Ctrl+S`), Cancelar (`Esc`).

**Validação na gravação:**
- Pelo menos 1 item obrigatório
- Saldo de crédito não pode ser excedido (lança `ELimiteCreditoExcedido`)
- Se editando negociação não-pendente, todos os campos são desativados

### 5.9 Manutenção de Negociação (`TfrmManutencaoNegociacao`)

**Arquivo:** `src\View\frm.ManutencaoNegociacao.pas`

Permite alterar o status de uma negociação pelo código:

1. Seleciona o código em uma combobox
2. Clica "Buscar" para carregar os detalhes
3. Visualiza dados completos (produtor, distribuidor, status, datas, itens)
4. Escolhe a ação:
   - **Aprovar** (habilitado se Pendente) — revalida crédito com lock pessimista
   - **Concluir** (habilitado se Aprovada)
   - **Cancelar** (habilitado se Pendente)
5. Cada ação exibe confirmação antes de executar

### 5.10 Consulta e Relatório (`TfrmConsultaNegociacao`)

**Arquivo:** `src\View\frm.ConsultaNegociacao.pas`

Filtros: Produtor, Distribuidor, Status (Todos/Pendente/Aprovada/Concluída/Cancelada), intervalo de datas.

Após filtrar (`F5`), exibe grade com resultados. O botão "Imprimir" gera relatório HTML e abre no navegador padrão.

---

## 6. Banco de Dados

### 6.1 Esquema Relacional

```
PRODUTOR (ID, NOME, CPF_CNPJ)
    |
    |---< LIMITE_CREDITO (ID, PRODUTOR_ID, DISTRIBUIDOR_ID, LIMITE)
    |        |
    |        |---< DISTRIBUIDOR (ID, NOME, CNPJ)
    |
    |---< NEGOCIACAO (ID, PRODUTOR_ID, DISTRIBUIDOR_ID, STATUS, DATA_CADASTRO, ...)
              |
              |---< ITEM_NEGOCIACAO (ID, NEGOCIACAO_ID, PRODUTO_ID, QUANTIDADE, PRECO_UNITARIO, VALOR_TOTAL)
                       |
                       |---< PRODUTO (ID, NOME, PRECO_VENDA)
```

### 6.2 Tabelas

#### PRODUTOR
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| NOME | VARCHAR(150) | NOT NULL |
| CPF_CNPJ | VARCHAR(64) | NOT NULL, UNIQUE |

#### DISTRIBUIDOR
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| NOME | VARCHAR(150) | NOT NULL |
| CNPJ | VARCHAR(64) | NOT NULL, UNIQUE |

#### PRODUTO
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| NOME | VARCHAR(150) | NOT NULL |
| PRECO_VENDA | NUMERIC(15,2) | NOT NULL, CHECK ≥ 0 |

#### LIMITE_CREDITO
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| PRODUTOR_ID | INTEGER | NOT NULL, FK → PRODUTOR(ID) |
| DISTRIBUIDOR_ID | INTEGER | NOT NULL, FK → DISTRIBUIDOR(ID) |
| LIMITE | NUMERIC(15,2) | NOT NULL, CHECK ≥ 0 |
| | | UNIQUE (PRODUTOR_ID, DISTRIBUIDOR_ID) |

#### NEGOCIACAO
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| PRODUTOR_ID | INTEGER | NOT NULL, FK → PRODUTOR(ID) |
| DISTRIBUIDOR_ID | INTEGER | NOT NULL, FK → DISTRIBUIDOR(ID) |
| STATUS | CHAR(1) | NOT NULL, CHECK IN ('P','A','C','X') |
| DATA_CADASTRO | DATE | NOT NULL |
| DATA_APROVACAO | DATE | |
| DATA_CONCLUSAO | DATE | |
| DATA_CANCELAMENTO | DATE | |
| VALOR_TOTAL | NUMERIC(15,2) | NOT NULL, CHECK ≥ 0 |

#### ITEM_NEGOCIACAO
| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| NEGOCIACAO_ID | INTEGER | NOT NULL, FK → NEGOCIACAO(ID) |
| PRODUTO_ID | INTEGER | NOT NULL, FK → PRODUTO(ID) |
| QUANTIDADE | NUMERIC(15,3) | NOT NULL, CHECK > 0 |
| PRECO_UNITARIO | NUMERIC(15,2) | NOT NULL, CHECK ≥ 0 |
| VALOR_TOTAL | NUMERIC(15,2) | NOT NULL |

### 6.3 Triggers do Banco

**Triggers de auto-increment (BEFORE INSERT):**
- `TRG_PRODUTOR_BI`, `TRG_DISTRIBUIDOR_BI`, `TRG_PRODUTO_BI`
- `TRG_LIMITE_CREDITO_BI`, `TRG_NEGOCIACAO_BI`, `TRG_ITEM_NEGOCIACAO_BI`

**Trigger especial da NEGOCIACAO (`TRG_NEGOCIACAO_BI`):**
- Se `DATA_CADASTRO` for nula, define como `CURRENT_DATE`
- Se `STATUS` for nulo/vazio, define como `'P'` (Pendente)

**Triggers de sincronização de total (ITEM_NEGOCIACAO):**
- `TRG_ITEM_NEG_AI` (AFTER INSERT): Recalcula `NEGOCIACAO.VALOR_TOTAL` somando todos os itens
- `TRG_ITEM_NEG_AU` (AFTER UPDATE): Idem
- `TRG_ITEM_NEG_AD` (AFTER DELETE): Idem (usa `OLD.NEGOCIACAO_ID`)

### 6.4 Stored Procedure: SP_SALDO_CREDITO

```sql
CREATE PROCEDURE SP_SALDO_CREDITO (
  P_PRODUTOR_ID INTEGER,
  P_DISTRIBUIDOR_ID INTEGER
) RETURNS (
  LIMITE NUMERIC(15,2),
  UTILIZADO NUMERIC(15,2),
  SALDO NUMERIC(15,2)
)
```

Calcula:
1. `LIMITE` = valor registrado em `LIMITE_CREDITO` para o par produtor/distribuidor
2. `UTILIZADO` = soma de `VALOR_TOTAL` das negociações com status `'A'` (Aprovada)
3. `SALDO` = `LIMITE - UTILIZADO`

### 6.5 Tabela de Migração: MIGRACAO

| Coluna | Tipo | Restrições |
|---|---|---|
| ID | INTEGER | PK, auto-generator |
| NOME | VARCHAR(100) | NOT NULL, UNIQUE |
| DATA_EXEC | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

---

## 7. Validações e Regras de Negócio

### 7.1 Validação de CPF/CNPJ

`TValidacao.ValidarCpfCnpj` no `uValidacao.pas`:

- Aceita CPF (11 dígitos) ou CNPJ (14 dígitos)
- Remove formatação (pontos, traços, barras)
- Rejeita sequências óbvias (111.111.111-11, 000.000.000-00, etc.)
- Implementa algoritmo padrão de dígitos verificadores (módulo 11)

### 7.2 Validação de Crédito (TOCTOU-safe)

`TServicoNegociacao.ValidarCredito`:

1. Abre transação explícita
2. Consulta `LIMITE_CREDITO` com `FOR UPDATE WITH LOCK` (lock pessimista)
3. Calcula `saldo = limite - total_aprovado` (soma de negociações com status 'A')
4. Se `valor_total > saldo` ou `saldo ≤ 0`, lança `ELimiteCreditoExcedido`
5. Commit ou rollback da transação

### 7.3 Máquina de Estados (Status)

```
          ┌─────────┐
          │ Pendente│
          │   (P)   │
          └────┬────┘
               │
      ┌────────┼────────┐
      v        v        v
  ┌──────┐ ┌──────┐ ┌────────┐
  │Aprova │ │Cancel│ │        │
  │  (A)  │ │  (X) │ │(EDITAR)│
  └───┬───┘ └──────┘ └────────┘
      v
  ┌──────┐
  │Concl │
  │  (C) │
  └──────┘
```

Transições:
| De | Para | Válido |
|---|---|---|
| Pendente (P) | Aprovada (A) | Sim |
| Pendente (P) | Cancelada (X) | Sim |
| Aprovada (A) | Concluída (C) | Sim |
| Qualquer outra | Qualquer outra | Não |

### 7.4 Lock Otimista na Alteração de Status

```sql
UPDATE NEGOCIACAO SET STATUS = :NOVO_STATUS, ...
WHERE ID = :ID AND STATUS = :STATUS_ATUAL
```

Se `RowsAffected = 0`, significa que outro usuário alterou o status concorrentemente. O sistema lança exceção "negociacao foi modificada por outro usuario".

### 7.5 Estratégia de Desconto (Pattern Strategy)

`TServicoNegociacao.CalcularDesconto` aceita uma função anônima (`TEstrategiaDesconto`):

```pascal
type
  TEstrategiaDesconto = reference to function(
    const AItem: TItemNegociacao; 
    const AIndice: Integer
  ): Currency;
```

Exemplos de uso (testes):
- Desconto percentual fixo: `5%` em cada item
- Desconto por item: `R$ 2,00` no primeiro, `R$ 3,00` no segundo
- Desconto progressivo: `indice * 0,5` reais

---

## 8. Relatórios

### 8.1 Relatório HTML (`TRelatorioNegociacao`)

**Arquivo:** `src\Service\Service.RelatorioNegociacao.pas`

Gera página HTML completa com:
- CSS inline (sem dependências externas)
- Gráficos SVG inline (sem bibliotecas JavaScript)

**Seções do relatório:**

1. **Cards de resumo** (flexbox): Total de negociações, Valor total, Pendentes, Aprovadas
2. **Gráfico de barras por status** (SVG): Barras horizontais coloridas (Pendente=laranja, Aprovada=azul, Concluída=verde, Cancelada=vermelho)
3. **Gráfico de rosca (donut)** (SVG): Segmentos circulares via `stroke-dasharray`, com legenda de contagem e percentual
4. **Top 10 produtores** (SVG): Agrega valores por produtor, ordena decrescente
5. **Tabela detalhada**: Código, Produtor, Distribuidor, Status, Datas, Valor Total

O relatório é gerado em uma thread separada e aberto no navegador padrão via `ShellExecute`.

---

## 9. Criptografia

### 9.1 Algoritmo

`TCriptografia` no `uCriptografia.pas`:

| Parâmetro | Valor |
|---|---|
| Algoritmo | AES-256-CBC |
| Provedor | Windows CryptoAPI (`advapi32.dll`) |
| Derivação de chave | SHA-256 da senha |
| IV (Initialization Vector) | SHA-256 de `senha + 'IV'` |

### 9.2 Cadeia de Senhas (Fallback)

```
1. Arquivo INI (appname.ini): seção [Criptografia], chave Senha
2. Variável de ambiente: NEGOCIACAO_CRYPTO_SENHA
3. Padrão hardcoded: 'ControleNegociacao.Aliare.2026'
```

### 9.3 Dados Criptografados

- **Produtor.CPF_CNPJ**: Criptografado ao salvar, descriptografado ao ler
- **Distribuidor.CNPJ**: Criptografado ao salvar, descriptografado ao ler

A criptografia é transparente para o usuário — as camadas de serviço (`TServicoProdutor`, `TServicoDistribuidor`) aplicam a criptografia automaticamente.

### 9.4 Impacto no Banco

Por serem mais longos que o texto plano, os valores criptografados exigem colunas `VARCHAR(64)` — o sistema de migração ajusta automaticamente as colunas `CPF_CNPJ` e `CNPJ` de `VARCHAR(18)` para `VARCHAR(64)`.

---

## 10. Sistema de Migração

### 10.1 Visão Geral

`TServicoMigracao` em `Migration\Servico.Migracao.pas` gerencia a evolução do esquema do banco de dados:

1. Lê arquivos `.sql` da pasta `migracoes/`
2. Ordena alfabeticamente (prefixo numérico `001_`, `002_`...)
3. Divide scripts pelo separador `GO`
4. Executa comandos individuais
5. Registra cada migration executada na tabela `MIGRACAO`

### 10.2 Localização da Pasta

O sistema busca a pasta `migracoes` em três locais (em ordem):

1. Mesmo diretório do executável
2. Diretório pai do executável (`..\migracoes`)
3. Diretório avô do executável (`..\..\migracoes`)

### 10.3 Scripts de Migração

| Arquivo | Conteúdo |
|---|---|
| `001_criar_produtor_distribuidor_produto.sql` | Cria tabelas PRODUTOR, DISTRIBUIDOR, PRODUTO + generators + triggers |
| `002_criar_limite_credito.sql` | Cria tabela LIMITE_CREDITO + FK, UNIQUE, CHECK |
| `003_criar_negociacao.sql` | Cria tabela NEGOCIACAO + FK, CHECK, trigger de auto-data/status |
| `004_criar_item_negociacao.sql` | Cria tabela ITEM_NEGOCIACAO + triggers de sincronização de total |
| `005_criar_sp_saldo_credito.sql` | Cria stored procedure SP_SALDO_CREDITO |

### 10.4 Ajustes Pós-Migração (Sempre Executados)

- Expande `DISTRIBUIDOR.CNPJ` para `VARCHAR(64)` se necessário (para dados criptografados)
- Expande `PRODUTOR.CPF_CNPJ` para `VARCHAR(64)` se necessário
- Recria constraints UNIQUE após alteração das colunas

---

## 11. Testes

### 11.1 Framework

DUnitX — instalado via `Tools > GetIt Package Manager`.

### 11.2 Projeto de Testes

`src\Tests\TesteControleNegociacao.dpr` com 11 unidades de teste.

> Documentação completa e detalhada em [`documentacao_testes.md`](documentacao_testes.md).

### 11.3 Fixtures e Cobertura

| Teste | Arquivo | Testes | O que cobre |
|---|---|---|---|
| `TTesteNegociacao` | `Test.Model.Negociacao.pas` | 16 | Criação, status inicial, recálculo de totais, conversão status/char |
| `TTesteItemNegociacao` | `Test.Model.ItemNegociacao.pas` | 4 | Método Calcular com zero, positivo, decimal |
| `TTesteServicoNegociacao` | `Test.Service.Negociacao.pas` | 20 | CRUD, aprovação, conclusão, cancelamento, crédito, descontos (percentual, por item, progressivo, closure) |
| `TTesteServicoProdutor` | `Test.Service.Produtor.pas` | 7 | CRUD, contagem de chamadas, criptografia roundtrip |
| `TTesteListagemAjudante` | `Test.uListagemHelper.pas` | 8 | Filtro paralelo, iteração de linhas |
| `TTesteConstantes` | `Test.uConstantes.pas` | 1 | COL_ID = 0 (primeira coluna do grid) |
| `TTesteCriptografia` | `Test.uCriptografia.pas` | 7 | Roundtrip, string vazia, caracteres especiais, acentos, consistência |
| **Total** | | **65** | |

### 11.4 Mocks

| Mock | Propósito |
|---|---|
| `TMockTransacao` | Implementação no-op de `ITransacaoGerenciada` |
| `TMockRepositorioNegociacao` | Repositório em memória com contadores de chamada |
| `TMockRepositorioProdutor` | Repositório em memória com limite configurável |
| `TMockServicoProdutor` | Mock de `IServicoProdutor` com saldo/limite configuráveis |

---

## 12. Concorrência e Threading

### 12.1 Carregamento Assíncrono de Dados

Em `TfrmListagemBase`:

```pascal
TTask.Run(
  procedure
  begin
    // Carrega dados em thread separada
    FDados := FServico.BuscarTodos;
    TThread.Queue(nil,
      procedure
      begin
        // Atualiza UI na thread principal
        PreencherGrid(FDados);
      end);
  end);
```

### 12.2 Filtro Paralelo

`TListagemAjudante.FiltrarIndices` utiliza `TParallel.For` do Delphi para avaliar critérios de busca em paralelo, acelerando a filtragem em grades com muitos registros.

### 12.3 Thread Safety (Conexão)

`TConexao` utiliza `threadvar` para garantir que cada thread tenha sua própria instância de `TFDConnection` e pilha de transações:

```pascal
threadvar
  FBancoDados: TFDConnection;
  FPilhaTransacao: TStack<TConexaoTransacao>;
```

O método `TConexao.FinalizarThread` libera esses recursos no bloco `finally` de cada `TTask`.

### 12.4 Seção Crítica

`TfrmListagemBase.FSecaoCritica` (`TCriticalSection`) protege o acesso concorrente aos dados carregados durante atualizações assíncronas.

### 12.5 Geração de Relatório

O relatório HTML é gerado em `TThread.CreateAnonymousThread` para não travar a interface. O navegador é aberto via `TThread.Queue` na thread principal.

### 12.6 Locks no Banco de Dados

- **Lock otimista**: Atualizações de status usam `WHERE STATUS = :STATUS_ATUAL` e verificam `RowsAffected`
- **Lock pessimista**: Consulta de limite de crédito usa `FOR UPDATE WITH LOCK` dentro de transação explícita

---

## 13. Tecnologias e Dependências

### 13.1 Stack Tecnológica

| Tecnologia | Versão | Uso |
|---|---|---|
| Delphi | 11 Alexandria Community Edition | IDE e compilador |
| VCL | Native | Interface gráfica |
| FireDAC | Native | Acesso a dados (driver FB) |
| Firebird | 2.1 | Banco de dados relacional |
| DUnitX | 1.x | Testes unitários |
| Windows CryptoAPI | `advapi32.dll` | Criptografia AES-256-CBC |

### 13.2 Dependências Externas

**Nenhuma.** O sistema não utiliza componentes de terceiros — apenas unidades nativas do Delphi (VCL, FireDAC, RTL) e APIs do Windows.

### 13.3 Bibliotecas Auxiliares no Caminho

O `.dproj` inclui paths para bibliotecas que **não são utilizadas** pelo sistema (legado de projetos anteriores):

- Horse (framework HTTP)
- Jhonson (JSON para Horse)
- horse-jwt
- horse-logger-lumberjack
- Delphi JOSE JWT

Essas bibliotecas permanecem no search path mas não são referenciadas em nenhum `uses`.

---

## 14. Práticas e Padrões

### 14.1 Padrões de Projeto

| Padrão | Implementação |
|---|---|
| **Repository** | `IRepositorioBase<T>` / `TRepositorioBase<T>` — CRUD genérico |
| **Service Layer** | `IServicoNegociacao` / `TServicoNegociacao` — regras isoladas da UI |
| **Dependency Injection** | Construtores com interfaces; `TCompositionRoot` como fábrica |
| **Composition Root** | `TCompositionRoot` — único ponto de wire-up do grafo de dependências |
| **Template Method** | `TfrmListagemBase` define esqueleto; herdeiros implementam métodos abstratos |
| **Fluent Builder** | `TQueryBuilder<T>`, `TUpdateBuilder<T>`, `TDeleteBuilder<T>` — encadeamento de métodos para SQL |
| **Strategy** | `TEstrategiaDesconto` — função anônima para cálculo de desconto |
| **Attribute-based Mapping** | Atributos `Tabela`, `Coluna`, `Chave`, `Ignorar` lidos via RTTI |
| **Unit of Work** | `ITransacaoGerenciada` + pilha de transações aninhadas |
| **Singleton (por thread)** | `TConexao.ObterBancoDados` — `threadvar` de conexão |

### 14.2 Convenções de Código

**Idioma:**
- Português para nomes de classes, métodos, variáveis, parâmetros, comentários e commits
- Exceção: termos técnicos consagrados (Query, Builder, Mapper, etc.)

**Classes, Interfaces e Tipos:**
- `T` prefixo para classes e records (`TProdutor`, `TRepositorioBase<T>`)
- `I` prefixo para interfaces (`IRepositorioProdutor`, `IServicoNegociacao`)
- Implementação de interface: `T` + nome sem `I` (`TRepositorioProdutor` implementa `IRepositorioProdutor`)
- `T` prefixo para tipos enumerados (`TStatusNegociacao`)
- `E` prefixo para classes de exceção (`ELimiteCreditoExcedido`)

**Campos e Propriedades:**
- `F` prefixo para campos privados (`FId`, `FNome`, `FLimites`)
- Propriedades públicas sem prefixo, mesmo nome do campo sem `F` (`property Id: Integer read FId`)
- Interfaces injetadas: `F` + nome da interface sem `I` (`FRepositorioProdutor: IRepositorioProdutor`)

**Parâmetros:**
- Prefixo `A` (Argument) para parâmetros de métodos (`AId: Integer`, `ANome: string`)
- `const` para parâmetros que não serão modificados dentro do método

**Variáveis Locais:**
- Prefixo `L` para variáveis locais (`LQuery: TFDQuery`, `LProdutor: TProdutor`)
- `I`, `J` para contadores de loop

**Métodos e Procedimentos:**
- Verbo no início indicando ação: `BuscarPorId`, `Salvar`, `Excluir`, `ValidarCredito`, `CalcularDesconto`
- PascalCase (primeira letra maiúscula de cada palavra)
- Getters/Setters: `GetNome`, `SetNome`

**Unidades (arquivos `.pas`):**
- Prefixo de camada + nome: `Infra.Connection.pas`, `Repository.Produtor.pas`, `Service.Negociacao.pas`
- Exceções: utilitários com `u` prefixo (`uConstantes.pas`, `uCriptografia.pas`)
- Formulários: prefixo `frm.` (`frm.Main.pas`, `frm.EditorProdutor.pas`)
- Moldes de teste: prefixo `Test.` + camada + nome (`Test.Service.Negociacao.pas`)

**Mocks:**
- Prefixo `TMock` + nome da interface sem `I` (`TMockRepositorioNegociacao`)
- `TMock` + nome do serviço sem `T` prefixo (`TMockServicoProdutor`)

**Arquivos de projeto:**
- DPR: `ControleNegociacao.dpr`
- DPROJ: `ControleNegociacao.dproj`
- DFM: mesmo nome do PAS correspondente (`frm.Main.dfm`, `frm.EditorProdutor.dfm`)

### 14.3 Estrutura de Diretórios

```
src/
├── ControleNegociacao.dpr        # Projeto principal
├── ControleNegociacao.dproj      # Configuração do projeto
├── u*.pas                        # Utilitários (constantes, criptografia, etc.)
├── CompositionRoot.pas           # Fábrica de dependências
│
├── Infra/                        # Infraestrutura (conexão, transações)
├── Migration/                    # Serviço de migração
├── Model/                        # Entidades de domínio
├── Repository/                   # Acesso a dados (CRUD)
├── Service/                      # Regras de negócio
├── View/                         # Formulários (telas)
├── migracoes/                    # Scripts SQL de migração
├── Tests/                        # Testes unitários (DUnitX)
│   └── Mocks/                    # Implementações mock para testes
│
bin/                              # Saída de build (executável)
data/                             # Banco de dados Firebird (.fdb)
docs/                             # Documentação
```

### 14.4 Boas Práticas Observadas

1. **Separação de responsabilidades**: View ↔ Service ↔ Repository ↔ ORM, cada camada com seu propósito
2. **Injeção de dependência manual**: Sem framework externo, construtores explícitos
3. **Transações gerenciadas**: Pilha de transações aninhadas com rollback-only propagation
4. **Async/await manual**: `TTask` + `TThread.Queue` para UI responsiva
5. **Lock otimista + pessimista**: Combinação para integridade concorrente
6. **Criptografia transparente**: Service layer aplica sem impacto na View
7. **Migrações versionadas**: Scripts SQL ordenados, executados automaticamente
8. **Testes com mocks**: Isolamento total da camada de dados
9. **Layout DFM-only**: Menu principal sem código de posicionamento em runtime
10. **Constantes centralizadas**: Cores, dimensões e índices em `uConstantes.pas`
11. **Wrapper panels para accordion**: Subitens do menu lateral agrupados em containers físicos, eliminando risco de desalinhamento entre categorias
12. **Sem SQL mágico**: Consultas sempre parametrizadas (`:PARAM`) via FireDAC, sem concatenação de strings
13. **Transações aninhadas**: Pilha de transações com commit apenas na raiz e rollback-only propagation

---

### 14.5 Clean Code

**Métodos pequenos e coesos:** Cada método faz exatamente uma coisa. Exemplo: `TServicoNegociacao.Aprovar` chama `ValidarStatus`, `ValidarCredito`, `AlterarStatus` — métodos nomeados que descrevem o que fazem, com no máximo 15-20 linhas cada.

**Retornos antecipados (early return):** Em vez de aninhar `if` profundos, validações são feitas no início do método e retornam/abortam imediatamente:

```pascal
procedure TfrmEditorNegociacao.Salvar;
begin
  if FListaItens.Count = 0 then
    raise Exception.Create('Adicione pelo menos um item');

  if FServico.ValidarCredito(FNegociacao) then
    Exit;  // ← early return: crédito excedido, não salva

  // continua o fluxo normal de salvamento...
end;
```

**Nomes expressivos (self-documenting code):**
- `BuscarPorId` em vez de `GetRecord`
- `ValidarCredito` em vez de `Check`
- `CalcularValorTotal` em vez de `Calc`
- Constantes nomeadas em vez de números mágicos: `COR_FUNDO_SIDEBAR = 3877150`

**DRY (Don't Repeat Yourself):** Lógica repetida é extraída para métodos privados no service ou para classes auxiliares:
- `TCriptografia.Criptografar` / `Descriptografar` — único ponto de criptografia
- `TValidacao.ValidarCpfCnpj` — única validação de documento
- `TRepositorioBase<T>.Salvar` — INSERT/UPDATE automático sem duplicar SQL

**Sem efeitos colaterais ocultos:** Métodos não modificam estado global nem parâmetros de entrada. Exceções são explicitamente documentadas na interface.

**Formatação consistente:**
- Indentação de 2 espaços
- `begin` na mesma linha da declaração (`procedure X; begin`)
- Espaço antes e depois de operadores binários
- `then` e `else` na mesma linha do `if` quando o corpo é curto
- `;` no final de cada statement

### 14.6 SOLID

| Princípio | Como é aplicado |
|---|---|
| **SRP** — Single Responsibility Principle | Cada classe tem uma responsabilidade única: `TRepositorioProdutor` só acessa dados de produtor; `TServicoNegociacao` só contém regras de negócio de negociação; `TfrmEditorProdutor` só cuida da UI de edição de produtor. Nenhuma classe mistura UI + regras + dados. |
| **OCP** — Open/Closed Principle | `TRepositorioBase<T>` é aberto para extensão (herdeiros adicionam métodos específicos) e fechado para modificação (CRUD base não precisa ser alterado). `TfrmListagemBase` define o template; herdeiros estendem sem modificar a base. |
| **LSP** — Liskov Substitution Principle | Repositórios concretos (`TRepositorioProdutor`) podem substituir a interface base (`IRepositorioBase<TProdutor>`) sem alterar o comportamento esperado. Mocks em testes implementam a mesma interface. |
| **ISP** — Interface Segregation Principle | Interfaces pequenas e focadas: `IRepositorioProdutor` estende `IRepositorioBase<TProdutor>` e adiciona apenas métodos relevantes a produtor. Nenhuma interface forçada a implementar métodos que não usa. |
| **DIP** — Dependency Inversion Principle | Módulos de alto nível (`TServicoNegociacao`) dependem de abstrações (`IRepositorioNegociacao`, `ITransacaoGerenciada`), não de implementações concretas. A injeção é feita via construtor em vez de criar dependências internamente. |

```pascal
// DIP na prática: TServicoNegociacao recebe interfaces no construtor,
// nunca instancia TRepositorioNegociacao diretamente.
constructor TServicoNegociacao.Create(
  ARepositorio: IRepositorioNegociacao;
  ATransacao: ITransacaoGerenciada
);
begin
  FRepositorio := ARepositorio;     // abstração, não concreto
  FTransacao := ATransacao;          // abstração, não concreto
end;
```

### 14.7 Funções Anônimas (Anonymous Methods)

O sistema utiliza funções anônimas (closures / `reference to`) em três contextos principais:

**Estratégia de Desconto (Strategy Pattern):**

```pascal
type
  TEstrategiaDesconto = reference to function(
    const AItem: TItemNegociacao;
    const AIndice: Integer
  ): Currency;
```

Usada em `TServicoNegociacao.CalcularDesconto` para aplicar diferentes regras de desconto sem modificar a classe:

```pascal
// Desconto percentual fixo de 5%
FServico.CalcularDesconto(FNegociacao,
  function(const AItem: TItemNegociacao; const AIndice: Integer): Currency
  begin
    Result := AItem.ValorTotal * 0.05;
  end);

// Desconto progressivo: R$ 0,50 por item
FServico.CalcularDesconto(FNegociacao,
  function(const AItem: TItemNegociacao; const AIndice: Integer): Currency
  begin
    Result := (AIndice + 1) * 0.5;
  end);
```

**Callbacks de UI assíncrona (`TTask` + `TThread.Queue`):**

```pascal
TTask.Run(
  procedure   // ← anonymous function executada em ThreadPool
  begin
    FDados := FServico.BuscarTodos;
    TThread.Queue(nil,
      procedure   // ← anonymous function executada na thread principal
      begin
        PreencherGrid(FDados);
      end);
  end);
```

**Iteração com callback (`ParaCada`):**

```pascal
TRepositorioBase<T>.ParaCada(
  procedure(const AItem: T)
  begin
    AItem.Validar;
  end);
```

**Vantagens observadas:**
- Elimina a necessidade de declarar classes separadas para estratégias simples
- Mantém o código da estratégia próximo ao ponto de uso
- Captura variáveis do escopo pai (closure) sem necessidade de campos auxiliares
- Reduz a quantidade de units e classes no projeto

## 15. Estrutura de Arquivos

```
ControleNegociacao/
├── .gitignore
├── README.md
│
├── src/
│   ├── ControleNegociacao.dpr
│   ├── ControleNegociacao.dproj
│   ├── ControleNegociacao.res
│   │
│   ├── CompositionRoot.pas
│   ├── uAtributosORM.pas
│   ├── uConstantes.pas
│   ├── uCriptografia.pas
│   ├── uGeradorConsulta.pas
│   ├── uListagemHelper.pas
│   ├── uMapeador.pas
│   ├── uValidacao.pas
│   │
│   ├── Infra/
│   │   └── Infra.Connection.pas
│   │
│   ├── Migration/
│   │   └── Servico.Migracao.pas
│   │
│   ├── Model/
│   │   ├── Model.Distribuidor.pas
│   │   ├── Model.ItemNegociacao.pas
│   │   ├── Model.Negociacao.pas
│   │   ├── Model.Produto.pas
│   │   └── Model.Produtor.pas
│   │
│   ├── Repository/
│   │   ├── Repository.Base.pas
│   │   ├── Repository.Distribuidor.pas
│   │   ├── Repository.Interfaces.pas
│   │   ├── Repository.Negociacao.pas
│   │   ├── Repository.Produto.pas
│   │   └── Repository.Produtor.pas
│   │
│   ├── Service/
│   │   ├── Service.Distribuidor.pas
│   │   ├── Service.Negociacao.pas
│   │   ├── Service.Produtor.pas
│   │   └── Service.RelatorioNegociacao.pas
│   │
│   ├── View/
│   │   ├── frm.Main.pas / .dfm
│   │   ├── frm.Splash.pas / .dfm
│   │   ├── frm.ListagemBase.pas
│   │   ├── frm.Produtor.pas / .dfm
│   │   ├── frm.EditorProdutor.pas / .dfm
│   │   ├── frm.Distribuidor.pas / .dfm
│   │   ├── frm.EditorDistribuidor.pas / .dfm
│   │   ├── frm.Produto.pas / .dfm
│   │   ├── frm.EditorProduto.pas / .dfm
│   │   ├── frm.Negociacao.pas / .dfm
│   │   ├── frm.EditorNegociacao.pas / .dfm
│   │   ├── frm.ManutencaoNegociacao.pas / .dfm
│   │   └── frm.ConsultaNegociacao.pas / .dfm
│   │
│   ├── migracoes/
│   │   ├── 001_criar_produtor_distribuidor_produto.sql
│   │   ├── 002_criar_limite_credito.sql
│   │   ├── 003_criar_negociacao.sql
│   │   ├── 004_criar_item_negociacao.sql
│   │   └── 005_criar_sp_saldo_credito.sql
│   │
│   ├── Tests/
│   │   ├── TesteControleNegociacao.dpr
│   │   ├── Test.Model.ItemNegociacao.pas
│   │   ├── Test.Model.Negociacao.pas
│   │   ├── Test.Service.Negociacao.pas
│   │   ├── Test.Service.Produtor.pas
│   │   ├── Test.uConstantes.pas
│   │   ├── Test.uCriptografia.pas
│   │   ├── Test.uListagemHelper.pas
│   │   └── Mocks/
│   │       ├── Mock.Conexao.pas
│   │       ├── Mock.RepositorioNegociacao.pas
│   │       ├── Mock.RepositorioProdutor.pas
│   │       └── Mock.ServicoProdutor.pas
│   │
│   └── fbclient.dll
│
├── bin/
├── data/
│   └── NEGOCIACAO.FDB
│
└── docs/
    └── documentacao_completa.md  ← este arquivo
```
