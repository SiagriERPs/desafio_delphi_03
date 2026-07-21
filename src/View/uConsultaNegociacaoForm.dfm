object frmConsultaNegociacao: TfrmConsultaNegociacao
  Left = 0
  Top = 0
  Caption = 'Consultar Negocia'#231#245'es'
  ClientHeight = 600
  ClientWidth = 1100
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIChild
  OldCreateOrder = False
  Position = poDefault
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object pnlBotoes: TPanel
    Left = 0
    Top = 0
    Width = 1100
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
    object btnAprovar: TButton
      Left = 212
      Top = 16
      Width = 90
      Height = 27
      Caption = 'Aprovar'
      TabOrder = 2
      OnClick = btnAprovarClick
    end
    object btnConcluir: TButton
      Left = 310
      Top = 16
      Width = 90
      Height = 27
      Caption = 'Concluir'
      TabOrder = 3
      OnClick = btnConcluirClick
    end
    object btnCancelarNegociacao: TButton
      Left = 408
      Top = 16
      Width = 160
      Height = 27
      Caption = 'Cancelar Negocia'#231#227'o'
      TabOrder = 4
      OnClick = btnCancelarNegociacaoClick
    end
  end
  object pnlFiltros: TPanel
    Left = 0
    Top = 60
    Width = 1100
    Height = 90
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblProdutor: TLabel
      Left = 16
      Top = 12
      Width = 45
      Height = 15
      Caption = 'Produtor'
    end
    object lblDistribuidor: TLabel
      Left = 336
      Top = 12
      Width = 63
      Height = 15
      Caption = 'Distribuidor'
    end
    object cbProdutor: TComboBox
      Left = 16
      Top = 32
      Width = 300
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object cbDistribuidor: TComboBox
      Left = 336
      Top = 32
      Width = 300
      Height = 23
      Style = csDropDownList
      TabOrder = 1
    end
    object btnFiltrar: TButton
      Left = 656
      Top = 30
      Width = 100
      Height = 27
      Caption = 'Filtrar'
      TabOrder = 2
      OnClick = btnFiltrarClick
    end
    object btnImprimir: TButton
      Left = 762
      Top = 30
      Width = 150
      Height = 27
      Caption = 'Imprimir Relat'#243'rio'
      TabOrder = 3
      OnClick = btnImprimirClick
    end
  end
  object lvResultado: TListView
    Left = 0
    Top = 150
    Width = 1100
    Height = 450
    Align = alClient
    Columns = <
      item
        Caption = 'C'#243'digo'
        Width = 60
      end
      item
        Caption = 'Produtor'
        Width = 170
      end
      item
        Caption = 'Distribuidor'
        Width = 170
      end
      item
        Caption = 'Status'
        Width = 90
      end
      item
        Caption = 'Cadastro'
        Width = 90
      end
      item
        Caption = 'Aprova'#231#227'o'
        Width = 90
      end
      item
        Caption = 'Conclus'#227'o'
        Width = 90
      end
      item
        Caption = 'Cancelamento'
        Width = 90
      end
      item
        Caption = 'Valor Total'
        Width = 120
      end>
    GridLines = True
    ReadOnly = True
    RowSelect = True
    TabOrder = 2
    ViewStyle = vsReport
    OnChange = lvResultadoChange
  end
end
