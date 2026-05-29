unit Repository.Interfaces;

{ Interfaces do padrao Repository para todas as entidades }

interface

uses
  System.Generics.Collections,
  Model.Produtor,
  Model.Distribuidor,
  Model.Produto,
  Model.Negociacao;

type
  // Interface generica de CRUD para qualquer entidade
  IRepositorioBase<T: class> = interface
    ['{4A7B1C3D-2E5F-4A8B-9C0D-1E2F3A4B5C6D}']
    // Busca entidade por ID. Retorna nil se nao encontrada.
    function BuscarPorId(const AIdentificador: Integer): T;
    // Retorna todas as entidades. Caller e responsavel por liberar a lista.
    function BuscarTodos: TObjectList<T>;
    // Insere (se Id=0) ou atualiza a entidade
    procedure Salvar(const AEntidade: T);
    // Exclui entidade pelo ID
    procedure Excluir(const AIdentificador: Integer);
  end;

  // Repositorio especifico de Produtor + limites de credito
  IRepositorioProdutor = interface(IRepositorioBase<TProdutor>)
    ['{5B8C2D4E-3F6A-5B9C-0D1E-2F3A4B5C6D7E}']
    // Busca produtor por CPF/CNPJ. Retorna nil se nao encontrado.
    function BuscarPorCpfCnpj(const ACpfCnpj: string): TProdutor;
    // Salva (insere/atualiza) um limite de credito do produtor
    procedure SalvarLimiteCredito(const AProdutor: TProdutor; const ALimite: TLimiteCredito);
    // Exclui um limite de credito pelo ID
    procedure ExcluirLimiteCredito(const AIdentificadorLimite: Integer);
    // Retorna o limite de credito do produtor com o distribuidor.
    // ABloquear = True usa FOR UPDATE WITH LOCK (chamar dentro de transacao).
    function ObterLimite(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const ABloquear: Boolean = False): Currency;
  end;

  // Repositorio especifico de Distribuidor
  IRepositorioDistribuidor = interface(IRepositorioBase<TDistribuidor>)
    ['{6C9D3E5F-4A7B-6C0D-1E2F-3A4B5C6D7E8F}']
    // Busca distribuidor por CNPJ. Retorna nil se nao encontrado.
    function BuscarPorCnpj(const ACnpj: string): TDistribuidor;
  end;

  // Repositorio especifico de Produto
  IRepositorioProduto = interface(IRepositorioBase<TProduto>)
    ['{7D0E4F6A-5B8C-7D1E-2F3A-4B5C6D7E8F9A}']
  end;

  // Repositorio especifico de Negociacao + itens
  IRepositorioNegociacao = interface(IRepositorioBase<TNegociacao>)
    ['{8E1F5A7B-6C9D-8E2F-3A4B-5C6D7E8F9A0B}']
    // Busca negociacoes com filtros opcionais por produtor, distribuidor, status e periodo
    function BuscarPorFiltro(const ACodigoProdutor, ACodigoDistribuidor: Integer;
      const AStatus: string; const ADataInicio, ADataFim: TDate): TObjectList<TNegociacao>;
    // Altera o status de uma negociacao e registra a data correspondente.
    // Lanca ETransicaoStatusInvalida se o status atual nao corresponder a AStatusAtual.
    procedure AlterarStatus(const AIdentificador: Integer; const AStatus: TStatusNegociacao;
      const AData: TDate; const AStatusAtual: TStatusNegociacao = stPendente);
    // Soma o VALOR_TOTAL das negociacoes aprovadas do produtor com o distribuidor
    function ObterTotalAprovadoProdutor(const ACodigoProdutor, ACodigoDistribuidor: Integer): Currency;
    // Retorna a lista de IDs de todas as negociacoes
    function BuscarCodigosNegociacao: TList<Integer>;
  end;

implementation

end.
