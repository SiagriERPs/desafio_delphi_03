inherited FrmProduto: TFrmProduto
  Caption = 'Cadastro de Produtos'
  StyleElements = [seFont, seClient, seBorder]
  TextHeight = 15
  inherited PnlTop: TPanel
    StyleElements = [seFont, seClient, seBorder]
    inherited LblTitulo: TLabel
      Width = 194
      Caption = 'Cadastro de Produtos'
      StyleElements = [seFont, seClient, seBorder]
      ExplicitWidth = 194
    end
  end
  inherited PnlBotoes: TPanel
    StyleElements = [seFont, seClient, seBorder]
    ExplicitTop = 457
    ExplicitWidth = 778
  end
  inherited PageControlPrincipal: TPageControl
    inherited TabConsulta: TTabSheet
      inherited PnlFiltro: TPanel
        StyleElements = [seFont, seClient, seBorder]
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
            Title.Caption = 'Codigo'
            Width = 60
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'NOME'
            Title.Caption = 'Nome do Produto'
            Width = 450
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PRECO_VENDA'
            Title.Alignment = taRightJustify
            Title.Caption = 'Preco de Venda'
            Width = 160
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
        Width = 99
        Height = 15
        Caption = 'Nome do Produto:'
      end
      object LblPrecoVenda: TLabel
        Left = 20
        Top = 140
        Width = 108
        Height = 15
        Caption = 'Preco de Venda (R$):'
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
      object EdtPrecoVenda: TEdit
        Left = 20
        Top = 160
        Width = 180
        Height = 23
        Alignment = taRightJustify
        TabOrder = 2
      end
    end
  end
end
