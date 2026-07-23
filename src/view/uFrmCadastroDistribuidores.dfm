inherited frmCadastroDistribuidores: TfrmCadastroDistribuidores
  Caption = 'Cadastro de Distribuidores'
  Visible = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  inherited PageControl: TPageControl
    ActivePage = tbsManutencao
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
            FieldName = 'id'
            Visible = False
          end
          item
            Expanded = False
            FieldName = 'nome'
            Title.Caption = 'Nome/Raz'#227'o Social'
            Width = 400
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'cnpj'
            Title.Caption = 'CNPJ'
            Width = 150
            Visible = True
          end>
      end
    end
    inherited tbsManutencao: TTabSheet
      object grpDadosDistribuidor: TGroupBox
        Left = 3
        Top = -1
        Width = 291
        Height = 205
        Caption = 'Dados do Distribuidor'
        TabOrder = 0
        object lblCNPJ: TLabel
          Left = 144
          Top = 24
          Width = 33
          Height = 16
          Caption = 'CNPJ:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object lblNomeRazaoSocial: TLabel
          Left = 16
          Top = 87
          Width = 124
          Height = 16
          Caption = 'Nome / Raz'#227'o Social:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Tahoma'
          Font.Style = []
          ParentFont = False
        end
        object lblCodigo: TLabel
          Left = 16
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
        object edtCNPJ: TEdit
          Left = 144
          Top = 46
          Width = 135
          Height = 21
          TabOrder = 0
          OnExit = edtCNPJExit
        end
        object edtNomeRazaoSocial: TEdit
          Left = 16
          Top = 109
          Width = 263
          Height = 21
          TabOrder = 1
        end
        object edtCodigo: TEdit
          Left = 16
          Top = 46
          Width = 81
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
    end
  end
  inherited dsGrid: TDataSource
    Left = 240
    Top = 200
  end
end
