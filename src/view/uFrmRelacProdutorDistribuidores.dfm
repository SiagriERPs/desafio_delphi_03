inherited frmRelacProdutorDistribuidores: TfrmRelacProdutorDistribuidores
  Caption = 'Relacionamento de Produtor com Distrtribuidores'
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
            FieldName = 'nome_produtor'
            Title.Caption = 'Produtor'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'nome_distribuidor'
            Title.Caption = 'Distribuidor'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'limite_credito'
            Title.Caption = 'Limite de Cr'#233'ditos'
            Width = 100
            Visible = True
          end>
      end
    end
    inherited tbsManutencao: TTabSheet
      object gpbRelacionamento: TGroupBox
        Left = 0
        Top = -1
        Width = 433
        Height = 209
        Caption = 'Relacionamento Produtor e Distribuidores'
        TabOrder = 0
        object lblProdutor: TLabel
          Left = 16
          Top = 24
          Width = 91
          Height = 13
          Caption = 'Nome do Produtor:'
        end
        object Label1: TLabel
          Left = 16
          Top = 77
          Width = 101
          Height = 13
          Caption = 'Nome / Raz'#227'o Social:'
        end
        object lblLimiteCredito: TLabel
          Left = 16
          Top = 134
          Width = 84
          Height = 13
          Caption = 'Limite de Cr'#233'dito:'
        end
        object cmbProdutores: TComboBox
          Left = 16
          Top = 41
          Width = 278
          Height = 21
          TabOrder = 0
        end
        object cmbDistribuidores: TComboBox
          Left = 16
          Top = 96
          Width = 278
          Height = 21
          TabOrder = 1
        end
        object edtLimiteCredito: TEdit
          Left = 16
          Top = 153
          Width = 121
          Height = 21
          TabOrder = 2
          OnExit = edtLimiteCreditoExit
        end
      end
    end
  end
  inherited pnlBotoes: TPanel
    inherited tlbBotoes: TToolBar
      inherited btnEditar: TButton
        Visible = False
      end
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
end
