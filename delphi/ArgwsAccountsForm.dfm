object AccountsDemo: TAccountsDemo
  Left = 0
  Top = 0
  Caption = 'Simula'#231#227'o de contas e cobran'#231'as'
  ClientHeight = 504
  ClientWidth = 840
  Color = 16316150
  Constraints.MinHeight = 540
  Constraints.MinWidth = 860
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4726322
  Font.Height = -14
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 19
  object TitleLabel: TLabel
    Left = 20
    Top = 16
    Caption = 'Contas de cobran'#231'a'
    Font.Height = -24
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object HintLabel: TLabel
    Left = 20
    Top = 54
    Caption = 'Simula'#231#227'o local. As contas de exemplo e as altera'#231#245'es existem somente enquanto esta janela estiver aberta.'
  end
  object AccountLabel: TLabel
    Left = 20
    Top = 92
    Caption = 'Contas cadastradas'
  end
  object AccountList: TListBox
    Left = 20
    Top = 119
    Width = 260
    Height = 188
    Anchors = [akLeft, akTop, akBottom]
    ItemHeight = 19
    TabOrder = 0
    OnClick = SelectAccount
  end
  object ToggleButton: TButton
    Left = 20
    Top = 315
    Width = 260
    Height = 32
    Anchors = [akLeft, akBottom]
    Caption = 'Desativar conta'
    TabOrder = 1
    OnClick = ToggleClick
  end
  object TemplateLabel: TLabel
    Left = 20
    Top = 372
    Anchors = [akLeft, akBottom]
    Caption = 'Modelo da nova conta'
  end
  object TemplateBox: TComboBox
    Left = 20
    Top = 397
    Width = 260
    Height = 27
    Style = csDropDownList
    Anchors = [akLeft, akBottom]
    TabOrder = 2
    Items.Strings = (
      'Asaas'
      'PagBank'
      'Inter'
      'Cora'
      'Mercado Pago'
      'Pix multibanco')
  end
  object AddButton: TButton
    Left = 20
    Top = 438
    Width = 260
    Height = 34
    Anchors = [akLeft, akBottom]
    Caption = 'Cadastrar conta de teste'
    TabOrder = 3
    OnClick = AddClick
  end
  object ChannelLabel: TLabel
    Left = 304
    Top = 92
    Caption = 'Meio de cobran'#231'a'
  end
  object ChannelBox: TComboBox
    Left = 304
    Top = 119
    Width = 240
    Height = 27
    Style = csDropDownList
    TabOrder = 4
    OnChange = ChannelChange
  end
  object DefaultButton: TButton
    Left = 556
    Top = 117
    Width = 262
    Height = 32
    Caption = 'Usar como padr'#227'o deste meio'
    TabOrder = 5
    OnClick = DefaultClick
  end
  object DefaultLabel: TLabel
    Left = 304
    Top = 160
    Width = 512
    Height = 22
    AutoSize = False
    Caption = 'Conta padr'#227'o'
  end
  object ChargeButton: TButton
    Left = 304
    Top = 192
    Width = 240
    Height = 34
    Caption = 'Simular na selecionada'
    TabOrder = 6
    OnClick = ChargeClick
  end
  object AutoButton: TButton
    Left = 556
    Top = 192
    Width = 262
    Height = 34
    Caption = 'Simular na conta padr'#227'o'
    TabOrder = 7
    OnClick = ChargeClick
  end
  object ResultLabel: TLabel
    Left = 304
    Top = 244
    Caption = 'Hist'#243'rico desta sess'#227'o'
  end
  object LogBox: TMemo
    Left = 304
    Top = 272
    Width = 514
    Height = 200
    Anchors = [akLeft, akTop, akRight, akBottom]
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 8
  end
  object Manager: TArgwsBankingManager
    Left = 760
    Top = 16
  end
end
