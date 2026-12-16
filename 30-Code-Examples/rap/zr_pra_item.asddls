/* -----------------------------------------------------------------------------
 * ZR_PRA_Item - child view entity (base BO layer) of the PRA example
 * -----------------------------------------------------------------------------
 * SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
 * Target release         : S/4HANA 2023 or higher; BTP ABAP environment
 * ABAP language version  : ABAP for Cloud Development
 * Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
 * Required objects       : table ZPRA_ITEM, root entity ZR_PRA_Request
 * Required released APIs : none
 * Clean Core             : Level A
 * Known limitations      : Product is a free-text field; a real app would associate
 *                          the released product view and add value help.
 * Verification           : Illustrative or pseudocode - not activated in any SAP system.
 * Used by                : 06-RAP/02-managed-business-objects.md
 * ---------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRA item - view entity'
define view entity ZR_PRA_Item
  as select from zpra_item
  association to parent ZR_PRA_Request as _Request
    on $projection.RequestUUID = _Request.RequestUUID
{
  key item_uuid             as ItemUUID,
      request_uuid          as RequestUUID,
      item_no               as ItemNo,
      product               as Product,
      @Semantics.quantity.unitOfMeasure: 'OrderUnit'
      quantity              as Quantity,
      order_unit            as OrderUnit,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      net_price             as NetPrice,
      currency_code         as CurrencyCode,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Request
}
