object FrmRelatorioNegociacoes: TFrmRelatorioNegociacoes
  Left = 0
  Top = 0
  Caption = 'Relat'#243'rio Geral de Negocia'#231#245'es'
  ClientHeight = 600
  ClientWidth = 920
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object pnlRodape: TPanel
    Left = 0
    Top = 555
    Width = 920
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 0
    object btnImprimir: TButton
      Left = 16
      Top = 8
      Width = 120
      Height = 30
      Caption = '&Imprimir...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnImprimirClick
    end
    object btnFechar: TButton
      Left = 819
      Top = 8
      Width = 85
      Height = 30
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      TabOrder = 2
      OnClick = btnFecharClick
    end
  end
  object redtRelatorio: TRichEdit
    Left = 0
    Top = 0
    Width = 920
    Height = 555
    Align = alClient
    Color = clWhite
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Courier New'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssBoth
    WordWrap = False
    TabOrder = 1
  end
  object PrintDialog: TPrintDialog
    Left = 432
    Top = 272
  end
end
