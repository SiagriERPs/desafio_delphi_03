# Documentação do Projeto de Testes — Controle de Negociação

## 1. Visão Geral

O projeto de testes utiliza **DUnitX** (instalado via `Tools > GetIt Package Manager`) e está localizado em `src\Tests\`. O executável de teste é `TesteControleNegociacao.exe`, compilado como aplicação de console (`{$APPTYPE CONSOLE}`) para exibir resultados diretamente no terminal (cmd).

### 1.1 Arquitetura

```
src\Tests\
├── TesteControleNegociacao.dpr          # Entry point, registra fixtures e executa
├── TesteControleNegociacao.dproj        # Projeto Delphi (search paths configurados)
├── Test.Model.Negociacao.pas            # Testes da entidade TNegociacao
├── Test.Model.ItemNegociacao.pas        # Testes do modelo TItemNegociacao
├── Test.Service.Negociacao.pas          # Testes do servico de negociacao
├── Test.Service.Produtor.pas            # Testes do servico de produtor
├── Test.uListagemHelper.pas             # Testes do helper de listagem/grid
├── Test.uConstantes.pas                 # Testes das constantes do sistema
├── Test.uCriptografia.pas              # Testes de criptografia AES-256-CBC
└── Mocks\
    ├── Mock.Conexao.pas                 # Mock de ITransacaoGerenciada
    ├── Mock.RepositorioNegociacao.pas   # Mock do repositorio de negociacao
    ├── Mock.RepositorioProdutor.pas     # Mock do repositorio de produtor
    └── Mock.ServicoProdutor.pas         # Mock do servico de produtor
```

### 1.2 Execução

1. Abrir `TesteControleNegociacao.dproj` no Delphi 11
2. `Project > Build All`
3. Executar pelo cmd (ou `F9` no IDE se preferir):
   ```
   cd src\Tests
   TesteControleNegociacao.exe
   ```

O `TDUnitXConsoleLogger` exibe progresso em tempo real. Ao final, o resumo é mostrado e o console pausa com `Pressione ENTER para sair...`.

---

## 2. DPR — Ponto de Entrada (`TesteControleNegociacao.dpr`)

### 2.1 Estrutura

```pascal
program TesteControleNegociacao;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  // ... unidades de teste e mocks ...
```

### 2.2 Registro de Fixtures

Cada fixture é registrada manualmente com `TDUnitX.RegisterTestFixture`:

```pascal
TDUnitX.RegisterTestFixture(TTesteNegociacao);
TDUnitX.RegisterTestFixture(TTesteItemNegociacao);
TDUnitX.RegisterTestFixture(TTesteServicoNegociacao);
TDUnitX.RegisterTestFixture(TTesteServicoProdutor);
TDUnitX.RegisterTestFixture(TTesteListagemAjudante);
TDUnitX.RegisterTestFixture(TTesteConstantes);
TDUnitX.RegisterTestFixture(TTesteCriptografia);
```

### 2.3 Configuração do Runner

```pascal
LRunner := TDUnitX.CreateRunner;
LRunner.UseRTTI := True;           // Descobre testes por RTTI
LRunner.FailsOnNoAsserts := False;  // Nao falha se nao houver asserts
LRunner.AddLogger(TDUnitXConsoleLogger.Create);  // Output no terminal

LResults := LRunner.Execute;
```

### 2.4 Exibição de Resultados

Após a execução, o DPR exibe:

1. **Progresso em tempo real**: provido por `TDUnitXConsoleLogger` (pontos `.` para sucesso, `F` para falha, `E` para erro)
2. **Resumo numérico**: `Total: 65 | Passed: 63 | Failed: 2 | Errors: 0 | Ignored: 0 | AllPassed: False`
3. **Detalhes de falhas** (se houver): nome da fixture, nome do teste e mensagem de erro
4. **Pausa** com `ReadLn` para que o usuário leia o resultado antes do fechamento

---

## 3. Fixtures e Cobertura

### 3.1 Tabela Resumo

| Fixture | Arquivo | Qtd Testes | Categoria | O que cobre |
|---|---|---|---|---|
| `TTesteNegociacao` | `Test.Model.Negociacao.pas` | 16 | Modelo (entidade) | Criação, status inicial, recálculo de ValorTotal, conversões Status ↔ Char ↔ Rótulo |
| `TTesteItemNegociacao` | `Test.Model.ItemNegociacao.pas` | 4 | Modelo (entidade) | Método `Calcular` com quantidade zero, preço zero, valores positivos, valores decimais |
| `TTesteServicoNegociacao` | `Test.Service.Negociacao.pas` | 20 | Serviço (regras de negócio) | Salvar (válido, sem itens, status inválido, crédito insuficiente), Aprovar (válido, inexistente, cancelado, crédito insuficiente), Concluir (válido, pendente), Cancelar (pendente, aprovado, concluído), Excluir (pendente, concluído), ObterTotalAprovado, Descontos (percentual, por item, progressivo, closure) |
| `TTesteServicoProdutor` | `Test.Service.Produtor.pas` | 7 | Serviço (regras de negócio) | Salvar (novo, chama repositório, CPF/CNPJ criptografado), BuscarPorId (decifra CPF/CNPJ), BuscarTodos (decifra CPF/CNPJ), BuscarPorCpfCnpj, Excluir |
| `TTesteListagemAjudante` | `Test.uListagemHelper.pas` | 8 | Utilitário (listagem) | `FiltrarIndices` (vazio, sem filtro, com filtro, sem match, ordem crescente), `ParaCadaLinha` (todas as linhas, interrompe com false, captura de variável externa) |
| `TTesteConstantes` | `Test.uConstantes.pas` | 1 | Constantes | `COL_ID = 0` (primeira coluna do grid) |
| `TTesteCriptografia` | `Test.uCriptografia.pas` | 7 | Utilitário (criptografia) | Roundtrip, string vazia, caracteres especiais, acentos UTF-8, cifrado ≠ original, consistência (IV fixo), entrada vazia não cifra |
| **Total** | | **65** | | |

### 3.2 Detalhamento por Fixture

---

#### 3.2.1 `TTesteNegociacao` (16 testes)

**Arquivo**: `Test.Model.Negociacao.pas`

Testa a entidade `TNegociacao` e as funções auxiliares de status.

| # | Método | O que verifica |
|---|---|---|
| 1 | `TesteCriarNegociacaoIniciaPendente` | Status inicial = `stPendente`, lista de itens criada e vazia |
| 2 | `TesteRecalcularValorTotalComItensVazios` | `ValorTotal` = 0 quando não há itens |
| 3 | `TesteRecalcularValorTotalComItens` | `ValorTotal` = 2×50 + 3×30 = 190 |
| 4 | `TesteParaCaracterePendente` | `StatusParaCaractere(stPendente)` = `'P'` |
| 5 | `TesteParaCaractereAprovada` | `StatusParaCaractere(stAprovada)` = `'A'` |
| 6 | `TesteParaCaractereConcluida` | `StatusParaCaractere(stConcluida)` = `'C'` |
| 7 | `TesteParaCaractereCancelada` | `StatusParaCaractere(stCancelada)` = `'X'` |
| 8 | `TesteParaRotuloPendente` | `StatusParaRotulo(stPendente)` = `'Pendente'` |
| 9 | `TesteParaRotuloAprovada` | `StatusParaRotulo(stAprovada)` = `'Aprovada'` |
| 10 | `TesteParaRotuloConcluida` | `StatusParaRotulo(stConcluida)` = `'Concluida'` |
| 11 | `TesteParaRotuloCancelada` | `StatusParaRotulo(stCancelada)` = `'Cancelada'` |
| 12 | `TesteDeCaractereP` | `StatusDeCaractere('P')` = `stPendente` |
| 13 | `TesteDeCaractereA` | `StatusDeCaractere('A')` = `stAprovada` |
| 14 | `TesteDeCaractereC` | `StatusDeCaractere('C')` = `stConcluida` |
| 15 | `TesteDeCaractereX` | `StatusDeCaractere('X')` = `stCancelada` |
| 16 | `TesteDeCaractereInvalidoRetornaPendente` | `StatusDeCaractere('Z')` = `stPendente` (fallback) |

**Padrão**: Todos os testes criam a entidade manualmente, executam a operação e verificam com `Assert.AreEqual`. Entidades são liberadas com `try..finally..Free`.

---

#### 3.2.2 `TTesteItemNegociacao` (4 testes)

**Arquivo**: `Test.Model.ItemNegociacao.pas`

Testa o método `Calcular` de `TItemNegociacao`.

| # | Método | O que verifica |
|---|---|---|
| 1 | `TesteCalcularQuantidadeZero` | Qtd=0, Preço=100 → ValorTotal=0 |
| 2 | `TesteCalcularPrecoZero` | Qtd=10, Preço=0 → ValorTotal=0 |
| 3 | `TesteCalcularValoresPositivos` | Qtd=5, Preço=20 → ValorTotal=100 |
| 4 | `TesteCalcularValoresDecimais` | Qtd=2.5, Preço=10.50 → ValorTotal=26.25 |

**Fórmula testada**: `ValorTotal = Quantidade * PrecoUnitario`

---

#### 3.2.3 `TTesteServicoNegociacao` (20 testes)

**Arquivo**: `Test.Service.Negociacao.pas`

**Setup**:

```pascal
procedure TTesteServicoNegociacao.Setup;
begin
  FMockRepNegociacao := TMockRepositorioNegociacao.Create;
  FMockServicoProdutor := TMockServicoProdutor.Create(1000); // saldo padrao = 1000
  FServico := TServicoNegociacao.Create(
    FMockRepNegociacao, FMockServicoProdutor, TMockTransacao.Create);
end;
```

**Helper `CriarNegociacaoValida`**:

```pascal
function CriarNegociacaoValida: TNegociacao;
begin
  Result := TNegociacao.Create;
  Result.CodigoProdutor := 1;
  Result.CodigoDistribuidor := 1;
  Result.Itens.Add(CriarItem(2, 50));  // 2 * 50 = 100
  Result.Itens.Add(CriarItem(3, 30));  // 3 * 30 = 90
  Result.RecalcularValorTotal;        // Result = 190
end;
```

##### Testes de Salvar

| # | Método | Setup | Assert |
|---|---|---|---|
| 1 | `TesteSalvarNovaNegociacaoValida` | Negociação válida | `ChamadasSalvar=1`, Status=`stPendente`, `DataCadastro>0`, `ValorTotal=190` |
| 2 | `TesteSalvarSemItensDisparaExcecao` | Negociação sem itens | `WillRaise(EArgumentException)` |
| 3 | `TesteSalvarNegociacaoEditadaComStatusNaoPendenteDisparaExcecao` | ID=5, Status=`stAprovada` | `WillRaise(ETransicaoStatusInvalida)` |
| 4 | `TesteSalvarNegociacaoCreditoInsuficienteDisparaExcecao` | Saldo=50, Valor=190 | `WillRaise(ELimiteCreditoExcedido)` |

##### Testes de Aprovar

| # | Método | Setup | Assert |
|---|---|---|---|
| 5 | `TesteAprovarNegociacaoValida` | ID=10, Pendente, saldo=1000 | `ChamadasAlterarStatus=1`, `UltimoStatusAlterado=stAprovada` |
| 6 | `TesteAprovarNegociacaoInexistenteDisparaExcecao` | ID=999 (não existe) | `WillRaise(EArgumentException)` |
| 7 | `TesteAprovarNegociacaoCanceladaDisparaExcecao` | ID=20, Cancelada | `WillRaise(ETransicaoStatusInvalida)` |
| 8 | `TesteAprovarNegociacaoCreditoInsuficienteDisparaExcecao` | ID=30, Valor=190, saldo=50 | `WillRaise(ELimiteCreditoExcedido)` |

**Importante**: O teste 8 falhou durante o desenvolvimento porque `CriarNegociacaoValida` não chamava `RecalcularValorTotal`, fazendo com que `ValorTotal` ficasse 0 e a validação `190 > 50` nunca fosse verdadeira. A correção foi adicionar `Result.RecalcularValorTotal` no helper.

##### Testes de Concluir

| # | Método | Setup | Assert |
|---|---|---|---|
| 9 | `TesteConcluirNegociacaoValida` | ID=40, Aprovada | `UltimoStatusAlterado=stConcluida` |
| 10 | `TesteConcluirNegociacaoPendenteDisparaExcecao` | ID=50, Pendente | `WillRaise(ETransicaoStatusInvalida)` |

##### Testes de Cancelar

| # | Método | Setup | Assert |
|---|---|---|---|
| 11 | `TesteCancelarNegociacaoPendente` | ID=60, Pendente | `UltimoStatusAlterado=stCancelada` |
| 12 | `TesteCancelarNegociacaoAprovada` | ID=70, Aprovada | `WillRaise(ETransicaoStatusInvalida)` |
| 13 | `TesteCancelarNegociacaoConcluidaDisparaExcecao` | ID=80, Concluída | `WillRaise(ETransicaoStatusInvalida)` |

##### Testes de Excluir

| # | Método | Setup | Assert |
|---|---|---|---|
| 14 | `TesteExcluirNegociacaoPendente` | ID=90, Pendente | `ChamadasExcluir=1`, `BuscarPorId(90)=nil` |
| 15 | `TesteExcluirNegociacaoConcluidaDisparaExcecao` | ID=95, Concluída | `WillRaise(EArgumentException)`, ainda existe na lista |

##### Teste de ObterTotalAprovado

| # | Método | Setup | Assert |
|---|---|---|---|
| 16 | `TesteObterTotalAprovadoIncluiAprovadaEConcluida` | ID=1 (Aprovada=190), ID=2 (Concluída=190), ID=3 (Pendente=190) | `ObterTotalAprovadoProdutor(1,1)` = 380 |

**Importante**: Este teste depende de `ValorTotal` estar preenchido no mock. O mesmo bug do `RecalcularValorTotal` afetava este teste.

##### Testes de Desconto (Anonymous Methods)

Testam o método `CalcularDesconto` que recebe uma `TEstrategiaDesconto` (function reference).

| # | Método | Estratégia | Assert |
|---|---|---|---|
| 17 | `TesteDescontoPercentualFixo` | `ValorTotal * 0.10` | 10% de 1000 = 100 |
| 18 | `TesteDescontoValorFixoPorItem` | `QuantidadeItens * 5` | 8 × R$5 = R$40 |
| 19 | `TesteDescontoProgressivoPorTotal` | 5% ≤500, 10% >500 | 1000→100 (10%), 300→15 (5%) |
| 20 | `TesteDescontoComCapturaDeVariavel` | `ValorTotal * (percentual/100)` | 7.5% de 2000 = 150 (closure) |

**Nota**: Os testes de desconto usam `CriarServicoParaDesconto` que instancia um serviço com mocks frescos (não reutiliza o `FServico` do setup).

---

#### 3.2.4 `TTesteServicoProdutor` (7 testes)

**Arquivo**: `Test.Service.Produtor.pas`

**Setup**:

```pascal
procedure TTesteServicoProdutor.Setup;
begin
  FMockRepProdutor := TMockRepositorioProdutor.Create;
  FMockRepNegociacao := TMockRepositorioNegociacao.Create;
  FServico := TServicoProdutor.Create(FMockRepProdutor, FMockRepNegociacao, TMockTransacao.Create);
end;
```

| # | Método | O que verifica |
|---|---|---|
| 1 | `TesteSalvarNovoProdutor` | ID > 0 após salvar |
| 2 | `TesteSalvarChamaRepositorio` | `ChamadasSalvar` = 1 |
| 3 | `TesteSalvarCpfCnpjCriptografado` | CPF/CNPJ no repositório está cifrado (diferente do original) |
| 4 | `TesteBuscarPorIdDecifraCpfCnpj` | CPF/CNPJ retornado por `BuscarPorId` está decifrado |
| 5 | `TesteBuscarTodosDecifraCpfCnpj` | CPF/CNPJ em `BuscarTodos` está decifrado |
| 6 | `TesteBuscarPorCpfCnpj` | Busca por CPF/CNPJ encontra o produtor correto |
| 7 | `TesteExcluir` | Produtor excluído não é encontrado |

**Criptografia**: O serviço cifra o CPF/CNPJ ao salvar (`TCriptografia.Criptografar`) e decifra ao buscar (`TCriptografia.Descriptografar`). Os testes 3-5 validam esse roundtrip.

---

#### 3.2.5 `TTesteListagemAjudante` (8 testes)

**Arquivo**: `Test.uListagemHelper.pas`

Testa os métodos estáticos de `TListagemAjudante`.

##### FiltrarIndices (5 testes)

`FiltrarIndices(ATotalLinhas: Integer; AFiltro: string; ACriterio: TPredicate<Integer>): TArray<Integer>`

| # | Método | Parâmetros | Assert |
|---|---|---|---|
| 1 | `TesteFiltrarIndicesVazio` | 0 linhas, `True` | Array vazio |
| 2 | `TesteFiltrarIndicesSemFiltroRetornaTodos` | 5 linhas, `True` | `[0,1,2,3,4]` |
| 3 | `TesteFiltrarIndicesComFiltro` | 10 linhas, `I mod 2 = 0` | `[0,2,4,6,8]` (5 pares) |
| 4 | `TesteFiltrarIndicesSemMatch` | 5 linhas, `False` | Array vazio |
| 5 | `TesteFiltrarIndicesOrdemCrescente` | 10 linhas, `I >= 7` | `[7,8,9]` (ordenado) |

##### ParaCadaLinha (3 testes)

`ParaCadaLinha(AGrid: TStringGrid; AAcao: TFuncaoLinha: Boolean)`

| # | Método | Setup | Assert |
|---|---|---|---|
| 6 | `TesteParaCadaLinhaProcessaTodasAsLinhas` | Grid 5 linhas, sempre `True` | Contador = 5 |
| 7 | `TesteParaCadaLinhaInterrompeComFalse` | Grid 10 linhas, `False` após 3 | Contador = 3 |
| 8 | `TesteParaCadaLinhaCapturaVariavelExterna` | Grid 4 linhas, soma índices | Soma = 1+2+3+4 = 10 (closure) |

**Helper**: `CriarGridComLinhas` cria um `TStringGrid` com `RowCount = N+1` (linha 0 = cabeçalho), células da coluna 0 com números e coluna 1 com "Item N".

---

#### 3.2.6 `TTesteConstantes` (1 teste)

**Arquivo**: `Test.uConstantes.pas`

| # | Método | Assert |
|---|---|---|
| 1 | `TesteCOL_ID_Zero` | `COL_ID = 0` (primeira coluna do grid) |

**Nota**: Os testes de cores e dimensões foram removidos por serem tautológicos (comparações com constantes conhecidas em tempo de compilação geravam W1022). Apenas o teste de `COL_ID` permanece por verificar uma convenção importante.

---

#### 3.2.7 `TTesteCriptografia` (7 testes)

**Arquivo**: `Test.uCriptografia.pas`

Testa a classe `TCriptografia` que implementa AES-256-CBC com chave fixa de 32 bytes.

| # | Método | O que verifica |
|---|---|---|
| 1 | `TesteCriptografarDescriptografar` | Roundtrip: `Decript(Cript("123.456.789-00"))` = `"123.456.789-00"` |
| 2 | `TesteStringVazia` | String vazia permanece vazia após roundtrip |
| 3 | `TesteCaracteresEspeciais` | `!@#$%&*()_+-=[]{}|;:,.<>?/` preservado |
| 4 | `TesteAcentos` | `"São João da Barra - CPF: 123.456.789-00"` preservado (UTF-8) |
| 5 | `TesteValorCifradoDiferenteDoOriginal` | Cifrado ≠ original |
| 6 | `TesteConsistencia` | Mesma entrada → mesmo ciphertext (IV fixo), ambos decifram corretamente |
| 7 | `TesteEntradaVaziaNaoCifra` | `Criptografar('')` = `''`, `Descriptografar('')` = `''` |

---

## 4. Mocks

### 4.1 `TMockTransacao` — `Mock.Conexao.pas`

Implementa `ITransacaoGerenciada` com operações no-op:

```pascal
TMockTransacao = class(TInterfacedObject, ITransacaoGerenciada)
  procedure Iniciar;   // no-op
  procedure Confirmar;  // no-op
  procedure Reverter;   // no-op
end;
```

Usado em todos os testes de serviço para injetar uma transação que não afeta o banco de dados real.

### 4.2 `TMockRepositorioNegociacao` — `Mock.RepositorioNegociacao.pas`

Implementa `IRepositorioNegociacao` com lista em memória (`TObjectList<TNegociacao>`).

**Características**:

- `AdicionarNegociacao`: clona a negociação (evita double-free)
- `Salvar`: incrementa contador; se ID=0, gera ID sequencial
- `Excluir`: valida se status = Concluída antes de remover
- `AlterarStatus`: altera o status e preenche data correspondente
- `ObterTotalAprovadoProdutor`: soma `ValorTotal` de stAprovada + stConcluída

**Contadores**:
- `ChamadasSalvar`, `ChamadasExcluir`, `ChamadasAlterarStatus`, `ChamadasObterTotal`
- `UltimoStatusAlterado`

### 4.3 `TMockRepositorioProdutor` — `Mock.RepositorioProdutor.pas`

Implementa `IRepositorioProdutor` com lista em memória.

**Características**:

- `AdicionarProdutor`: clona o produtor com seus limites
- `Salvar`: gera ID, permite atualização
- `ObterLimite`: retorna `FLimite` configurável via `ConfigurarLimite`
- `BuscarPorCpfCnpj`: busca linear

### 4.4 `TMockServicoProdutor` — `Mock.ServicoProdutor.pas`

Implementa `IServicoProdutor` para uso nos testes de `TServicoNegociacao`.

**Características**:

- `FSaldoDisponivel`: configurável via construtor ou `ConfigurarSaldo`
- `CalcularSaldoDisponivel`: retorna `FSaldoDisponivel`
- `ObterLimite`: retorna `FSaldoDisponivel`
- Demais métodos (`BuscarPorId`, `Salvar`, etc.) retornam nil ou no-op

**Uso típico**:

```pascal
FMockServicoProdutor.ConfigurarSaldo(50); // simula saldo baixo
```

---

## 5. Padrões de Teste

### 5.1 Setup/TearDown

Cada fixture usa atributos `[Setup]` e `[TearDown]`:

```pascal
[Setup]
procedure Setup;
[TearDown]
procedure TearDown;
```

No `Setup` os mocks são criados e o serviço sob teste é instanciado com as dependências injetadas. No `TearDown` as referências são liberadas.

### 5.2 Gerenciamento de Memória

Entidades criadas manualmente são sempre liberadas:

```pascal
var LNeg := TNegociacao.Create;
try
  // ... asserts ...
finally
  LNeg.Free;
end;
```

Os mocks gerenciam a memória das listas internas via `TObjectList<T>.Create(True)` (OwnsObjects).

### 5.3 Teste de Exceções

Usa-se `Assert.WillRaise<T>` com anonymous methods:

```pascal
Assert.WillRaise(
  procedure
  begin
    FServico.Aprovar(999);
  end,
  EArgumentException,
  'Aprovar negociacao inexistente deve disparar EArgumentException'
);
```

### 5.4 Contadores de Chamada

Os mocks expõem contadores públicos para verificar interações:

```pascal
Assert.AreEqual(1, FMockRepNegociacao.ChamadasSalvar);
Assert.AreEqual(stAprovada, FMockRepNegociacao.UltimoStatusAlterado);
```

---

## 6. Histórico de Correções em Testes

### 6.1 Bug: `ValorTotal = 0` em Testes de Negociação

**Sintoma**: 2 testes falhando:
- `TesteAprovarNegociacaoCreditoInsuficienteDisparaExcecao` — "Method did not throw any exceptions"
- `TesteObterTotalAprovadoIncluiAprovadaEConcluida` — "Expected 380 but got 0"

**Causa**: A função `CriarNegociacaoValida` adicionava itens mas não chamava `RecalcularValorTotal`, deixando `ValorTotal = 0` no clone armazenado no mock.

**Correção**: Adicionado `Result.RecalcularValorTotal` no final de `CriarNegociacaoValida` (`Test.Service.Negociacao.pas:119`).

### 6.2 W1022: Comparações Tautológicas

**Sintoma**: 7 warnings W1022 "Comparison always evaluates to True" em `Test.uConstantes.pas`.

**Causa**: `Assert.IsTrue(COR_CABECALHO <> 0)` onde `COR_CABECALHO` é uma constante não-zero conhecida em tempo de compilação.

**Correção**: Removidos os testes `TesteCoresDefinidas` e `TesteConstantesTamanho`. Mantido apenas `TesteCOL_ID_Zero` que verifica uma convenção (`COL_ID = 0`).

### 6.3 Output no Terminal vs IDE

**Sintoma**: Resultados dos testes só apareciam no Event Log do IDE via `OutputDebugString`.

**Correção**: Substituído `OutputDebugString` por `WriteLn` no DPR e adicionado `TDUnitXConsoleLogger` ao runner. O executável agora é um aplicativo de console que exibe tudo no cmd.

---

## 7. Configuração do Projeto

### 7.1 Search Paths

Configurados no `.dproj` via `DCC_UnitSearchPath`:

```
..\Model;..\Service;..\Repository;..\;..\View;..\Infra
```

### 7.2 Compilação

A edição Community não suporta compilação por linha de comando (`dcc32.exe`). Compilar pelo IDE:

1. Abrir `TesteControleNegociacao.dproj`
2. `Project > Build All` (ou `Shift+Ctrl+F9`)
3. Executar o `.exe` gerado em `src\Tests\`

---

## 8. Boas Práticas Aplicadas

1. **Isolamento total**: Nenhum teste acessa banco de dados real; todos usam mocks
2. **Injeção de dependência**: Serviços recebem repositórios e transações por construtor
3. **Nomenclatura descritiva**: `TesteAprovarNegociacaoCreditoInsuficienteDisparaExcecao`
4. **Mensagens em Assert**: Cada assert inclui descrição do que está verificando
5. **One assert per concept**: Cada teste foca em um cenário específico
6. **Gerenciamento de recursos**: `try..finally` para liberar objetos criados manualmente
7. **Mocks com contadores**: Facilitam verificação de interações sem framework de mocking
8. **Clone em AdicionarNegociacao**: Evita que o teste perca o objeto original para o mock
9. **Testes de exceção**: Usam anonymous methods com `Assert.WillRaise`
10. **Setup/TearDown**: Garantem estado limpo entre testes

---

## 9. Possíveis Melhorias Futuras

1. **Framework de Mocking**: Adotar DelphiMock ou similar para reduzir código boilerplate
2. **Data-Driven Tests**: Parametrizar testes de desconto com múltiplos valores
3. **Testes de Integração**: Adicionar fixture que testa contra Firebird real (opcional)
4. **Cobertura**: Adicionar testes para:
   - Cenários de concorrência (lock otimista/pessimista)
   - Filtro por data em `BuscarPorFiltro`
   - Mudança de limite de crédito
   - Relatório de negociação
5. **CI/CD**: Configurar Jenkins/GitHub Actions com Delphi (via cmd com licença Enterprise)
6. **Relatório de Cobertura**: Integrar ferramenta de code coverage
