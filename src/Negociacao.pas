unit Negociacao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Produtor,
  Distribuidor,
  Produto;

type
  TStatusNegociacao = (snPendente, snAprovada, snConcluida, snCancelada);

  IItemNegociacao = interface
    ['{B3C4D5E6-F7A8-9B0C-1D2E-3F4A5B6C7D8E}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetProduto: IProduto;
    procedure SetProduto(const Value: IProduto);
    function GetQuantidade: Integer;
    procedure SetQuantidade(const Value: Integer);
    function GetPrecoUnitario: Currency;
    procedure SetPrecoUnitario(const Value: Currency);
    function GetSubtotal: Currency;
    property Id: Integer read GetId write SetId;
    property Produto: IProduto read GetProduto write SetProduto;
    property Quantidade: Integer read GetQuantidade write SetQuantidade;
    property PrecoUnitario: Currency read GetPrecoUnitario write SetPrecoUnitario;
    property Subtotal: Currency read GetSubtotal;
  end;

  INegociacao = interface
    ['{D5E6F7A8-B9C0-1D2E-3F4A-5B6C7D8E9F0A}']
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetProdutor: IProdutor;
    procedure SetProdutor(const Value: IProdutor);
    function GetDistribuidor: IDistribuidor;
    procedure SetDistribuidor(const Value: IDistribuidor);
    function GetItens: TList<IItemNegociacao>;
    function GetTotal: Currency;
    function GetStatus: TStatusNegociacao;
    procedure AdicionarItem(const AItem: IItemNegociacao);
    procedure RemoverItem(const AItem: IItemNegociacao);
    procedure CalcularTotal;
    { Transicoes de status: Pendente -> Aprovada -> Concluida
                            Pendente ou Aprovada -> Cancelada          }
    procedure Aprovar;
    procedure Concluir;
    procedure Cancelar;
    { ATotalAprovado: soma das negociacoes ja aprovadas do mesmo produtor/distribuidor }
    function ValidarCredito(const ATotalAprovado: Currency): Boolean;
    property Id: Integer read GetId write SetId;
    property Produtor: IProdutor read GetProdutor write SetProdutor;
    property Distribuidor: IDistribuidor read GetDistribuidor write SetDistribuidor;
    property Itens: TList<IItemNegociacao> read GetItens;
    property Total: Currency read GetTotal;
    property Status: TStatusNegociacao read GetStatus;
  end;

  ENegociacaoStatusInvalido = class(Exception);
  ENegociacaoCreditoInsuficiente = class(Exception);

  TItemNegociacao = class(TInterfacedObject, IItemNegociacao)
  private
    FId: Integer;
    FProduto: IProduto;
    FQuantidade: Integer;
    FPrecoUnitario: Currency;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetProduto: IProduto;
    procedure SetProduto(const Value: IProduto);
    function GetQuantidade: Integer;
    procedure SetQuantidade(const Value: Integer);
    function GetPrecoUnitario: Currency;
    procedure SetPrecoUnitario(const Value: Currency);
    function GetSubtotal: Currency;
  public
    constructor Create;
    destructor Destroy; override;
    property Id: Integer read GetId write SetId;
    property Produto: IProduto read GetProduto write SetProduto;
    property Quantidade: Integer read GetQuantidade write SetQuantidade;
    property PrecoUnitario: Currency read GetPrecoUnitario write SetPrecoUnitario;
    property Subtotal: Currency read GetSubtotal;
  end;

  TNegociacao = class(TInterfacedObject, INegociacao)
  private
    FId: Integer;
    FProdutor: IProdutor;
    FDistribuidor: IDistribuidor;
    FItens: TList<IItemNegociacao>;
    FTotal: Currency;
    FStatus: TStatusNegociacao;
    function GetId: Integer;
    procedure SetId(const Value: Integer);
    function GetProdutor: IProdutor;
    procedure SetProdutor(const Value: IProdutor);
    function GetDistribuidor: IDistribuidor;
    procedure SetDistribuidor(const Value: IDistribuidor);
    function GetItens: TList<IItemNegociacao>;
    function GetTotal: Currency;
    function GetStatus: TStatusNegociacao;
    function StatusToString(AStatus: TStatusNegociacao): string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AdicionarItem(const AItem: IItemNegociacao);
    procedure RemoverItem(const AItem: IItemNegociacao);
    procedure CalcularTotal;
    procedure Aprovar;
    procedure Concluir;
    procedure Cancelar;
    function ValidarCredito(const ATotalAprovado: Currency): Boolean;
    property Id: Integer read GetId write SetId;
    property Produtor: IProdutor read GetProdutor write SetProdutor;
    property Distribuidor: IDistribuidor read GetDistribuidor write SetDistribuidor;
    property Itens: TList<IItemNegociacao> read GetItens;
    property Total: Currency read GetTotal;
    property Status: TStatusNegociacao read GetStatus;
  end;

implementation

{ TItemNegociacao }

constructor TItemNegociacao.Create;
begin
  inherited;
  FId            := 0;
  FQuantidade    := 0;
  FPrecoUnitario := 0;
end;

destructor TItemNegociacao.Destroy;
begin
  FProduto := nil;
  inherited;
end;

function TItemNegociacao.GetId: Integer;
begin
  Result := FId;
end;

procedure TItemNegociacao.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TItemNegociacao.GetProduto: IProduto;
begin
  Result := FProduto;
end;

procedure TItemNegociacao.SetProduto(const Value: IProduto);
begin
  FProduto := Value;
  if Assigned(FProduto) then
    FPrecoUnitario := FProduto.PrecoVenda;
end;

function TItemNegociacao.GetQuantidade: Integer;
begin
  Result := FQuantidade;
end;

procedure TItemNegociacao.SetQuantidade(const Value: Integer);
begin
  FQuantidade := Value;
end;

function TItemNegociacao.GetPrecoUnitario: Currency;
begin
  Result := FPrecoUnitario;
end;

procedure TItemNegociacao.SetPrecoUnitario(const Value: Currency);
begin
  FPrecoUnitario := Value;
end;

function TItemNegociacao.GetSubtotal: Currency;
begin
  Result := FQuantidade * FPrecoUnitario;
end;

{ TNegociacao }

constructor TNegociacao.Create;
begin
  inherited;
  FId     := 0;
  FTotal  := 0;
  FStatus := snPendente;
  FItens  := TList<IItemNegociacao>.Create;
end;

destructor TNegociacao.Destroy;
begin
  FProdutor     := nil;
  FDistribuidor := nil;
  FItens.Free;
  inherited;
end;

function TNegociacao.GetId: Integer;
begin
  Result := FId;
end;

procedure TNegociacao.SetId(const Value: Integer);
begin
  FId := Value;
end;

function TNegociacao.GetProdutor: IProdutor;
begin
  Result := FProdutor;
end;

procedure TNegociacao.SetProdutor(const Value: IProdutor);
begin
  FProdutor := Value;
end;

function TNegociacao.GetDistribuidor: IDistribuidor;
begin
  Result := FDistribuidor;
end;

procedure TNegociacao.SetDistribuidor(const Value: IDistribuidor);
begin
  FDistribuidor := Value;
end;

function TNegociacao.GetItens: TList<IItemNegociacao>;
begin
  Result := FItens;
end;

function TNegociacao.GetTotal: Currency;
begin
  Result := FTotal;
end;

function TNegociacao.GetStatus: TStatusNegociacao;
begin
  Result := FStatus;
end;

function TNegociacao.StatusToString(AStatus: TStatusNegociacao): string;
begin
  case AStatus of
    snPendente:  Result := 'Pendente';
    snAprovada:  Result := 'Aprovada';
    snConcluida: Result := 'Concluída';
    snCancelada: Result := 'Cancelada';
  else
    Result := 'Desconhecido';
  end;
end;

procedure TNegociacao.AdicionarItem(const AItem: IItemNegociacao);
begin
  FItens.Add(AItem);
  CalcularTotal;
end;

procedure TNegociacao.RemoverItem(const AItem: IItemNegociacao);
begin
  FItens.Remove(AItem);
  CalcularTotal;
end;

procedure TNegociacao.CalcularTotal;
var
  LItem: IItemNegociacao;
begin
  FTotal := 0;
  for LItem in FItens do
    FTotal := FTotal + LItem.Subtotal;
end;

procedure TNegociacao.Aprovar;
begin
  if FStatus <> snPendente then
    raise ENegociacaoStatusInvalido.CreateFmt(
      'Não é possível aprovar uma negociação com status "%s".',
      [StatusToString(FStatus)]);
  FStatus := snAprovada;
end;

procedure TNegociacao.Concluir;
begin
  if FStatus <> snAprovada then
    raise ENegociacaoStatusInvalido.CreateFmt(
      'Não é possível concluir uma negociação com status "%s".',
      [StatusToString(FStatus)]);
  FStatus := snConcluida;
end;

procedure TNegociacao.Cancelar;
begin
  if not (FStatus in [snPendente, snAprovada]) then
    raise ENegociacaoStatusInvalido.CreateFmt(
      'Não é possível cancelar uma negociação com status "%s".',
      [StatusToString(FStatus)]);
  FStatus := snCancelada;
end;

function TNegociacao.ValidarCredito(const ATotalAprovado: Currency): Boolean;
begin
  if not Assigned(FProdutor) or not Assigned(FDistribuidor) then
    Exit(False);
  Result := FProdutor.ValidarCreditoDisponivel(FDistribuidor, FTotal, ATotalAprovado);
end;

end.
