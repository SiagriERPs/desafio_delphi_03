object FrmProdutor: TFrmProdutor
  Left = 0
  Top = 0
  Caption = 'Cadastro de Produtores e Limites de Cr'#233'dito'
  ClientHeight = 600
  ClientWidth = 980
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object pnlRodape: TPanel
    Left = 0
    Top = 555
    Width = 980
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 0
    object btnNovo: TButton
      Left = 16
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnEditar: TButton
      Left = 107
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Editar'
      TabOrder = 1
      OnClick = btnEditarClick
    end
    object btnSalvar: TButton
      Left = 198
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Gravar'
      TabOrder = 2
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 289
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Cancelar'
      TabOrder = 3
      OnClick = btnCancelarClick
    end
    object btnExcluir: TButton
      Left = 380
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Excluir'
      TabOrder = 4
      OnClick = btnExcluirClick
    end
    object btnFechar: TButton
      Left = 879
      Top = 8
      Width = 85
      Height = 30
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      TabOrder = 5
      OnClick = btnFecharClick
    end
  end
  object pnlLista: TPanel
    Left = 0
    Top = 0
    Width = 360
    Height = 555
    Align = alLeft
    BevelOuter = bvNone
    TabOrder = 1
    object pnlPesquisa: TPanel
      Left = 0
      Top = 0
      Width = 360
      Height = 52
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblPesquisar: TLabel
        Left = 12
        Top = 6
        Width = 107
        Height = 15
        Caption = 'Pesquisar Produtor:'
      end
      object edtPesquisa: TEdit
        Left = 12
        Top = 24
        Width = 336
        Height = 23
        TabOrder = 0
        OnChange = edtPesquisaChange
      end
    end
    object gridProdutores: TStringGrid
      Left = 0
      Top = 52
      Width = 360
      Height = 503
      Align = alClient
      ColCount = 4
      ColWidths = (
        40
        150
        45
        105)
      DefaultRowHeight = 22
      FixedCols = 0
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
      TabOrder = 1
      OnDblClick = gridProdutoresDblClick
      OnSelectCell = gridProdutoresSelectCell
    end
  end
  object splDivisao: TSplitter
    Left = 360
    Top = 0
    Width = 6
    Height = 555
    Cursor = crHSplit
    Align = alLeft
  end
  object pnlDados: TPanel
    Left = 366
    Top = 0
    Width = 614
    Height = 555
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object grpIdentificacao: TGroupBox
      Left = 8
      Top = 4
      Width = 598
      Height = 135
      Anchors = [akLeft, akTop, akRight]
      Caption = ' Identifica'#231#227'o do Produtor '
      TabOrder = 0
      object lblId: TLabel
        Left = 14
        Top = 22
        Width = 41
        Height = 15
        Caption = 'C'#243'digo:'
      end
      object lblNome: TLabel
        Left = 90
        Top = 22
        Width = 101
        Height = 15
        Caption = 'Nome do Produtor:'
      end
      object lblTipo: TLabel
        Left = 14
        Top = 75
        Width = 26
        Height = 15
        Caption = 'Tipo:'
      end
      object lblDocumento: TLabel
        Left = 160
        Top = 75
        Width = 24
        Height = 15
        Caption = 'CPF:'
      end
      object edtId: TEdit
        Left = 14
        Top = 40
        Width = 65
        Height = 23
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 0
      end
      object edtNome: TEdit
        Left = 90
        Top = 40
        Width = 494
        Height = 23
        Anchors = [akLeft, akTop, akRight]
        MaxLength = 100
        TabOrder = 1
      end
      object cbxTipo: TComboBox
        Left = 14
        Top = 93
        Width = 135
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 2
        Text = 'Pessoa F'#237'sica'
        OnChange = cbxTipoChange
        Items.Strings = (
          'Pessoa F'#237'sica'
          'Pessoa Jur'#237'dica')
      end
      object edtDocumento: TEdit
        Left = 160
        Top = 93
        Width = 200
        Height = 23
        MaxLength = 18
        CharCase = ecUpperCase
        TabOrder = 3
        OnExit = edtDocumentoExit
      end
    end
    object grpLimites: TGroupBox
      Left = 8
      Top = 145
      Width = 598
      Height = 402
      Anchors = [akLeft, akTop, akRight, akBottom]
      Caption = ' Limites de Cr'#233'dito por Distribuidor '
      TabOrder = 1
      object pnlAdicionarLimite: TPanel
        Left = 2
        Top = 17
        Width = 594
        Height = 55
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblDistribuidor: TLabel
          Left = 10
          Top = 6
          Width = 64
          Height = 15
          Caption = 'Distribuidor:'
        end
        object lblValorLimite: TLabel
          Left = 250
          Top = 6
          Width = 117
          Height = 15
          Caption = 'Limite de Cr'#233'dito (R$):'
        end
        object cbxDistribuidor: TComboBox
          Left = 10
          Top = 24
          Width = 230
          Height = 23
          Style = csDropDownList
          TabOrder = 0
        end
        object edtValorLimite: TEdit
          Left = 250
          Top = 24
          Width = 120
          Height = 23
          TabOrder = 1
          OnExit = edtValorLimiteExit
          OnKeyPress = edtValorLimiteKeyPress
        end
        object btnSalvarLimite: TButton
          Left = 380
          Top = 23
          Width = 95
          Height = 25
          Caption = 'Definir Limite'
          TabOrder = 2
          OnClick = btnSalvarLimiteClick
        end
        object btnRemoverLimite: TButton
          Left = 485
          Top = 23
          Width = 95
          Height = 25
          Caption = 'Remover Limite'
          TabOrder = 3
          OnClick = btnRemoverLimiteClick
        end
      end
      object gridLimites: TStringGrid
        Left = 2
        Top = 72
        Width = 594
        Height = 328
        Align = alClient
        ColCount = 4
        ColWidths = (
          55
          200
          130
          140)
        DefaultRowHeight = 22
        FixedCols = 0
        RowCount = 2
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
        TabOrder = 1
      end
    end
  end
end
