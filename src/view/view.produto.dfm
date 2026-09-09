object FrmProduto: TFrmProduto
  Left = 0
  Top = 0
  Caption = 'Cadastro de Produtos'
  ClientHeight = 500
  ClientWidth = 840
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
    Top = 455
    Width = 840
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
      Left = 739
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
    Width = 380
    Height = 455
    Align = alLeft
    BevelOuter = bvNone
    TabOrder = 1
    object pnlPesquisa: TPanel
      Left = 0
      Top = 0
      Width = 380
      Height = 52
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblPesquisar: TLabel
        Left = 12
        Top = 6
        Width = 99
        Height = 15
        Caption = 'Pesquisar Produto:'
      end
      object edtPesquisa: TEdit
        Left = 12
        Top = 24
        Width = 356
        Height = 23
        TabOrder = 0
        OnChange = edtPesquisaChange
      end
    end
    object gridProdutos: TStringGrid
      Left = 0
      Top = 52
      Width = 380
      Height = 403
      Align = alClient
      ColCount = 3
      ColWidths = (
        45
        210
        105)
      DefaultRowHeight = 22
      FixedCols = 0
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
      TabOrder = 1
      OnDblClick = gridProdutosDblClick
      OnSelectCell = gridProdutosSelectCell
    end
  end
  object splDivisao: TSplitter
    Left = 380
    Top = 0
    Width = 6
    Height = 455
    Cursor = crHSplit
    Align = alLeft
  end
  object pnlDados: TPanel
    Left = 386
    Top = 0
    Width = 454
    Height = 455
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object grpDados: TGroupBox
      Left = 8
      Top = 4
      Width = 438
      Height = 443
      Anchors = [akLeft, akTop, akRight, akBottom]
      Caption = ' Dados do Produto '
      TabOrder = 0
      object lblId: TLabel
        Left = 16
        Top = 24
        Width = 41
        Height = 15
        Caption = 'C'#243'digo:'
      end
      object lblNome: TLabel
        Left = 16
        Top = 76
        Width = 99
        Height = 15
        Caption = 'Nome do Produto:'
      end
      object lblPrecoVenda: TLabel
        Left = 16
        Top = 132
        Width = 107
        Height = 15
        Caption = 'Pre'#231'o de Venda (R$):'
      end
      object edtId: TEdit
        Left = 16
        Top = 42
        Width = 80
        Height = 23
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 0
      end
      object edtNome: TEdit
        Left = 16
        Top = 94
        Width = 406
        Height = 23
        Anchors = [akLeft, akTop, akRight]
        MaxLength = 100
        TabOrder = 1
      end
      object edtPrecoVenda: TEdit
        Left = 16
        Top = 150
        Width = 150
        Height = 23
        TabOrder = 2
        OnExit = edtPrecoVendaExit
        OnKeyPress = edtPrecoVendaKeyPress
      end
    end
  end
end
