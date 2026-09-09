unit service.credito;

interface

uses
  System.SysUtils, repository.interfaces, repository.produtor, repository.negociacao,
  service.interfaces;

type
  TCreditoService = class(TInterfacedObject, ICreditoService)
  private
    FProdutorRepository: IProdutorRepository;
    FNegociacaoRepository: INegociacaoRepository;
  public
    constructor Create(AProdutorRepository: IProdutorRepository = nil;
                       ANegociacaoRepository: INegociacaoRepository = nil);

    function ObterResumoCredito(const AIDProdutor, AIDDistribuidor: Integer;
                                const AIDNegociacaoDesconsiderar: Integer = 0): TResumoCredito;

    procedure ValidarCredito(const AIDProdutor, AIDDistribuidor: Integer;
                             const AValorNegociacao: Currency;
                             const AIDNegociacaoDesconsiderar: Integer = 0);
  end;

implementation

{ TCreditoService }

constructor TCreditoService.Create(AProdutorRepository: IProdutorRepository;
  ANegociacaoRepository: INegociacaoRepository);
begin
  inherited Create;
  if Assigned(AProdutorRepository) then
    FProdutorRepository := AProdutorRepository
  else
    FProdutorRepository := TProdutorRepository.Create;

  if Assigned(ANegociacaoRepository) then
    FNegociacaoRepository := ANegociacaoRepository
  else
    FNegociacaoRepository := TNegociacaoRepository.Create;
end;

function TCreditoService.ObterResumoCredito(const AIDProdutor, AIDDistribuidor: Integer;
  const AIDNegociacaoDesconsiderar: Integer): TResumoCredito;
begin
  Result.LimiteTotal := FProdutorRepository.ObterLimite(AIDProdutor, AIDDistribuidor);
  Result.TotalComprometido := FNegociacaoRepository.ObterTotalAprovado(AIDProdutor, AIDDistribuidor, AIDNegociacaoDesconsiderar);
  Result.LimiteDisponivel := Result.LimiteTotal - Result.TotalComprometido;
  if Result.LimiteDisponivel < 0 then
    Result.LimiteDisponivel := 0;
end;

procedure TCreditoService.ValidarCredito(const AIDProdutor, AIDDistribuidor: Integer;
  const AValorNegociacao: Currency; const AIDNegociacaoDesconsiderar: Integer);
var
  Resumo: TResumoCredito;
begin
  if AIDProdutor <= 0 then
    raise Exception.Create('Selecione um produtor para validar o crédito.');

  if AIDDistribuidor <= 0 then
    raise Exception.Create('Selecione um distribuidor para validar o crédito.');

  Resumo := ObterResumoCredito(AIDProdutor, AIDDistribuidor, AIDNegociacaoDesconsiderar);

  if Resumo.LimiteTotal <= 0 then
    raise Exception.Create('O produtor não possui limite de crédito cadastrado para este distribuidor.');

  if AValorNegociacao > (Resumo.LimiteTotal - Resumo.TotalComprometido) then
  begin
    raise Exception.CreateFmt(
      'Limite de crédito excedido!' + sLineBreak +
      '- Limite total com o distribuidor: %s' + sLineBreak +
      '- Comprometido em negociações aprovadas: %s' + sLineBreak +
      '- Limite disponível restante: %s' + sLineBreak +
      '- Valor desta negociação: %s',
      [FormatCurr('R$ #,##0.00', Resumo.LimiteTotal),
       FormatCurr('R$ #,##0.00', Resumo.TotalComprometido),
       FormatCurr('R$ #,##0.00', Resumo.LimiteDisponivel),
       FormatCurr('R$ #,##0.00', AValorNegociacao)]
    );
  end;
end;

end.
