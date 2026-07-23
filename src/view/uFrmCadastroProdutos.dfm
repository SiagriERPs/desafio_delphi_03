inherited frmCadastroProdutos: TfrmCadastroProdutos
  Caption = 'Cadastro de Produtos'
  Visible = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  inherited PageControl: TPageControl
    inherited tbsConsulta: TTabSheet
      inherited pnlPesquisar: TPanel
        inherited btnPesquisar: TButton
          OnClick = btnPesquisarClick
        end
      end
      inherited DBGrid: TDBGrid
        DataSource = dsGrid
        Columns = <
          item
            Expanded = False
            FieldName = 'Id'
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome_produto'
            Title.Caption = 'Descri'#231#227'o'
            Width = 400
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'preco_venda'
            Title.Caption = 'Pre'#231'o de Venda'
            Width = 100
            Visible = True
          end>
      end
    end
    inherited tbsManutencao: TTabSheet
      object gpbProduto: TGroupBox
        Left = 0
        Top = 3
        Width = 329
        Height = 203
        Caption = 'Dados do Porduto'
        TabOrder = 0
        object lblNome: TLabel
          Left = 16
          Top = 83
          Width = 64
          Height = 16
          Caption = 'Descri'#231#227'o: '
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object lblPrecoVenda: TLabel
          Left = 138
          Top = 30
          Width = 95
          Height = 16
          Caption = 'Pre'#231'o de Venda:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object lblCodigo: TLabel
          Left = 16
          Top = 31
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
        object edtDescricao: TEdit
          Left = 16
          Top = 105
          Width = 289
          Height = 21
          TabOrder = 0
        end
        object edtPrecoVenda: TEdit
          Left = 138
          Top = 52
          Width = 95
          Height = 21
          TabOrder = 1
          OnKeyPress = edtPrecoVendaKeyPress
        end
        object edtCodigo: TEdit
          Left = 16
          Top = 52
          Width = 81
          Height = 21
          TabOrder = 2
          OnKeyPress = edtPrecoVendaKeyPress
        end
      end
    end
  end
  inherited pnlBotoes: TPanel
    inherited tlbBotoes: TToolBar
      inherited btnExcluir: TButton
        OnClick = btnExcluirClick
      end
      inherited btnGravar: TButton
        OnClick = btnGravarClick
      end
      inherited btnCancelar: TButton
        OnClick = btnCancelarClick
      end
    end
  end
  inherited dsGrid: TDataSource
    Left = 272
    Top = 216
  end
end
