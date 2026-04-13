@EndUserText.label: 'Transaction Consumption View'
@AccessControl.authorizationCheck: #NOT_REQUIRED

@UI.headerInfo: {
  typeName:       'Transaction',
  typeNamePlural: 'Transactions',
  title:       { type: #STANDARD, value: 'TransId' },
  description: { type: #STANDARD, value: 'TransType' }
}

@UI.presentationVariant: [{
  maxItems:  100,
  sortOrder: [{ by: 'TransDate', direction: #DESC }]
}]

define root view entity YC_TRANS_301
  provider contract transactional_query
  as projection on YI_TRANS_301
{
      @UI.facet: [{
        id:       'TransInfo',
        purpose:  #STANDARD,
        type:     #IDENTIFICATION_REFERENCE,
        label:    'Transaction Information',
        position: 10
      }]

      @UI.lineItem:       [{ position: 10, label: 'Transaction ID', importance: #HIGH }]
      @UI.identification: [{ position: 10, label: 'Transaction ID' }]
  key TransId,

      @UI.lineItem:       [{ position: 20, label: 'Wallet ID', importance: #HIGH }]
      @UI.identification: [{ position: 20, label: 'Wallet ID' }]
      WalletId,

      @UI.lineItem: [{
        position:    30,
        label:       'Type',
        importance:  #HIGH,
        criticality: 'TransTypeCriticality'
      }]
      @UI.identification: [{ position: 30, label: 'Transaction Type' }]
      TransType,

      @UI.lineItem:       [{ position: 40, label: 'Amount', importance: #HIGH }]
      @UI.identification: [{ position: 40, label: 'Amount' }]
      Amount,

      @UI.lineItem:       [{ position: 50, label: 'Description', importance: #HIGH }]
      @UI.identification: [{ position: 50, label: 'Description' }]
      Description,

      @UI.lineItem:       [{ position: 60, label: 'Date', importance: #HIGH }]
      @UI.identification: [{ position: 60, label: 'Transaction Date' }]
      TransDate,

      @UI.lineItem:       [{ position: 70, label: 'Time', importance: #HIGH }]
      @UI.identification: [{ position: 70, label: 'Transaction Time' }]
      TransTime,

      @UI.lineItem: [{
        position:    80,
        label:       'Status',
        importance:  #HIGH,
        criticality: 'StatusCriticality'
      }]
      @UI.identification: [{ position: 80, label: 'Status' }]
      Status,

      TransTypeCriticality,
      StatusCriticality
}
