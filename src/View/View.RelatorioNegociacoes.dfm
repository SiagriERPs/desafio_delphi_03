object FrmRelatorioNegociacoes: TFrmRelatorioNegociacoes
  Left = 0
  Top = 0
  Caption = 'Relatorio de Negociacoes'
  ClientHeight = 580
  ClientWidth = 1000
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  TextHeight = 15
  object PnlTop: TPanel
    Left = 0
    Top = 0
    Width = 1000
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 998
    object LblTitulo: TLabel
      Left = 20
      Top = 10
      Width = 225
      Height = 25
      Caption = 'Relatorio de Negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblSubtitulo: TLabel
      Left = 20
      Top = 36
      Width = 241
      Height = 15
      Caption = 'Controle e acompanhamento de negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14408667
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object PnlBotoes: TPanel
    Left = 0
    Top = 525
    Width = 1000
    Height = 55
    Align = alBottom
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 1
    ExplicitTop = 517
    ExplicitWidth = 998
    DesignSize = (
      1000
      55)
    object BtnImprimir: TBitBtn
      Left = 20
      Top = 10
      Width = 120
      Height = 35
      Caption = '&Imprimir'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnImprimirClick
    end
    object BtnFechar: TBitBtn
      Left = 888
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
      TabOrder = 1
      OnClick = BtnFecharClick
      ExplicitLeft = 886
    end
  end
  object PnlFiltrosAplicados: TPanel
    Left = 0
    Top = 60
    Width = 1000
    Height = 35
    Align = alTop
    BevelOuter = bvNone
    Color = 15132390
    ParentBackground = False
    TabOrder = 2
    ExplicitWidth = 998
    object LblFiltros: TLabel
      Left = 20
      Top = 10
      Width = 87
      Height = 15
      Caption = 'Filtros aplicados:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
    end
  end
  object DBGridRelatorio: TDBGrid
    Left = 0
    Top = 95
    Width = 1000
    Height = 385
    Align = alClient
    DataSource = DataSourceRelatorio
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
    ParentFont = False
    ReadOnly = True
    TabOrder = 3
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = [fsBold]
    Columns = <
      item
        Expanded = False
        FieldName = 'ID_CONTRATO'
        Title.Caption = 'Contrato'
        Width = 65
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PRODUTOR_NOME'
        Title.Caption = 'Nome do Produtor'
        Width = 190
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DISTRIBUIDOR_NOME'
        Title.Caption = 'Nome do Distribuidor'
        Width = 180
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'STATUS'
        Title.Caption = 'Status'
        Width = 90
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_CADASTRO'
        Title.Caption = 'Data Cadastro'
        Width = 95
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_APROVACAO'
        Title.Caption = 'Data Aprova'#231#227'o'
        Width = 95
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_CONCLUSAO'
        Title.Caption = 'Data Conclus'#227'o'
        Width = 95
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_CANCELAMENTO'
        Title.Caption = 'Data Canc.'
        Width = 85
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'VALOR_TOTAL'
        Title.Alignment = taRightJustify
        Title.Caption = 'Valor Total'
        Width = 100
        Visible = True
      end>
  end
  object PnlTotalizador: TPanel
    Left = 0
    Top = 480
    Width = 1000
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    Color = clGainsboro
    ParentBackground = False
    TabOrder = 4
    ExplicitTop = 472
    ExplicitWidth = 998
    DesignSize = (
      1000
      45)
    object LblTotalContratos: TLabel
      Left = 20
      Top = 13
      Width = 129
      Height = 17
      Caption = 'Total de Contratos: 0'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblTotalValor: TLabel
      Left = 698
      Top = 11
      Width = 144
      Height = 21
      Anchors = [akTop, akRight]
      Caption = 'Valor Total: R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ExplicitLeft = 700
    end
  end
  object DataSourceRelatorio: TDataSource
    DataSet = MemTableRelatorio
    Left = 464
    Top = 264
  end
  object MemTableRelatorio: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 568
    Top = 264
  end
  object PrintDialog: TPrintDialog
    Left = 664
    Top = 264
  end
end
