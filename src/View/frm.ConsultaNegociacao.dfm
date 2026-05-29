object frmConsultaNegociacao: TfrmConsultaNegociacao
  Left = 0
  Top = 0
  Caption = 'Consulta de Negociacoes'
  ClientHeight = 680
  ClientWidth = 980
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnClose = FormClose
  PixelsPerInch = 96
  TextHeight = 17
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 980
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = 4603421
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 12
      Width = 220
      Height = 23
      Caption = 'Consulta de Negociacoes'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -17
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlFiltros: TPanel
    Left = 0
    Top = 50
    Width = 980
    Height = 110
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblFiltroProdutor: TLabel
      Left = 10
      Top = 8
      Width = 55
      Height = 17
      Caption = 'Produtor:'
    end
    object cbxProdutor: TComboBox
      Left = 10
      Top = 28
      Width = 250
      Height = 25
      Style = csDropDownList
      TabOrder = 0
    end
    object lblFiltroDistribuidor: TLabel
      Left = 275
      Top = 8
      Width = 76
      Height = 17
      Caption = 'Distribuidor:'
    end
    object cbxDistribuidor: TComboBox
      Left = 275
      Top = 28
      Width = 250
      Height = 25
      Style = csDropDownList
      TabOrder = 1
    end
    object lblFiltroStatus: TLabel
      Left = 540
      Top = 8
      Width = 42
      Height = 17
      Caption = 'Status:'
    end
    object cbxStatus: TComboBox
      Left = 540
      Top = 28
      Width = 130
      Height = 25
      Style = csDropDownList
      TabOrder = 2
    end
    object btnFiltrar: TButton
      Left = 690
      Top = 28
      Width = 100
      Height = 25
      Caption = 'Filtrar'
      Default = True
      Hint = 'Aplicar filtros (F5)'
      ShowHint = True
      TabOrder = 3
      OnClick = btnFiltrarClick
    end
    object btnLimpar: TButton
      Left = 800
      Top = 28
      Width = 100
      Height = 25
      Caption = 'Limpar'
      Hint = 'Limpar filtros'
      ShowHint = True
      TabOrder = 4
      OnClick = btnLimparClick
    end
    object lblDataInicio: TLabel
      Left = 10
      Top = 60
      Width = 66
      Height = 17
      Caption = 'Data Inicio:'
    end
    object edtDataInicio: TDateTimePicker
      Left = 10
      Top = 80
      Width = 130
      Height = 25
      Date = 45600.000000000000000000
      Time = 45600.000000000000000000
      TabOrder = 5
    end
    object lblDataFim: TLabel
      Left = 160
      Top = 60
      Width = 53
      Height = 17
      Caption = 'Data Fim:'
    end
    object edtDataFim: TDateTimePicker
      Left = 160
      Top = 80
      Width = 130
      Height = 25
      Date = 45600.000000000000000000
      Time = 45600.000000000000000000
      TabOrder = 6
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 640
    Width = 980
    Height = 40
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnImprimir: TButton
      Left = 10
      Top = 8
      Width = 130
      Height = 26
      Caption = 'Imprimir Relatorio'
      Hint = 'Imprimir relatorio'
      ShowHint = True
      TabOrder = 0
      OnClick = btnImprimirClick
    end
    object btnFechar: TButton
      Left = 880
      Top = 8
      Width = 90
      Height = 26
      Cancel = True
      Caption = 'Fechar'
      Hint = 'Fechar esta tela (Esc)'
      ShowHint = True
      TabOrder = 1
      Anchors = [akTop, akRight]
      OnClick = btnFecharClick
    end
  end
  object pnlResultado: TPanel
    Left = 0
    Top = 120
    Width = 980
    Height = 520
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    object lblResultado: TLabel
      Left = 10
      Top = 8
      Width = 200
      Height = 17
      Caption = '0 negociacao(oes) encontrada(s)'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object grdResultado: TStringGrid
      Left = 10
      Top = 30
      Width = 958
      Height = 478
      Anchors = [akLeft, akTop, akRight, akBottom]
      ColCount = 9
      RowCount = 2
      FixedRows = 1
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goColSizing, goRowSelect]
      TabOrder = 0
    end
  end
end
