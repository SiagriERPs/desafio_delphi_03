object frmNegociacaoStatus: TfrmNegociacaoStatus
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Alterar Status da Negocia'#231#227'o'
  ClientHeight = 380
  ClientWidth = 560
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 560
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 14
      Width = 220
      Height = 21
      Caption = 'Alterar Status da Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlBusca: TPanel
    Left = 0
    Top = 48
    Width = 560
    Height = 72
    Align = alTop
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 1
    object lblCodigoNegociacao: TLabel
      Left = 16
      Top = 16
      Width = 130
      Height = 15
      Caption = 'C'#243'digo da negocia'#231#227'o:'
    end
    object edtCodigoNegociacao: TEdit
      Left = 16
      Top = 36
      Width = 120
      Height = 23
      TabOrder = 0
    end
    object btnBuscar: TButton
      Left = 152
      Top = 34
      Width = 90
      Height = 27
      Caption = 'Buscar'
      OnClick = btnBuscarClick
      TabOrder = 1
    end
    object lblBuscaHint: TLabel
      Left = 256
      Top = 38
      Width = 280
      Height = 15
      Caption = 'Informe o c'#243'digo de uma negocia'#231#227'o pendente.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 8421504
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object gbDados: TGroupBox
    Left = 8
    Top = 128
    Width = 544
    Height = 160
    Caption = ' Dados da negocia'#231#227'o '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1668818
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object lblProdutor: TLabel
      Left = 16
      Top = 28
      Width = 50
      Height = 15
      Caption = 'Produtor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblProdutorValor: TLabel
      Left = 120
      Top = 28
      Width = 4
      Height = 15
      Caption = '-'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblDistribuidor: TLabel
      Left = 16
      Top = 56
      Width = 72
      Height = 15
      Caption = 'Distribuidor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblDistribuidorValor: TLabel
      Left = 120
      Top = 56
      Width = 4
      Height = 15
      Caption = '-'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblTotal: TLabel
      Left = 16
      Top = 84
      Width = 78
      Height = 15
      Caption = 'Valor total (R$):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblTotalValor: TLabel
      Left = 120
      Top = 84
      Width = 28
      Height = 15
      Caption = '0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblStatusAtual: TLabel
      Left = 16
      Top = 112
      Width = 72
      Height = 15
      Caption = 'Status atual:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblStatusValor: TLabel
      Left = 120
      Top = 112
      Width = 52
      Height = 15
      Caption = 'Pendente'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlAcoes: TPanel
    Left = 0
    Top = 296
    Width = 560
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnAprovar: TButton
      Left = 80
      Top = 8
      Width = 110
      Height = 30
      Caption = 'Aprovar'
      OnClick = btnAprovarClick
      TabOrder = 0
    end
    object btnConcluir: TButton
      Left = 200
      Top = 8
      Width = 110
      Height = 30
      Caption = 'Concluir'
      OnClick = btnConcluirClick
      TabOrder = 1
    end
    object btnCancelarNeg: TButton
      Left = 320
      Top = 8
      Width = 110
      Height = 30
      Caption = 'Cancelar'
      OnClick = btnCancelarNegClick
      TabOrder = 2
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 340
    Width = 560
    Height = 40
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 4
    object btnFechar: TButton
      Left = 448
      Top = 6
      Width = 90
      Height = 28
      Caption = 'Fechar'
      TabOrder = 0
    end
  end
end
