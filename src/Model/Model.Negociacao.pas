unit Model.Negociacao;

{ Entidade de negociacao e funcoes de status (P/A/C/X) }

interface

uses
  System.Generics.Collections,
  System.SysUtils,
  Model.ItemNegociacao,
  uAtributosORM;

type
  TStatusNegociacao = (stPendente = Ord('P'), stAprovada = Ord('A'), stConcluida = Ord('C'), stCancelada = Ord('X'));

function StatusParaCaractere(const AStatus: TStatusNegociacao): Char;
function StatusParaRotulo(const AStatus: TStatusNegociacao): string;
function StatusDeCaractere(const ACaractere: Char): TStatusNegociacao;

type
  // Negociacao de compra entre produtor e distribuidor
  [Tabela('NEGOCIACAO')]
  {$M+}
  TNegociacao = class
  private
    FIdentificador: Integer;
    FCodigoProdutor: Integer;
    FNomeProdutor: string;
    FCodigoDistribuidor: Integer;
    FNomeDistribuidor: string;
    FStatus: TStatusNegociacao;
    FDataCadastro: TDate;
    FDataAprovacao: TDate;
    FDataConclusao: TDate;
    FDataCancelamento: TDate;
    FValorTotal: Currency;
    FItens: TObjectList<TItemNegociacao>;
  public
    constructor Create;
    destructor Destroy; override;
  published
    [Coluna('ID')]
    [Chave]
    property Identificador: Integer read FIdentificador write FIdentificador;
    [Coluna('PRODUTOR_ID')]
    property CodigoProdutor: Integer read FCodigoProdutor write FCodigoProdutor;
    [Ignorar]
    property NomeProdutor: string read FNomeProdutor write FNomeProdutor;
    [Coluna('DISTRIBUIDOR_ID')]
    property CodigoDistribuidor: Integer read FCodigoDistribuidor write FCodigoDistribuidor;
    [Ignorar]
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    [Coluna('STATUS')]
    property Status: TStatusNegociacao read FStatus write FStatus;
    [Coluna('DATA_CADASTRO')]
    property DataCadastro: TDate read FDataCadastro write FDataCadastro;
    [Coluna('DATA_APROVACAO')]
    property DataAprovacao: TDate read FDataAprovacao write FDataAprovacao;
    [Coluna('DATA_CONCLUSAO')]
    property DataConclusao: TDate read FDataConclusao write FDataConclusao;
    [Coluna('DATA_CANCELAMENTO')]
    property DataCancelamento: TDate read FDataCancelamento write FDataCancelamento;
    [Coluna('VALOR_TOTAL')]
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    [Ignorar]
    property Itens: TObjectList<TItemNegociacao> read FItens;

    // Recalcula ValorTotal somando o valor de todos os itens
    procedure RecalcularValorTotal;
  end;

implementation

{ TStatusNegociacao }

function StatusParaCaractere(const AStatus: TStatusNegociacao): Char;
begin
  case AStatus of
    stPendente:   Result := 'P';
    stAprovada:   Result := 'A';
    stConcluida:  Result := 'C';
    stCancelada:  Result := 'X';
  else
    Result := 'P';
  end;
end;

function StatusParaRotulo(const AStatus: TStatusNegociacao): string;
begin
  case AStatus of
    stPendente:   Result := 'Pendente';
    stAprovada:   Result := 'Aprovada';
    stConcluida:  Result := 'Concluida';
    stCancelada:  Result := 'Cancelada';
  else
    Result := 'Pendente';
  end;
end;

function StatusDeCaractere(const ACaractere: Char): TStatusNegociacao;
begin
  case UpCase(ACaractere) of
    'P': Result := stPendente;
    'A': Result := stAprovada;
    'C': Result := stConcluida;
    'X': Result := stCancelada;
  else
    Result := stPendente;
  end;
end;

{ TNegociacao }

constructor TNegociacao.Create;
begin
  inherited;
  FItens := TObjectList<TItemNegociacao>.Create(True);
  FStatus := stPendente;
  FDataCadastro := Date;
end;

destructor TNegociacao.Destroy;
begin
  FItens.Free;
  inherited;
end;

procedure TNegociacao.RecalcularValorTotal;
var
  LItem: TItemNegociacao;
begin
  FValorTotal := 0;
  for LItem in FItens do
    FValorTotal := FValorTotal + LItem.ValorTotal;
end;

end.
