object FrmConsultaNegociacoes: TFrmConsultaNegociacoes
  Left = 0
  Top = 0
  Caption = 'Consulta de Negocia'#231#245'es'
  ClientHeight = 600
  ClientWidth = 1020
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object pnlRodape: TPanel
    Left = 0
    Top = 555
    Width = 1020
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 0
    object btnAbrirNegociacao: TButton
      Left = 16
      Top = 8
      Width = 140
      Height = 30
      Caption = '&Abrir Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnAbrirNegociacaoClick
    end
    object btnImprimirRelatorio: TButton
      Left = 165
      Top = 8
      Width = 140
      Height = 30
      Caption = '&Imprimir Relat'#243'rio'
      TabOrder = 1
      OnClick = btnImprimirRelatorioClick
    end
    object btnFechar: TButton
      Left = 919
      Top = 8
      Width = 85
      Height = 30
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      TabOrder = 2
      OnClick = btnFecharClick
    end
  end
  object pnlResumo: TPanel
    Left = 0
    Top = 520
    Width = 1020
    Height = 35
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object lblTotalRegistros: TLabel
      Left = 16
      Top = 10
      Width = 127
      Height = 15
      Caption = 'Total de Negocia'#231#245'es: 0'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI Semibold'
      Font.Style = []
      ParentFont = False
    end
    object lblTotalGeral: TLabel
      Left = 760
      Top = 8
      Width = 244
      Height = 20
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = 'Valor Total: R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16448
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlFiltros: TPanel
    Left = 0
    Top = 0
    Width = 1020
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object lblFiltroProdutor: TLabel
      Left = 16
      Top = 10
      Width = 51
      Height = 15
      Caption = 'Produtor:'
    end
    object lblFiltroDistribuidor: TLabel
      Left = 320
      Top = 10
      Width = 64
      Height = 15
      Caption = 'Distribuidor:'
    end
    object lblFiltroStatus: TLabel
      Left = 620
      Top = 10
      Width = 36
      Height = 15
      Caption = 'Status:'
    end
    object cbxFiltroProdutor: TComboBox
      Left = 16
      Top = 28
      Width = 290
      Height = 23
      Style = csDropDownList
      ItemIndex = 0
      TabOrder = 0
      Text = 'TODOS OS PRODUTORES'
      Items.Strings = (
        'TODOS OS PRODUTORES')
    end
    object cbxFiltroDistribuidor: TComboBox
      Left = 320
      Top = 28
      Width = 290
      Height = 23
      Style = csDropDownList
      ItemIndex = 0
      TabOrder = 1
      Text = 'TODOS OS DISTRIBUIDORES'
      Items.Strings = (
        'TODOS OS DISTRIBUIDORES')
    end
    object cbxFiltroStatus: TComboBox
      Left = 620
      Top = 28
      Width = 150
      Height = 23
      Style = csDropDownList
      ItemIndex = 0
      TabOrder = 2
      Text = 'TODOS OS STATUS'
      Items.Strings = (
        'TODOS OS STATUS'
        'PENDENTE'
        'APROVADA'
        'CONCLUIDA'
        'CANCELADA')
    end
    object btnFiltrar: TButton
      Left = 785
      Top = 26
      Width = 95
      Height = 27
      Caption = '&Pesquisar'
      TabOrder = 3
      OnClick = btnFiltrarClick
    end
    object btnLimparFiltros: TButton
      Left = 890
      Top = 26
      Width = 95
      Height = 27
      Caption = '&Limpar'
      TabOrder = 4
      OnClick = btnLimparFiltrosClick
    end
  end
  object gridConsulta: TStringGrid
    Left = 0
    Top = 65
    Width = 1020
    Height = 455
    Align = alClient
    ColCount = 9
    ColWidths = (
      65
      200
      200
      95
      115
      115
      115
      115
      115)
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 3
    OnDblClick = gridConsultaDblClick
  end
end
