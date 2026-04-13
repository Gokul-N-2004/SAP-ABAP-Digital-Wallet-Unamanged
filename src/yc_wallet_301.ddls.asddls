@EndUserText.label: 'Wallet Consumption View'
@AccessControl.authorizationCheck: #NOT_REQUIRED

@UI.headerInfo: {
  typeName:       'Wallet',
  typeNamePlural: 'Wallets',
  title:       { type: #STANDARD, value: 'WalletId' },
  description: { type: #STANDARD, value: 'UserName' }
}

@UI.presentationVariant: [{
  maxItems:  100,
  sortOrder: [{ by: 'WalletId', direction: #ASC }]
}]

define root view entity YC_WALLET_301
  provider contract transactional_query
  as projection on YI_WALLET_301
{
      @UI.facet: [{
        id:       'WalletInfo',
        purpose:  #STANDARD,
        type:     #IDENTIFICATION_REFERENCE,
        label:    'Wallet Information',
        position: 10
      }]

      @UI.lineItem:       [{ position: 10, label: 'Wallet ID', importance: #HIGH }]
      @UI.identification: [{ position: 10, label: 'Wallet ID' }]
  key WalletId,

      @UI.lineItem:       [{ position: 20, label: 'User Name', importance: #HIGH }]
      @UI.identification: [{ position: 20, label: 'User Name' }]
      UserName,

      @UI.lineItem:       [{ position: 30, label: 'Email', importance: #HIGH }]
      @UI.identification: [{ position: 30, label: 'Email' }]
      Email,

      @UI.lineItem:       [{ position: 40, label: 'Phone', importance: #HIGH }]
      @UI.identification: [{ position: 40, label: 'Phone' }]
      Phone,

      @UI.lineItem:       [{ position: 50, label: 'Balance', importance: #HIGH }]
      @UI.identification: [{ position: 50, label: 'Balance' }]
      Balance,

      @UI.lineItem: [{
        position:    60,
        label:       'Status',
        importance:  #HIGH,
        criticality: 'StatusCriticality'
      }]
      @UI.identification: [{ position: 60, label: 'Status' }]
      Status,

      @UI.lineItem:       [{ position: 70, label: 'Created On', importance: #HIGH }]
      @UI.identification: [{ position: 70, label: 'Created On' }]
      CreatedOn,

      
      StatusCriticality
}
