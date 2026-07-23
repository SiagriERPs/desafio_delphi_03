object frmCadastroPadrao: TfrmCadastroPadrao
  Left = 0
  Top = 0
  Caption = 'frmCadastroPadrao'
  ClientHeight = 299
  ClientWidth = 635
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  Visible = True
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object PageControl: TPageControl
    Left = 0
    Top = 62
    Width = 635
    Height = 237
    ActivePage = tbsConsulta
    Align = alClient
    DoubleBuffered = False
    MultiLine = True
    ParentDoubleBuffered = False
    ParentShowHint = False
    ShowHint = False
    TabOrder = 0
    TabPosition = tpBottom
    OnChange = PageControlChange
    object tbsConsulta: TTabSheet
      AlignWithMargins = True
      TabVisible = False
      ExplicitHeight = 205
      object pnlPesquisar: TPanel
        Left = 0
        Top = 0
        Width = 621
        Height = 209
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblPesquisar: TLabel
          Left = 0
          Top = 3
          Width = 83
          Height = 16
          Caption = 'Pesquisar por:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object btnPesquisar: TButton
          Left = 299
          Top = 3
          Width = 74
          Height = 20
          Caption = 'Pesquisar'
          TabOrder = 0
        end
        object edtPesquisar: TEdit
          Left = 86
          Top = 3
          Width = 210
          Height = 21
          TabOrder = 1
        end
      end
      object DBGrid: TDBGrid
        Left = 0
        Top = 30
        Width = 621
        Height = 193
        Align = alBottom
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -11
        TitleFont.Name = 'Tahoma'
        TitleFont.Style = []
      end
    end
    object tbsManutencao: TTabSheet
      ImageIndex = 1
      TabVisible = False
      ExplicitHeight = 211
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 0
    Width = 635
    Height = 62
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object tlbBotoes: TToolBar
      Left = 0
      Top = 0
      Width = 635
      Height = 62
      Align = alClient
      ButtonHeight = 59
      Caption = 'tlbBotoes'
      TabOrder = 0
      object btnIncluir: TButton
        Left = 0
        Top = 0
        Width = 65
        Height = 59
        Align = alClient
        Caption = 'Adicionar'
        ImageAlignment = iaTop
        ImageIndex = 0
        ImageMargins.Top = 14
        TabOrder = 0
        OnClick = btnIncluirClick
      end
      object btnEditar: TButton
        Left = 65
        Top = 0
        Width = 75
        Height = 59
        Caption = 'Editar'
        TabOrder = 1
        OnClick = btnEditarClick
      end
      object btnExcluir: TButton
        Left = 140
        Top = 0
        Width = 75
        Height = 59
        Caption = 'Excluir'
        TabOrder = 2
      end
      object tlbSeparador: TToolButton
        Left = 215
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object btnGravar: TButton
        Left = 223
        Top = 0
        Width = 75
        Height = 59
        Caption = 'Gravar'
        TabOrder = 3
      end
      object btnCancelar: TButton
        Left = 298
        Top = 0
        Width = 75
        Height = 59
        Caption = 'Cancelar'
        TabOrder = 4
      end
    end
  end
  object dsGrid: TDataSource
    Left = 256
    Top = 176
  end
end
