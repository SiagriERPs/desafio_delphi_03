unit Model.Produtor;

{ Entidades de produtor rural e limite de credito por distribuidor }

interface

uses
  System.Generics.Collections,
  uAtributosORM;

type
  // Limite de credito concedido por um distribuidor a um produtor
  [Tabela('LIMITE_CREDITO')]
  {$M+}
  TLimiteCredito = class
  private
    FIdentificador: Integer;
    FCodigoProdutor: Integer;
    FCodigoDistribuidor: Integer;
    FNomeDistribuidor: string;
    FLimite: Currency;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('PRODUTOR_ID')]
    property CodigoProdutor: Integer read FCodigoProdutor write FCodigoProdutor;
    [Coluna('DISTRIBUIDOR_ID')]
    property CodigoDistribuidor: Integer read FCodigoDistribuidor write FCodigoDistribuidor;
    [Ignorar]
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    [Coluna('LIMITE')]
    property Limite: Currency read FLimite write FLimite;
  end;

  [Tabela('PRODUTOR')]
  {$M+}
  TProdutor = class
  private
    FIdentificador: Integer;
    FNome: string;
    FCpfCnpj: string;
    FLimites: TObjectList<TLimiteCredito>;
  public
    constructor Create;
    destructor Destroy; override;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('NOME')]
    property Nome: string read FNome write FNome;
    [Coluna('CPF_CNPJ')]
    property CpfCnpj: string read FCpfCnpj write FCpfCnpj;
    [Ignorar]
    property Limites: TObjectList<TLimiteCredito> read FLimites;
  end;

implementation

{ TProdutor }

constructor TProdutor.Create;
begin
  inherited;
  FLimites := TObjectList<TLimiteCredito>.Create(True);
end;

destructor TProdutor.Destroy;
begin
  FLimites.Free;
  inherited;
end;

end.
