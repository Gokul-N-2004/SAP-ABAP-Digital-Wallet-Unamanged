@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wallet Interface View'
@Metadata.ignorePropagatedAnnotations: true

define root view entity YI_WALLET_301
  as select from ycit_wallet_301
{
  key wallet_id  as WalletId,
      user_name  as UserName,
      email      as Email,
      phone      as Phone,
      balance    as Balance,
      status     as Status,
      created_on as CreatedOn,

      case status
        when 'Active'   then 3
        when 'Inactive' then 1
        else 0
      end as StatusCriticality
}
