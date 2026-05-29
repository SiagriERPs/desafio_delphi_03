object frmRelatorioNegociacoes: TfrmRelatorioNegociacoes
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Relat'#243'rio de Negocia'#231#245'es'
  ClientHeight = 480
  ClientWidth = 900
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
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
      Width = 195
      Height = 21
      Caption = 'Relat'#243'rio de Negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object memRelatorio: TMemo
    Left = 8
    Top = 56
    Width = 884
    Height = 368
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Courier New'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssBoth
    TabOrder = 1
  end
  object grdRelatorio: TStringGrid
    Left = 8
    Top = 56
    Width = 884
    Height = 368
    ColCount = 9
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    Visible = False
    ColWidths = (
      120
      120
      80
      90
      90
      90
      90
      90
      100)
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 432
    Width = 900
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnImprimir: TButton
      Left = 680
      Top = 10
      Width = 100
      Height = 30
      Caption = 'Imprimir'
      TabOrder = 0
    end
    object btnFechar: TButton
      Left = 784
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      TabOrder = 1
      OnClick = btnFecharClick
    end
  end
end
