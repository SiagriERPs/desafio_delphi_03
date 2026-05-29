object frmConsultaNegociacao: TfrmConsultaNegociacao
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Consulta de Negocia'#231#245'es'
  ClientHeight = 520
  ClientWidth = 900
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 14
      Width = 185
      Height = 21
      Caption = 'Consulta de Negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object gbFiltros: TGroupBox
    Left = 8
    Top = 56
    Width = 884
    Height = 100
    Caption = ' Filtros '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1668818
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    object lblFiltroProdutor: TLabel
      Left = 16
      Top = 24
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
    object cmbFiltroProdutor: TComboBox
      Left = 16
      Top = 44
      Width = 280
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object lblFiltroDistribuidor: TLabel
      Left = 312
      Top = 24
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
    object cmbFiltroDistribuidor: TComboBox
      Left = 312
      Top = 44
      Width = 280
      Height = 23
      Style = csDropDownList
      TabOrder = 1
    end
    object lblFiltroStatus: TLabel
      Left = 608
      Top = 24
      Width = 38
      Height = 15
      Caption = 'Status:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cmbFiltroStatus: TComboBox
      Left = 608
      Top = 44
      Width = 140
      Height = 23
      Style = csDropDownList
      TabOrder = 2
    end
    object btnPesquisar: TButton
      Left = 760
      Top = 42
      Width = 90
      Height = 27
      Caption = 'Pesquisar'
      OnClick = btnPesquisarClick
      TabOrder = 3
    end
    object btnLimpar: TButton
      Left = 760
      Top = 12
      Width = 90
      Height = 27
      Caption = 'Limpar'
      OnClick = btnLimparClick
      TabOrder = 4
    end
  end
  object grdNegociacoes: TStringGrid
    Left = 8
    Top = 168
    Width = 884
    Height = 300
    ColCount = 8
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    ColWidths = (
      70
      180
      180
      100
      100
      90
      90
      100)
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 472
    Width = 900
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnImprimir: TButton
      Left = 592
      Top = 10
      Width = 120
      Height = 30
      Caption = 'Imprimir Relat'#243'rio'
      TabOrder = 0
    end
    object btnFechar: TButton
      Left = 784
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      OnClick = btnFecharClick
      TabOrder = 1
    end
  end
end
