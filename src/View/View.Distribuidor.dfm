inherited FrmDistribuidor: TFrmDistribuidor
  Caption = 'Cadastro de Distribuidores'
  StyleElements = [seFont, seClient, seBorder]
  TextHeight = 15
  inherited PnlTop: TPanel
    StyleElements = [seFont, seClient, seBorder]
    inherited LblTitulo: TLabel
      Width = 237
      Caption = 'Cadastro de Distribuidores'
      StyleElements = [seFont, seClient, seBorder]
      ExplicitWidth = 237
    end
  end
  inherited PnlBotoes: TPanel
    StyleElements = [seFont, seClient, seBorder]
  end
  inherited PageControlPrincipal: TPageControl
    inherited TabConsulta: TTabSheet
      inherited PnlFiltro: TPanel
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 772
        inherited LblPesquisa: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited EdtPesquisa: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited DBGridConsulta: TDBGrid
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'C'#243'digo'
            Width = 60
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'NOME'
            Title.Caption = 'Nome do Distribuidor'
            Width = 450
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'CNPJ'
            Width = 180
            Visible = True
          end>
      end
    end
    inherited TabDados: TTabSheet
      object LblId: TLabel
        Left = 20
        Top = 20
        Width = 42
        Height = 15
        Caption = 'Codigo:'
      end
      object LblNome: TLabel
        Left = 20
        Top = 80
        Width = 118
        Height = 15
        Caption = 'Nome do Distribuidor:'
      end
      object LblCnpj: TLabel
        Left = 20
        Top = 140
        Width = 30
        Height = 15
        Caption = 'CNPJ:'
      end
      object EdtId: TEdit
        Left = 20
        Top = 40
        Width = 100
        Height = 23
        Color = clBtnFace
        Enabled = False
        TabOrder = 0
      end
      object EdtNome: TEdit
        Left = 20
        Top = 100
        Width = 500
        Height = 23
        TabOrder = 1
      end
      object EdtCnpj: TEdit
        Left = 20
        Top = 160
        Width = 250
        Height = 23
        TabOrder = 2
      end
    end
  end
end
