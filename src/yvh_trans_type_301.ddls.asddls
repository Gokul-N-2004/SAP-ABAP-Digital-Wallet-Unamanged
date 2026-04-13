@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'This is the Helper Transaction'
@Metadata.ignorePropagatedAnnotations: true
define view entity YVH_TRANS_TYPE_301
  as select from I_Language
{
  'Credit' as TransType
}
union all
select from I_Language
{
  'Debit' as TransType
}
where
  I_Language.Language = 'E'
