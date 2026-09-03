object FrmNegociacaoManutencao: TFrmNegociacaoManutencao
  Left = 0
  Top = 0
  Caption = 'Manuten'#231#227'o de Negocia'#231#227'o'
  ClientHeight = 650
  ClientWidth = 900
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
    Width = 900
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 898
    object LblTitulo: TLabel
      Left = 20
      Top = 15
      Width = 248
      Height = 25
      Caption = 'Manuten'#231#227'o de Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object PnlBotoes: TPanel
    Left = 0
    Top = 595
    Width = 900
    Height = 55
    Align = alBottom
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 1
    ExplicitTop = 587
    ExplicitWidth = 898
    DesignSize = (
      900
      55)
    object BtnNovo: TBitBtn
      Left = 15
      Top = 10
      Width = 90
      Height = 35
      Caption = '&Novo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnNovoClick
    end
    object BtnGravar: TBitBtn
      Left = 115
      Top = 10
      Width = 100
      Height = 35
      Caption = '&Gravar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = BtnGravarClick
    end
    object BtnFechar: TBitBtn
      Left = 789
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
      TabOrder = 2
      OnClick = BtnFecharClick
    end
  end
  object PnlCabecalho: TPanel
    Left = 0
    Top = 55
    Width = 900
    Height = 165
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    ExplicitWidth = 898
    object LblCodigo: TLabel
      Left = 20
      Top = 12
      Width = 42
      Height = 15
      Caption = 'C'#243'digo:'
    end
    object LblProdutor: TLabel
      Left = 115
      Top = 12
      Width = 50
      Height = 15
      Caption = 'Produtor:'
    end
    object LblDistribuidor: TLabel
      Left = 460
      Top = 12
      Width = 65
      Height = 15
      Caption = 'Distribuidor:'
    end
    object LblStatus: TLabel
      Left = 780
      Top = 12
      Width = 35
      Height = 15
      Caption = 'Status:'
    end
    object EdtCodigo: TEdit
      Left = 20
      Top = 30
      Width = 80
      Height = 23
      Color = clBtnFace
      Enabled = False
      TabOrder = 0
    end
    object CmbProdutor: TComboBox
      Left = 115
      Top = 30
      Width = 330
      Height = 23
      Style = csDropDownList
      TabOrder = 1
      OnChange = CmbProdutorChange
    end
    object CmbDistribuidor: TComboBox
      Left = 460
      Top = 30
      Width = 300
      Height = 23
      Style = csDropDownList
      TabOrder = 2
      OnChange = CmbDistribuidorChange
    end
    object PnlStatus: TPanel
      Left = 780
      Top = 28
      Width = 105
      Height = 26
      BevelOuter = bvNone
      Caption = 'PENDENTE'
      Color = clOrange
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentBackground = False
      ParentFont = False
      TabOrder = 3
    end
    object PnlResumoCredito: TGroupBox
      Left = 20
      Top = 65
      Width = 865
      Height = 90
      Caption = ' Limite e Situa'#231#227'o de Credito do Produtor com o Distribuidor '
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      object LblLimiteTotal: TLabel
        Left = 25
        Top = 25
        Width = 126
        Height = 15
        Caption = 'Limite Total Concedido:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object LblValorLimiteTotal: TLabel
        Left = 25
        Top = 48
        Width = 61
        Height = 23
        Caption = 'R$ 0,00'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -17
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LblComprometido: TLabel
        Left = 300
        Top = 25
        Width = 117
        Height = 15
        Caption = 'Saldo Comprometido:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object LblValorComprometido: TLabel
        Left = 300
        Top = 48
        Width = 61
        Height = 23
        Caption = 'R$ 0,00'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 3158227
        Font.Height = -17
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LblDisponivel: TLabel
        Left = 600
        Top = 25
        Width = 90
        Height = 15
        Caption = 'Saldo Disponivel:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object LblValorDisponivel: TLabel
        Left = 600
        Top = 48
        Width = 61
        Height = 23
        Caption = 'R$ 0,00'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1733608
        Font.Height = -17
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
  end
  object GrpItens: TGroupBox
    Left = 0
    Top = 220
    Width = 900
    Height = 325
    Align = alClient
    Caption = ' Itens da Negociacao '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 3
    ExplicitWidth = 898
    ExplicitHeight = 317
    object PnlAcoesItens: TPanel
      Left = 2
      Top = 17
      Width = 896
      Height = 60
      Align = alTop
      BevelOuter = bvNone
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      ExplicitWidth = 894
      object LblProduto: TLabel
        Left = 15
        Top = 6
        Width = 46
        Height = 15
        Caption = 'Produto:'
      end
      object LblQtd: TLabel
        Left = 360
        Top = 6
        Width = 65
        Height = 15
        Caption = 'Quantidade:'
      end
      object LblPreco: TLabel
        Left = 465
        Top = 6
        Width = 78
        Height = 15
        Caption = 'Pre'#231'o Unit'#225'rio:'
      end
      object LblSubtotal: TLabel
        Left = 575
        Top = 6
        Width = 47
        Height = 15
        Caption = 'Subtotal:'
      end
      object CmbProduto: TComboBox
        Left = 15
        Top = 26
        Width = 330
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = CmbProdutoChange
      end
      object EdtQtd: TEdit
        Left = 360
        Top = 26
        Width = 90
        Height = 23
        Alignment = taRightJustify
        TabOrder = 1
        Text = '1,00'
        OnExit = EdtQtdExit
      end
      object EdtPreco: TEdit
        Left = 465
        Top = 26
        Width = 95
        Height = 23
        Alignment = taRightJustify
        TabOrder = 2
        Text = '0,00'
        OnExit = EdtPrecoExit
      end
      object EdtSubtotal: TEdit
        Left = 575
        Top = 26
        Width = 105
        Height = 23
        Alignment = taRightJustify
        Color = clBtnFace
        Enabled = False
        TabOrder = 3
        Text = '0,00'
      end
      object BtnAdicionarItem: TBitBtn
        Left = 695
        Top = 25
        Width = 90
        Height = 25
        Caption = '+ Adicionar'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 4
        OnClick = BtnAdicionarItemClick
      end
      object BtnRemoverItem: TBitBtn
        Left = 795
        Top = 25
        Width = 90
        Height = 25
        Caption = '- Remover'
        TabOrder = 5
        OnClick = BtnRemoverItemClick
      end
    end
    object DBGridItens: TDBGrid
      Left = 2
      Top = 77
      Width = 896
      Height = 246
      Align = alClient
      DataSource = DataSourceItens
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
      ParentFont = False
      ReadOnly = True
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = [fsBold]
      Columns = <
        item
          Expanded = False
          FieldName = 'PRODUTO_NOME'
          Title.Caption = 'Produto'
          Width = 400
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'QUANTIDADE'
          Title.Alignment = taRightJustify
          Title.Caption = 'Qtd'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'PRECO_UNITARIO'
          Title.Alignment = taRightJustify
          Title.Caption = 'Pre'#231'o Unit'#225'rio'
          Width = 150
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'VALOR_TOTAL'
          Title.Alignment = taRightJustify
          Title.Caption = 'Total do Item'
          Width = 180
          Visible = True
        end>
    end
  end
  object PnlTotalGeral: TPanel
    Left = 0
    Top = 545
    Width = 900
    Height = 50
    Align = alBottom
    BevelOuter = bvNone
    Color = 15132390
    ParentBackground = False
    TabOrder = 4
    ExplicitTop = 537
    ExplicitWidth = 898
    object LblTotalGeralDesc: TLabel
      Left = 530
      Top = 13
      Width = 160
      Height = 21
      Caption = 'Total da Negocia'#231#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblTotalGeralValor: TLabel
      Left = 700
      Top = 11
      Width = 72
      Height = 28
      Caption = 'R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -20
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object DataSourceItens: TDataSource
    DataSet = MemTableItens
    Left = 448
    Top = 384
  end
  object MemTableItens: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 560
    Top = 384
  end
end
