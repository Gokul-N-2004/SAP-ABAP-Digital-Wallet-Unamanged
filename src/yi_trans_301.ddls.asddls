@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Transaction Interface View'
@Metadata.ignorePropagatedAnnotations: true

define root view entity YI_TRANS_301
  as select from ycit_trans_301
{
  key trans_id    as TransId,
      wallet_id   as WalletId,
      trans_type  as TransType,
      amount      as Amount,
      description as Description,
      trans_date  as TransDate,
      trans_time  as TransTime,
      status      as Status,

      
      case trans_type
        when 'Credit' then 3
        when 'Debit'  then 1
        else 0
      end as TransTypeCriticality,

   
      case status
        when 'Success' then 3
        when 'Failed'  then 1
        else 0
      end as StatusCriticality
}
