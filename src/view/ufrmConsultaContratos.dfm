object frmConsultaContratos: TfrmConsultaContratos
  Left = 0
  Top = 0
  Caption = 'Consulta de Contratos / Negocia'#231#245'es'
  ClientHeight = 299
  ClientWidth = 971
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  OnCreate = FormCreate
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object pnlConsultaContratos: TPanel
    Left = 0
    Top = 0
    Width = 971
    Height = 299
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object DBGrid: TDBGrid
      Left = 0
      Top = 56
      Width = 971
      Height = 243
      Align = alBottom
      DataSource = dsGrid
      TabOrder = 0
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
          FieldName = 'id_produtor'
          Visible = False
        end
        item
          Expanded = False
          FieldName = 'id_distribuidor'
          Visible = False
        end
        item
          Expanded = False
          FieldName = 'nome_produtor'
          ImeName = 'id_produtor'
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
          FieldName = 'codigo_negociacao'
          Title.Caption = 'C'#243'digo Contrato'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'status'
          Title.Caption = 'Status'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'valor_total_negoc'
          Title.Caption = 'Valor Total (R$)'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'data_cadastro'
          Title.Caption = 'Dt. Cadastro'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'data_aprovacao'
          Title.Caption = 'Dt. Aprova'#231#227'o'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'data_conclusao'
          Title.Caption = 'Dt. Conclus'#227'o'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'data_cancelamento'
          Title.Caption = 'Dt. Cancelamento'
          Width = 100
          Visible = True
        end>
    end
    object pnlPesquisar: TPanel
      Left = 0
      Top = 0
      Width = 971
      Height = 57
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitLeft = 360
      ExplicitTop = 120
      ExplicitWidth = 545
      object gpbPesquisar: TGroupBox
        Left = 9
        Top = 0
        Width = 422
        Height = 50
        Caption = 'Pesquisar por:'
        TabOrder = 0
        object spbPesquisar: TSpeedButton
          Left = 383
          Top = 15
          Width = 23
          Height = 22
          Glyph.Data = {
            AE060000424DAE06000000000000360000002800000017000000170000000100
            1800000000007806000025160000251600000000000000000000FFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFF767676000000FFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFF777777000000767676FFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFD6D6D6
            D4D4D4FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF777777000000767676FFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFC6C6C61C
            1C1C0000000000000000000000000B0B0BADADADFFFFFF777777000000777777
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FF5B5B5B000000141414A2A2A2DBDBDBDFDFDFACACAC2B2B2B0000001F1F1F00
            0000777777FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFF
            FFFFFFFFFFFF626262000000969696FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFB7B7B70000001F1F1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFFFFFFD6D6D60000008C8C8CFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFB8B8B8000000ADADADFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFF383838000000FFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF2A2A2A0C0C0CFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFF0000008181
            81FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAC
            ACAC000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFF
            F9F9F9000000BDBDBDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFDFDFDF000000D4D4D4FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFDFDFD000000B9B9B9FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDBDBDB000000D6D6D6FFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFF000000747474FFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA1A1A1000000FFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFF4747470000
            00FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF14
            14141C1C1CFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFF
            FFFFFFEAEAEA000000646464FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFF969696000000C6C6C6FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFFFFFFFFFFFF888888000000646464FFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFF8C8C8C0000005B5B5BFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF89898900000000
            0000747474B9B9B9BDBDBD818181000000000000626262FFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFEAEAEA474747000000000000000000000000383838D5D5D5FFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000FFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF9F9F9FFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00
            0000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000000}
          OnClick = spbPesquisarClick
        end
        object cmbPesquisar: TComboBox
          Left = 17
          Top = 16
          Width = 85
          Height = 21
          ItemIndex = 0
          TabOrder = 0
          Text = 'Produtor'
          Items.Strings = (
            'Produtor'
            'Distribuidor')
        end
        object edtPesquisar: TEdit
          Left = 115
          Top = 16
          Width = 254
          Height = 21
          TabOrder = 1
        end
      end
      object btnImprimir: TButton
        Left = 437
        Top = 2
        Width = 84
        Height = 50
        Caption = 'Imprimir'
        TabOrder = 1
        OnClick = btnImprimirClick
      end
    end
  end
  object dsGrid: TDataSource
    Left = 248
    Top = 176
  end
end
