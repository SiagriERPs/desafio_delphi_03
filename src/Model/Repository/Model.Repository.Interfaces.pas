unit Model.Repository.Interfaces;

interface

uses
  System.Generics.Collections,
  Data.DB,
  Model.Entidade.Produtor,
  Model.Entidade.Distribuidor,
  Model.Entidade.Produto,
  Model.Entidade.Negociacao,
  Model.Entidade.ProdutorLimite;

type
  IProdutorRepository = interface
    ['{B9898522-8703-46BE-949B-05FF7D0DFAC1}']
    function Inserir(AProdutor: TProdutor): Integer;
    procedure Atualizar(AProdutor: TProdutor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProdutor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProdutor>;
    procedure GravarLimites(const AIDProdutor: Integer; ALimites: TObjectList<TProdutorLimite>);
    function ObterLimites(const AIDProdutor: Integer): TObjectList<TProdutorLimite>;
    function ObterLimite(const AIDProdutor, AIDDistribuidor: Integer): Double;
  end;

  IDistribuidorRepository = interface
    ['{D746DE04-4860-449D-9477-74270420E4BA}']
    function Inserir(ADistribuidor: TDistribuidor): Integer;
    procedure Atualizar(ADistribuidor: TDistribuidor);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TDistribuidor;
    function Listar(const AFiltroNome: string = ''): TObjectList<TDistribuidor>;
  end;

  IProdutoRepository = interface
    ['{33B76EF0-A86C-4589-9A33-FD39589CD731}']
    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(const AID: Integer);
    function ObterPorId(const AID: Integer): TProduto;
    function Listar(const AFiltroNome: string = ''): TObjectList<TProduto>;
  end;

  INegociacaoRepository = interface
    ['{EE6C09C0-C272-4B6A-8A46-C9F32185EE15}']
    function Inserir(ANegociacao: TNegociacao): Integer;
    procedure Atualizar(ANegociacao: TNegociacao);
    procedure AlterarStatus(const AID: Integer; const AStatus: TStatusNegociacao; const AData: TDateTime);
    function ObterPorId(const AID: Integer): TNegociacao;
    function ObterTotalComprometido(const AIDProdutor, AIDDistribuidor: Integer; const AExcluirIdNegociacao: Integer = 0): Double;
    function Consultar(const AIDProdutor, AIDDistribuidor: Integer; const AStatus: string; const ADataIni, ADataFim: TDateTime): TObjectList<TNegociacao>;
  end;

implementation

end.
