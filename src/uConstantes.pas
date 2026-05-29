unit uConstantes;

{ Constantes de cores, dimensoes e colunas padrao }

interface

uses
  Vcl.Graphics;

const
  // Cores padronizadas
  COR_CABECALHO = $00463E1D;
  COR_CABECALHO_FONTE = clWhite;
  FONTE_CABECALHO_NOME = 'Segoe UI';
  FONTE_CABECALHO_TAMANHO = 17;

  COR_GRID_LINHA_IMPAR = $00F0F0F0;
  COR_GRID_LINHA_PAR = clWhite;
  COR_GRID_SELECAO = $00AAD4FF;

  COR_VALIDACAO_ERRO = clRed;
  COR_VALIDACAO_OK = clWindow;
  COR_VALIDACAO_INVALIDO = $00C8E0FF;
  COR_GRID_ERRO = $00A0A0FF;

  // Dimensoes padrao
  LARGURA_PADRAO_LISTAGEM = 760;
  ALTURA_PADRAO_LISTAGEM = 500;

  // Colunas padrao (indices)
  COL_ID = 0;
  COL_NOME = 1;
  COL_CPF_CNPJ = 2;

  // Larguras padrao de colunas
  LARGURA_COL_ID = 50;
  LARGURA_COL_NOME = 250;
  LARGURA_COL_CPF_CNPJ = 150;
  LARGURA_COL_NOME_PRODUTOR = 170;
  LARGURA_COL_NOME_DISTRIBUIDOR = 170;
  LARGURA_COL_STATUS = 70;
  LARGURA_COL_DATA = 80;
  LARGURA_COL_VALOR = 100;

implementation

end.
