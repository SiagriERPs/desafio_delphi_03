unit Model.Service.Credito;

interface

uses
  System.SysUtils,
  Model.Repository.Interfaces;

type
  ECreditoException = class(Exception);
  ECreditoInsuficienteException = class(ECreditoException);
  ELimiteNaoConfiguradoException = class(ECreditoException);

  TSituacaoCredito = record
    LimiteTotal: Double;
    SaldoComprometido: Double;
    SaldoDisponivel: Double;
    ValorSolicitado: Double;
    Permitido: Boolean;
    Mensagem: string;
  end;

  TCreditoService = class
  private
    FProdutorRepo: IProdutorRepository;
    FNegociacaoRepo: INegociacaoRepository;
  public
    constructor Create(AProdutorRepo: IProdutorRepository; ANegociacaoRepo: INegociacaoRepository);
    function ConsultarSituacaoCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer = 0): TSituacaoCredito;
    procedure ValidarCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer = 0);
  end;

implementation

{ TCreditoService }

constructor TCreditoService.Create(AProdutorRepo: IProdutorRepository; ANegociacaoRepo: INegociacaoRepository);
begin
  inherited Create;
  FProdutorRepo := AProdutorRepo;
  FNegociacaoRepo := ANegociacaoRepo;
end;

function TCreditoService.ConsultarSituacaoCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer): TSituacaoCredito;
begin
  Result.ValorSolicitado := AValorNegociacao;
  Result.LimiteTotal := FProdutorRepo.ObterLimite(AIDProdutor, AIDDistribuidor);
  Result.SaldoComprometido := FNegociacaoRepo.ObterTotalComprometido(AIDProdutor, AIDDistribuidor, AExcluirIdNegociacao);
  Result.SaldoDisponivel := Result.LimiteTotal - Result.SaldoComprometido;

  if Result.LimiteTotal <= 0 then
  begin
    Result.Permitido := False;
    Result.Mensagem := 'O produtor não possui limite de crédito configurado para este distribuidor.';
  end
  else if (Result.SaldoComprometido + AValorNegociacao) > Result.LimiteTotal then
  begin
    Result.Permitido := False;
    Result.Mensagem := Format(
      'Limite de crédito insuficiente!' + sLineBreak +
      'Limite Total Concedido: %m' + sLineBreak +
      'Saldo Comprometido: %m' + sLineBreak +
      'Saldo Disponível: %m' + sLineBreak +
      'Valor Solicitado nesta Negociação: %m' + sLineBreak +
      'Excedente: %m',
      [Result.LimiteTotal, Result.SaldoComprometido, Result.SaldoDisponivel, AValorNegociacao,
       (Result.SaldoComprometido + AValorNegociacao) - Result.LimiteTotal]
    );
  end
  else
  begin
    Result.Permitido := True;
    Result.Mensagem := 'Crédito disponível para a operação.';
  end;
end;

procedure TCreditoService.ValidarCredito(const AIDProdutor, AIDDistribuidor: Integer; const AValorNegociacao: Double; const AExcluirIdNegociacao: Integer);
var
  vSituacao: TSituacaoCredito;
begin
  vSituacao := ConsultarSituacaoCredito(AIDProdutor, AIDDistribuidor, AValorNegociacao, AExcluirIdNegociacao);
  if not vSituacao.Permitido then
  begin
    if vSituacao.LimiteTotal <= 0 then
      raise ELimiteNaoConfiguradoException.Create(vSituacao.Mensagem)
    else
      raise ECreditoInsuficienteException.Create(vSituacao.Mensagem);
  end;
end;

end.
