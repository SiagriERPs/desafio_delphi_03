unit service.interfaces;

interface

uses
  model.negociacao;

type
  TResumoCredito = record
    LimiteTotal: Currency;
    TotalComprometido: Currency;
    LimiteDisponivel: Currency;
  end;

  ICreditoService = interface
    ['{A5E6B4F8-1329-4581-9BC4-2849E8732AA1}']
    function ObterResumoCredito(const AIDProdutor, AIDDistribuidor: Integer;
                                const AIDNegociacaoDesconsiderar: Integer = 0): TResumoCredito;
    procedure ValidarCredito(const AIDProdutor, AIDDistribuidor: Integer;
                             const AValorNegociacao: Currency;
                             const AIDNegociacaoDesconsiderar: Integer = 0);
  end;

  INegociacaoService = interface
    ['{30B7B9A1-2139-44F1-8EF1-44B9C8E72D31}']
    procedure SalvarNegociacao(ANegociacao: TNegociacao);
    procedure AprovarNegociacao(const AID: Integer);
    procedure ConcluirNegociacao(const AID: Integer);
    procedure CancelarNegociacao(const AID: Integer);
    procedure ExcluirNegociacao(const AID: Integer);
    function ObterPorId(const AID: Integer): TNegociacao;
  end;

implementation

end.
