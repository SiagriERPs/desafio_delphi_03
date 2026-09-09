unit model.negociacao;

interface

uses
  System.SysUtils, System.Generics.Collections, model.enums, model.negociacaoitem;

type
  TNegociacao = class
  private
    FID: Integer;
    FIDProdutor: Integer;
    FNomeProdutor: string;
    FCPFCnpjProdutor: string;
    FIDDistribuidor: Integer;
    FNomeDistribuidor: string;
    FCNPJDistribuidor: string;
    FStatus: TStatusNegociacao;
    FValorTotal: Currency;
    FDataCadastro: TDateTime;
    FDataAprovacao: TDateTime;
    FDataConclusao: TDateTime;
    FDataCancelamento: TDateTime;
    FItens: TObjectList<TNegociacaoItem>;
  public
    constructor Create;
    destructor Destroy; override;

    property ID: Integer read FID write FID;
    property IDProdutor: Integer read FIDProdutor write FIDProdutor;
    property NomeProdutor: string read FNomeProdutor write FNomeProdutor;
    property CPFCnpjProdutor: string read FCPFCnpjProdutor write FCPFCnpjProdutor;
    property IDDistribuidor: Integer read FIDDistribuidor write FIDDistribuidor;
    property NomeDistribuidor: string read FNomeDistribuidor write FNomeDistribuidor;
    property CNPJDistribuidor: string read FCNPJDistribuidor write FCNPJDistribuidor;
    property Status: TStatusNegociacao read FStatus write FStatus;
    property ValorTotal: Currency read FValorTotal write FValorTotal;
    property DataCadastro: TDateTime read FDataCadastro write FDataCadastro;
    property DataAprovacao: TDateTime read FDataAprovacao write FDataAprovacao;
    property DataConclusao: TDateTime read FDataConclusao write FDataConclusao;
    property DataCancelamento: TDateTime read FDataCancelamento write FDataCancelamento;
    property Itens: TObjectList<TNegociacaoItem> read FItens;

    procedure RecalcularTotal;
    function PodeAprovar: Boolean;
    function PodeConcluir: Boolean;
    function PodeCancelar: Boolean;

    procedure Aprovar;
    procedure Concluir;
    procedure Cancelar;
  end;

implementation

{ TNegociacao }

constructor TNegociacao.Create;
begin
  inherited Create;
  FID := 0;
  FIDProdutor := 0;
  FNomeProdutor := '';
  FCPFCnpjProdutor := '';
  FIDDistribuidor := 0;
  FNomeDistribuidor := '';
  FCNPJDistribuidor := '';
  FStatus := snPendente;
  FValorTotal := 0.0;
  FDataCadastro := Now;
  FDataAprovacao := 0;
  FDataConclusao := 0;
  FDataCancelamento := 0;
  FItens := TObjectList<TNegociacaoItem>.Create(True);
end;

destructor TNegociacao.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

procedure TNegociacao.RecalcularTotal;
var
  Item: TNegociacaoItem;
begin
  FValorTotal := 0.0;
  for Item in FItens do
    FValorTotal := FValorTotal + Item.ValorTotal;
end;

function TNegociacao.PodeAprovar: Boolean;
begin
  Result := (FStatus = snPendente);
end;

function TNegociacao.PodeConcluir: Boolean;
begin
  Result := (FStatus in [snPendente, snAprovada]);
end;

function TNegociacao.PodeCancelar: Boolean;
begin
  Result := (FStatus in [snPendente, snAprovada]);
end;

procedure TNegociacao.Aprovar;
begin
  if not PodeAprovar then
    raise Exception.CreateFmt('A negociação #%d não pode ser aprovada no status atual (%s).',
      [FID, FStatus.AsDisplay]);

  FStatus := snAprovada;
  FDataAprovacao := Now;
end;

procedure TNegociacao.Concluir;
begin
  if not PodeConcluir then
    raise Exception.CreateFmt('A negociação #%d não pode ser concluída no status atual (%s). Apenas negociações Pendentes ou Aprovadas podem ser concluídas.',
      [FID, FStatus.AsDisplay]);

  FStatus := snConcluida;
  FDataConclusao := Now;
end;

procedure TNegociacao.Cancelar;
begin
  if not PodeCancelar then
    raise Exception.CreateFmt('A negociação #%d não pode ser cancelada no status atual (%s).',
      [FID, FStatus.AsDisplay]);

  FStatus := snCancelada;
  FDataCancelamento := Now;
end;

end.
