unit repository.interfaces;

interface

uses
  System.Generics.Collections,
  model.distribuidor, model.produto, model.produtor, model.produtorlimite,
  model.negociacao, model.enums;

type
  IDistribuidorRepository = interface
    ['{88DCB13A-32F9-41C2-9BC4-722BE72A70F1}']
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TDistribuidor;
    function ObterPorCNPJ(const ACNPJ: string): TDistribuidor;
    function ListarTodos: TObjectList<TDistribuidor>;
  end;

  IProdutoRepository = interface
    ['{3F2E496A-4A42-4A73-A3B9-21E19C5B2BD3}']
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProduto;
    function ListarTodos: TObjectList<TProduto>;
  end;

  IProdutorRepository = interface
    ['{16F54D86-B94B-4E38-B5AC-34661870A4D5}']
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer; const ACarregarLimites: Boolean = True): TProdutor;
    function ObterPorDocumento(const ADocumento: string): TProdutor;
    function ListarTodos: TObjectList<TProdutor>;

    procedure CarregarLimites(AProdutor: TProdutor);
    procedure SalvarLimites(AProdutor: TProdutor);
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Currency;
    procedure DefinirLimite(const AIDProdutor, AIDDistribuidor: Integer; const ALimite: Currency);
    procedure ExcluirLimite(const AIDLimite: Integer);
  end;

type
  TDashboardTotais = record
    TotalNegociacoes: Integer;
    TotalPendentes: Integer;
    TotalAprovadas: Integer;
    TotalConcluidas: Integer;
    TotalCanceladas: Integer;
    VolumeFinanceiro: Currency;
  end;

  INegociacaoRepository = interface
    ['{C35C58C3-28D8-468B-9321-4E1492BFACF1}']
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TNegociacao;
    procedure CarregarItens(ANegociacao: TNegociacao);
    procedure AtualizarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
    function ObterTotalAprovado(const AIDProdutor, AIDDistribuidor: Integer; const AIDDesconsiderar: Integer = 0): Currency;
    function Consultar(const AIDProdutor: Integer = 0;
                       const AIDDistribuidor: Integer = 0;
                       const AStatus: string = ''): TObjectList<TNegociacao>;
    function ObterTotaisDashboard: TDashboardTotais;
    function ListarRecentes(const ALimite: Integer = 10): TObjectList<TNegociacao>;
  end;

implementation

end.
