inherited frmCadastroProdutores: TfrmCadastroProdutores
  Caption = 'Cadastro de Produtores'
  Visible = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  inherited PageControl: TPageControl
    ActivePage = tbsManutencao
    inherited tbsConsulta: TTabSheet
      ExplicitLeft = 7
      ExplicitTop = 7
      ExplicitWidth = 621
      ExplicitHeight = 205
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
            FieldName = 'id'
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome'
            Title.Caption = 'Descri'#231#227'o'
            Width = 440
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'cpf_cnpj'
            Title.Caption = 'CPF / CNPJ'
            Width = 130
            Visible = True
          end>
      end
    end
    inherited tbsManutencao: TTabSheet
      ExplicitLeft = 4
      ExplicitTop = 4
      ExplicitWidth = 627
      ExplicitHeight = 211
      object gpbDadosProdutor: TGroupBox
        Left = 3
        Top = 3
        Width = 438
        Height = 205
        Caption = 'Dados do Produtor'
        TabOrder = 0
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
        object lblCPFCNPJ: TLabel
          Left = 16
          Top = 87
          Width = 68
          Height = 16
          Caption = 'CPF / CNPJ:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object lblNome: TLabel
          Left = 133
          Top = 31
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
        object edtCodigo: TEdit
          Left = 16
          Top = 52
          Width = 107
          Height = 21
          TabOrder = 0
        end
        object edtCPFCNPJ: TEdit
          Left = 16
          Top = 108
          Width = 107
          Height = 21
          TabOrder = 1
          OnExit = edtCPFCNPJExit
        end
        object edtNomeProdutor: TEdit
          Left = 133
          Top = 52
          Width = 257
          Height = 21
          TabOrder = 2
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
      object ToolButton1: TToolButton
        Left = 373
        Top = 0
        Width = 8
        Caption = 'ToolButton1'
        ImageIndex = 0
        Style = tbsSeparator
      end
      object btnRelacDistribuidor: TButton
        Left = 381
        Top = 0
        Width = 108
        Height = 59
        Caption = 'Relac. Distribuidores'
        TabOrder = 5
        OnClick = btnRelacDistribuidorClick
      end
    end
  end
end
