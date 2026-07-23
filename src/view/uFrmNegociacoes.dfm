inherited frmNegociacoesContratos: TfrmNegociacoesContratos
  Caption = 'Negocia'#231#245'es de Contratos'
  ClientHeight = 516
  ClientWidth = 995
  Visible = False
  OnCreate = FormCreate
  ExplicitWidth = 1011
  ExplicitHeight = 555
  PixelsPerInch = 96
  TextHeight = 13
  inherited PageControl: TPageControl
    Width = 995
    Height = 454
    ExplicitWidth = 995
    ExplicitHeight = 454
    inherited tbsConsulta: TTabSheet
      ExplicitWidth = 981
      ExplicitHeight = 440
      inherited pnlPesquisar: TPanel
        Width = 981
        Height = 33
        ExplicitWidth = 981
        ExplicitHeight = 33
        inherited lblPesquisar: TLabel
          Top = 8
          ExplicitTop = 8
        end
        inherited btnPesquisar: TButton
          Top = 8
          OnClick = btnPesquisarClick
          ExplicitTop = 8
        end
        inherited edtPesquisar: TEdit
          Top = 8
          ExplicitTop = 8
        end
      end
      inherited DBGrid: TDBGrid
        Top = 39
        Width = 981
        Height = 401
        DataSource = dsGrid
        Columns = <
          item
            Expanded = False
            FieldName = 'id'
            ReadOnly = True
            Title.Caption = 'C'#243'digo'
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'id_produto'
            ReadOnly = True
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'codigo_negociacao'
            ReadOnly = True
            Title.Caption = 'C'#243'digo'
            Width = 70
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'id_produtor'
            ReadOnly = True
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome_produto'
            ReadOnly = True
            Title.Caption = 'Produto'
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome_produtor'
            ReadOnly = True
            Title.Caption = 'Produtor'
            Width = 150
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'id_distribuidor'
            ReadOnly = True
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome_distribuidor'
            ReadOnly = True
            Title.Caption = 'Distribuidor'
            Width = 150
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'limite_credito'
            ReadOnly = True
            Title.Caption = 'Limite Cr'#233'dito'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'valor_total_negoc'
            Title.Caption = 'Valor Total'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'status'
            ReadOnly = True
            Title.Caption = 'Status'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'data_cadastro'
            ReadOnly = True
            Title.Caption = 'Dt. Cadastro'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'data_aprovacao'
            ReadOnly = True
            Title.Caption = 'Dt. Aprova'#231#227'o'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'data_conclusao'
            ReadOnly = True
            Title.Caption = 'Dt. Conclus'#227'o'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'data_cancelamento'
            ReadOnly = True
            Title.Caption = 'Dt. Cancelamento'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'preco_venda'
            ReadOnly = True
            Title.Caption = 'Pre'#231'o Venda'
            Visible = False
          end>
      end
    end
    inherited tbsManutencao: TTabSheet
      ExplicitWidth = 987
      ExplicitHeight = 446
      object pnlNegociacoes: TPanel
        Left = 0
        Top = 18
        Width = 987
        Height = 428
        Align = alBottom
        BevelOuter = bvNone
        TabOrder = 0
        object gpbDadosGerais: TGroupBox
          Left = 0
          Top = 0
          Width = 521
          Height = 137
          Caption = 'Dados Gerais'
          TabOrder = 0
          object lblCodigo: TLabel
            Left = 17
            Top = 24
            Width = 44
            Height = 16
            Caption = 'C'#243'digo:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblNomeDistribuidor: TLabel
            Left = 122
            Top = 73
            Width = 125
            Height = 16
            Caption = 'Nome do Distribuidor:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblNomeProdutor: TLabel
            Left = 122
            Top = 24
            Width = 109
            Height = 16
            Caption = 'Nome do Produtor:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblStatus: TLabel
            Left = 17
            Top = 73
            Width = 41
            Height = 16
            Caption = 'Status:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblLimiteCredito: TLabel
            Left = 334
            Top = 73
            Width = 131
            Height = 16
            Caption = 'Limite de Cr'#233'dito (R$):'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object cmbProdutores: TComboBox
            Left = 122
            Top = 46
            Width = 202
            Height = 21
            TabOrder = 0
            OnSelect = cmbProdutoresSelect
          end
          object cmbDistribuidores: TComboBox
            Left = 122
            Top = 95
            Width = 202
            Height = 21
            TabOrder = 1
            OnSelect = cmbDistribuidoresSelect
          end
          object edtCodigo: TEdit
            Left = 16
            Top = 46
            Width = 100
            Height = 21
            Enabled = False
            TabOrder = 2
          end
          object edtStatus: TEdit
            Left = 17
            Top = 95
            Width = 99
            Height = 21
            Enabled = False
            TabOrder = 3
          end
          object edtLimiteCredito: TEdit
            Left = 333
            Top = 94
            Width = 132
            Height = 21
            Enabled = False
            TabOrder = 4
          end
        end
        object gpbItensNegociacao: TGroupBox
          Left = 0
          Top = 143
          Width = 987
          Height = 285
          Align = alBottom
          Caption = 'Itens da Negocia'#231#227'o'
          TabOrder = 1
          object lnlProduto: TLabel
            Left = 17
            Top = 24
            Width = 49
            Height = 16
            Caption = 'Produto:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblPrecoVenda: TLabel
            Left = 238
            Top = 24
            Width = 77
            Height = 16
            Caption = 'Pre'#231'o Venda:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object spbRemoverItem: TSpeedButton
            Left = 415
            Top = 39
            Width = 31
            Height = 30
            Caption = '-'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -29
            Font.Name = 'Tahoma'
            Font.Style = []
            Layout = blGlyphBottom
            ParentFont = False
            OnClick = spbRemoverItemClick
          end
          object spbAidiconarItem: TSpeedButton
            Left = 378
            Top = 39
            Width = 31
            Height = 30
            Caption = '+'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -16
            Font.Name = 'Tahoma'
            Font.Style = []
            Layout = blGlyphBottom
            ParentFont = False
            OnClick = spbAidiconarItemClick
          end
          object pnlTotalNegociacao: TPanel
            Left = 2
            Top = 242
            Width = 983
            Height = 41
            Align = alBottom
            BevelOuter = bvNone
            TabOrder = 0
            object lblTotalNegociacao: TLabel
              Left = 15
              Top = 12
              Width = 188
              Height = 16
              Caption = 'Valor Total de Negocia'#231#227'o (R$): '
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -13
              Font.Name = 'Tahoma'
              Font.Style = []
              ParentFont = False
            end
          end
          object dbGridItens: TDBGrid
            Left = 2
            Top = 74
            Width = 983
            Height = 168
            Align = alBottom
            DataSource = dsItens
            TabOrder = 1
            TitleFont.Charset = DEFAULT_CHARSET
            TitleFont.Color = clWindowText
            TitleFont.Height = -11
            TitleFont.Name = 'Tahoma'
            TitleFont.Style = []
            Columns = <
              item
                Expanded = False
                FieldName = 'id'
                Visible = False
              end
              item
                Expanded = False
                FieldName = 'nome'
                Title.Caption = 'Produto'
                Width = 300
                Visible = True
              end
              item
                Expanded = False
                FieldName = 'preco_venda'
                Title.Caption = 'Pre'#231'o de Venda'
                Width = 150
                Visible = True
              end>
          end
          object cmbProdutos: TComboBox
            Left = 16
            Top = 44
            Width = 203
            Height = 21
            TabOrder = 2
            OnEnter = cmbProdutosEnter
            OnSelect = cmbProdutosSelect
          end
          object edtPrecoVenda: TEdit
            Left = 238
            Top = 44
            Width = 121
            Height = 21
            Enabled = False
            TabOrder = 3
          end
        end
        object grpInformacoesData: TGroupBox
          Left = 527
          Top = 0
          Width = 290
          Height = 137
          Caption = 'Informa'#231#245'es Data'
          TabOrder = 2
          object ldlDataCadastro: TLabel
            Left = 16
            Top = 24
            Width = 86
            Height = 16
            Caption = 'Data Cadastro:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblDataAprovacao: TLabel
            Left = 148
            Top = 24
            Width = 95
            Height = 16
            Caption = 'Data Aprova'#231#227'o:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblDataConclusao: TLabel
            Left = 16
            Top = 73
            Width = 93
            Height = 16
            Caption = 'Data Conclus'#227'o:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblDataCancelamento: TLabel
            Left = 148
            Top = 73
            Width = 116
            Height = 16
            Caption = 'Data Cancelamento:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object edtDataCadastro: TEdit
            Left = 16
            Top = 46
            Width = 121
            Height = 21
            Enabled = False
            TabOrder = 0
          end
          object edtDataAprovacao: TEdit
            Left = 148
            Top = 46
            Width = 121
            Height = 21
            Enabled = False
            TabOrder = 1
          end
          object edtdataConclusao: TEdit
            Left = 16
            Top = 95
            Width = 121
            Height = 21
            Enabled = False
            TabOrder = 2
          end
          object edtDataCancelamento: TEdit
            Left = 148
            Top = 95
            Width = 121
            Height = 21
            Enabled = False
            TabOrder = 3
          end
        end
      end
    end
  end
  inherited pnlBotoes: TPanel
    Width = 995
    ExplicitWidth = 995
    inherited tlbBotoes: TToolBar
      Width = 995
      ButtonWidth = 68
      ExplicitWidth = 995
      inherited btnExcluir: TButton
        OnClick = btnExcluirClick
      end
      inherited btnGravar: TButton
        OnClick = btnGravarClick
      end
      inherited btnCancelar: TButton
        OnClick = btnCancelarClick
      end
      object ToolButton1: TToolButton
        Left = 373
        Top = 0
        Width = 8
        Caption = 'ToolButton1'
        ImageIndex = 0
        Style = tbsSeparator
      end
      object Button1: TButton
        Left = 381
        Top = 0
        Width = 75
        Height = 59
        Caption = 'Alt. Status'
        TabOrder = 5
        OnClick = Button1Click
      end
    end
  end
  inherited dsGrid: TDataSource
    Left = 352
    Top = 368
  end
  object dsItens: TDataSource
    Left = 436
    Top = 379
  end
end
