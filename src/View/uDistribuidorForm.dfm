object frmDistribuidor: TfrmDistribuidor
  Left = 0
  Top = 0
  Caption = 'Distribuidores'
  ClientHeight = 500
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIChild
  Position = poDefault
  Visible = True
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlBotoes: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object btnNovo: TButton
      Left = 16
      Top = 16
      Width = 90
      Height = 27
      Caption = 'Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnEditar: TButton
      Left = 114
      Top = 16
      Width = 90
      Height = 27
      Caption = 'Editar'
      TabOrder = 1
      OnClick = btnEditarClick
    end
    object btnExcluir: TButton
      Left = 212
      Top = 16
      Width = 90
      Height = 27
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
    end
  end
  object pnlFiltro: TPanel
    Left = 0
    Top = 60
    Width = 900
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblFiltro: TLabel
      Left = 16
      Top = 2
      Width = 132
      Height = 15
      Caption = 'Filtrar por nome ou CNPJ'
    end
    object edtFiltro: TEdit
      Left = 16
      Top = 20
      Width = 300
      Height = 23
      TabOrder = 0
      OnKeyPress = edtFiltroKeyPress
    end
    object btnFiltrar: TButton
      Left = 324
      Top = 18
      Width = 100
      Height = 27
      Caption = 'Filtrar'
      TabOrder = 1
      OnClick = btnFiltrarClick
    end
    object btnLimparFiltro: TButton
      Left = 432
      Top = 18
      Width = 120
      Height = 27
      Caption = 'Limpar Filtro'
      TabOrder = 2
      OnClick = btnLimparFiltroClick
    end
  end
  object lvDistribuidores: TListView
    Left = 0
    Top = 110
    Width = 900
    Height = 390
    Align = alClient
    Columns = <
      item
        Caption = 'C'#243'digo'
        Width = 60
      end
      item
        Caption = 'Nome'
        Width = 320
      end
      item
        Caption = 'CNPJ'
        Width = 180
      end
      item
        Caption = 'Data de Cadastro'
        Width = 160
      end>
    GridLines = True
    Items.ItemData = {050000000000000000}
    ReadOnly = True
    RowSelect = True
    TabOrder = 2
    ViewStyle = vsReport
    OnChange = lvDistribuidoresChange
  end
end
