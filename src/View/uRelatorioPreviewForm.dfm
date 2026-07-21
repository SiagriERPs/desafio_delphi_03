object frmRelatorioPreview: TfrmRelatorioPreview
  Left = 0
  Top = 0
  Caption = 'Relat'#243'rio de Negocia'#231#245'es'
  ClientHeight = 550
  ClientWidth = 950
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object RichEdit1: TRichEdit
    Left = 0
    Top = 0
    Width = 950
    Height = 500
    Align = alClient
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -14
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssBoth
    TabOrder = 0
    WordWrap = False
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 500
    Width = 950
    Height = 50
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object btnImprimir: TButton
      Left = 16
      Top = 10
      Width = 120
      Height = 30
      Caption = 'Imprimir'
      TabOrder = 0
      OnClick = btnImprimirClick
    end
    object btnFechar: TButton
      Left = 144
      Top = 10
      Width = 120
      Height = 30
      Caption = 'Fechar'
      TabOrder = 1
      OnClick = btnFecharClick
    end
  end
end
