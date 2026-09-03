object FrmConsultaNegociacoes: TFrmConsultaNegociacoes
  Left = 0
  Top = 0
  Caption = 'Consulta de Negociacoes'
  ClientHeight = 600
  ClientWidth = 950
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object PnlTop: TPanel
    Left = 0
    Top = 0
    Width = 950
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 948
    object LblTitulo: TLabel
      Left = 20
      Top = 15
      Width = 222
      Height = 25
      Caption = 'Consulta de Negociacoes'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object PnlFiltros: TGroupBox
    Left = 0
    Top = 55
    Width = 950
    Height = 115
    Align = alTop
    Caption = ' Filtros de Pesquisa '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    ExplicitWidth = 948
    object LblProdutor: TLabel
      Left = 20
      Top = 22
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
    object LblDistribuidor: TLabel
      Left = 330
      Top = 22
      Width = 65
      Height = 15
      Caption = 'Distribuidor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblStatus: TLabel
      Left = 640
      Top = 22
      Width = 35
      Height = 15
      Caption = 'Status:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataIni: TLabel
      Left = 140
      Top = 75
      Width = 42
      Height = 15
      Caption = 'A partir:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataFim: TLabel
      Left = 290
      Top = 75
      Width = 21
      Height = 15
      Caption = 'Ate:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object CmbProdutor: TComboBox
      Left = 20
      Top = 40
      Width = 290
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object CmbDistribuidor: TComboBox
      Left = 330
      Top = 40
      Width = 290
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
    end
    object CmbStatus: TComboBox
      Left = 640
      Top = 40
      Width = 150
      Height = 23
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
    end
    object ChkFiltrarPeriodo: TCheckBox
      Left = 20
      Top = 75
      Width = 110
      Height = 17
      Caption = 'Filtrar Periodo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnClick = ChkFiltrarPeriodoClick
    end
    object DtDataIni: TDateTimePicker
      Left = 190
      Top = 72
      Width = 90
      Height = 23
      Date = 46266.000000000000000000
      Time = 0.435773124998377200
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
    end
    object DtDataFim: TDateTimePicker
      Left = 320
      Top = 72
      Width = 90
      Height = 23
      Date = 46266.000000000000000000
      Time = 0.435773124998377200
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
    end
    object BtnFiltrar: TBitBtn
      Left = 640
      Top = 70
      Width = 110
      Height = 28
      Caption = 'Pesquisar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 6
      OnClick = BtnFiltrarClick
    end
    object BtnLimparFiltros: TBitBtn
      Left = 760
      Top = 70
      Width = 90
      Height = 28
      Caption = 'Limpar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 7
      OnClick = BtnLimparFiltrosClick
    end
  end
  object DBGridNegociacoes: TDBGrid
    Left = 0
    Top = 170
    Width = 950
    Height = 375
    Align = alClient
    DataSource = DataSourceNegociacoes
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
    ReadOnly = True
    TabOrder = 2
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    OnDblClick = DBGridNegociacoesDblClick
    Columns = <
      item
        Expanded = False
        FieldName = 'ID'
        Title.Caption = 'Contrato'
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PRODUTOR_NOME'
        Title.Caption = 'Produtor'
        Width = 280
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DISTRIBUIDOR_NOME'
        Title.Caption = 'Distribuidor'
        Width = 250
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'STATUS'
        Title.Caption = 'Status'
        Width = 110
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'VALOR_TOTAL'
        Title.Alignment = taRightJustify
        Title.Caption = 'Valor Total'
        Width = 120
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_CADASTRO'
        Title.Caption = 'Data Cadastro'
        Width = 90
        Visible = True
      end>
  end
  object PnlBotoes: TPanel
    Left = 0
    Top = 545
    Width = 950
    Height = 55
    Align = alBottom
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 3
    ExplicitTop = 537
    ExplicitWidth = 948
    DesignSize = (
      950
      55)
    object BtnNovaNegociacao: TBitBtn
      Left = 15
      Top = 10
      Width = 140
      Height = 35
      Caption = '+ &Nova Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnNovaNegociacaoClick
    end
    object BtnAbrirNegociacao: TBitBtn
      Left = 165
      Top = 10
      Width = 130
      Height = 35
      Caption = 'Visualizar/Editar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = BtnAbrirNegociacaoClick
    end
    object BtnAlterarStatus: TBitBtn
      Left = 305
      Top = 10
      Width = 130
      Height = 35
      Caption = 'Alterar Status'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = BtnAlterarStatusClick
    end
    object BtnImprimirRelatorio: TBitBtn
      Left = 445
      Top = 10
      Width = 140
      Height = 35
      Caption = '&Imprimir Relat'#243'rio'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = BtnImprimirRelatorioClick
    end
    object BtnFechar: TBitBtn
      Left = 841
      Top = 10
      Width = 90
      Height = 35
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = BtnFecharClick
      ExplicitLeft = 839
    end
  end
  object DataSourceNegociacoes: TDataSource
    DataSet = MemTableNegociacoes
    Left = 448
    Top = 328
  end
  object MemTableNegociacoes: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 560
    Top = 328
  end
end
