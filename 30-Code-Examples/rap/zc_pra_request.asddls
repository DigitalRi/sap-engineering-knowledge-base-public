/* -----------------------------------------------------------------------------
 * ZC_PRA_Request and ZC_PRA_Item - projection views (consumption layer)
 * -----------------------------------------------------------------------------
 * SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
 * Target release         : S/4HANA 2023 or higher; BTP ABAP environment
 * ABAP language version  : ABAP for Cloud Development
 * Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
 * Required objects       : ZR_PRA_Request, ZR_PRA_Item, metadata extension ZC_PRA_REQUEST
 * Required released APIs : none
 * Clean Core             : Level A
 * Known limitations      : Two DDL sources are shown in one file for brevity; in a system
 *                          each projection view is its own repository object.
 * Verification           : Illustrative or pseudocode - not activated in any SAP system.
 * Used by                : 06-RAP/02-managed-business-objects.md, 06-RAP/08-odata-v4-and-fiori-elements.md
 * ---------------------------------------------------------------------------*/

-- Object 1: root projection
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.semanticKey: [ 'RequestID' ]
@EndUserText.label: 'PRA request - projection'
define root view entity ZC_PRA_Request
  provider contract transactional_query
  as projection on ZR_PRA_Request
{
  key RequestUUID,
      @Search.defaultSearchElement: true
      RequestID,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      Description,
      CompanyCode,
      Requester,
      TotalAmount,
      CurrencyCode,
      OverallStatus,
      Approver,
      ApprovalComment,
      LocalCreatedBy,
      LocalCreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      _Item : redirected to composition child ZC_PRA_Item
}

-- Object 2: child projection
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'PRA item - projection'
define view entity ZC_PRA_Item
  as projection on ZR_PRA_Item
{
  key ItemUUID,
      RequestUUID,
      ItemNo,
      Product,
      Quantity,
      OrderUnit,
      NetPrice,
      CurrencyCode,
      LocalLastChangedAt,

      _Request : redirected to parent ZC_PRA_Request
}
