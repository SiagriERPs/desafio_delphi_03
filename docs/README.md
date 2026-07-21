# ControleX

Teste técnico desenvolvido em **Delphi Community Edition** com banco de dados **Firebird 2.1** — controle de negociações entre produtor e distribuidor.

## Banco de dados (`docs/`)

| Arquivo | O que faz |
|---|---|
| `create_database.sql` | Criação das tabelas `PRODUTOR`, `DISTRIBUIDOR`, `PRODUTO`, `LIMITE_CREDITO`, `NEGOCIACAO` e `NEGOCIACAO_ITEM`, generators e triggers de auto incremento |

`data/CONTROLEX_DB` já vem versionado, pronto para uso.

## Delphi (`src/`)

- **`Model`**: entidades puras — `TProdutor`, `TDistribuidor`, `TProduto`, `TLimiteCredito`, `TNegociacao`, `TNegociacaoItem`, `TNegociacaoResumo`, `TStatusNegociacao`.
- **`Common`**: `uConexao` (conexão FireDAC), `uValidadores` (CPF/CNPJ, máscaras), `uNegociacaoExceptions`.
- **`Data`**: interface e implementação FireDAC por entidade (`IProdutorRepository`/`TProdutorRepositoryFireDAC` etc.).
- **`Business`**: `TNegociacaoService` (crédito e status), `TProdutorService`, `TDistribuidorService`, `TProdutoService`.
- **`View`**: `frmMain` (MDI e sidebar), cadastros de Produtor/Distribuidor/Produto, edição e consulta de Negociação, preview de relatório.
- **`Tests`**: projeto DUnitX separado (`ControleXTests.dproj`), repositórios fake testando crédito e transições de status.

## Como rodar

1. Abrir `src/ControleX.dproj` no Delphi e compilar (F9). O executável é gerado em `bin/ControleX.exe`.
2. Abrir `src/Tests/ControleXTests.dproj` no Delphi e compilar/rodar (F9) para os testes unitários.
