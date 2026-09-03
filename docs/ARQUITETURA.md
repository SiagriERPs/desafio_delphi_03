# Arquitetura e Decisões Técnicas do Projeto

## 1. Visão Geral
Este projeto implementa o desafio técnico da **Aliare** para controle de negociações entre produtores e distribuidores de insumos, com foco em boas práticas de engenharia de software, manutenibilidade e desacoplamento.

A aplicação permite cadastrar produtores, distribuidores e produtos; informar limites de crédito por produtor e distribuidor; cadastrar e alterar negociações; controlar seus status; consultar negociações; e emitir relatório com os dados do contrato.

## 2. Princípios e Padrões Adotados
- **Clean Code**: Nomes expressivos, métodos pequenos e com responsabilidade única, código autoexplicativo.
- **SOLID**:
  - *Single Responsibility Principle (SRP)*: Repositórios cuidam apenas de persistência; Services de regras de negócio; Controllers de fluxo; Views de apresentação.
  - *Open/Closed Principle (OCP)*: Estrutura extensível via interfaces para novas regras ou persistências.
  - *Liskov Substitution Principle (LSP)*: Modelos e contratos de interfaces substituíveis.
  - *Interface Segregation Principle (ISP)*: Interfaces granulares e focadas (`IProdutorRepository`, `INegociacaoRepository`, etc.).
  - *Dependency Inversion Principle (DIP)*: Services e Controllers dependem de abstrações (interfaces), facilitando injeção de dependência e testes unitários.
- **Design Patterns (GoF)**:
  - *Repository Pattern*: Abstração da camada de dados.
  - *Service Layer*: Centralização da lógica de negócios.
  - *Singleton / Factory*: Gerenciamento unificado de conexão de banco de dados (`TDAOConexao`).
  - *State / Status Handler*: Controle das transições de status da Negociação (`Pendente`, `Aprovada`, `Concluir`, `Cancelada`).

## 3. Funcionalidades
As funcionalidades previstas no desafio estão organizadas nas seguintes áreas:

- **Produtor**: cadastro de nome, CPF/CNPJ e limites de crédito específicos para cada distribuidor.
- **Distribuidor**: cadastro de nome e CNPJ.
- **Produto**: cadastro de nome e preço de venda.
- **Negociação**: cadastro e alteração do produtor, distribuidor e itens, com total calculado e status controlado.
- **Status**: uma negociação pode estar `Pendente`, `Aprovada`, `Concluir` ou `Cancelada`. Ao ser gravada, inicia com status `Pendente`; as demais transições são realizadas na manutenção da negociação.
- **Consulta e relatório**: consulta com filtro por produtor ou distribuidor e relatório das negociações filtradas.

O relatório apresenta o nome do produtor, o nome do distribuidor, o código do contrato, a data de cadastro, a data de aprovação, a data de conclusão, a data de cancelamento quando existir e o valor total do contrato.

## 4. Regra de Validação de Limite de Crédito
Conforme a regra de negócio adotada para o projeto:
1. O produtor possui um limite de crédito atribuído especificamente para cada distribuidor (`PRODUTOR_LIMITE`).
2. O crédito utilizado é calculado pelo somatório dos valores das negociações com status **`APROVADA`** ou **`CONCLUIDA`** para o mesmo produtor e distribuidor.
3. Ao cadastrar uma negociação, o sistema apenas grava o registro com status **`PENDENTE`**. A validação definitiva do limite ocorre no momento da aprovação, na tela de alteração de status.
4. Ao aprovar, o sistema soma o saldo comprometido ao valor da negociação pendente. Se `(Saldo Comprometido + Valor da Nova Negociação) > Limite Cadastrado`, a aprovação é bloqueada e o sistema informa os valores envolvidos por meio de `ECreditoInsuficienteException`.
5. Uma negociação **`CONCLUIDA`** continua comprometendo o crédito, pois representa uma negociação aprovada e efetivada. Uma negociação **`CANCELADA`** deixa de comprometer o crédito e libera o limite utilizado.

## 5. Estrutura de Diretórios
A estrutura física do projeto segue a organização definida no desafio para o Delphi e o Firebird:

- `bin/`: Contém todos os binários gerados pelo projeto, incluindo `ControleNegociacoes.exe` e `ControleNegociacoesTests.exe`. Também contém o arquivo `app_config.ini` usado para configurar a conexão em tempo de execução.
- `data/`: Contém o arquivo de banco de dados Firebird `NEGOCIACOES.FDB`.
- `docs/`: Contém a documentação do projeto e os scripts SQL, como `schema.sql`.
- `src/`: Contém o código-fonte, organizado nas camadas `Controller`, `Model`, `DAO`, `View` e `Test`.

## 6. Execução e Compilação
1. A aplicação identifica o diretório do executável via `ParamStr(0)` e procura o arquivo `app_config.ini` dentro da pasta do binário. Caso o arquivo exista, ele sobrescreve os valores padrões da conexão.
2. O banco de dados padrão é localizado em `..\data\NEGOCIACOES.FDB`, ou no caminho informado no arquivo de configuração, mantendo a organização `bin/` e `data/`.
3. Os binários devem ser gerados na pasta `bin/`, e o banco de dados deve estar disponível em `data/`.
4. Para executar os testes unitários automatizados, compile e execute o projeto `ControleNegociacoesTests.dpr`.

O projeto utiliza o Delphi Community Edition, componentes nativos do Delphi e Firebird 2.1, conforme as recomendações do desafio.
