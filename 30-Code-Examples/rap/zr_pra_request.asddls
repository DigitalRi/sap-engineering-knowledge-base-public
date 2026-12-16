/* -----------------------------------------------------------------------------
 * ZR_PRA_Request - root view entity (base BO layer) of the PRA example
 * -----------------------------------------------------------------------------
 * SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
 * Target release         : S/4HANA 2023 or higher; BTP ABAP environment
 * ABAP language version  : ABAP for Cloud Development
 * Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
 * Required objects       : table ZPRA_REQ, child entity ZR_PRA_Item
 * Required released APIs : none
 * Clean Core             : Level A
 * Known limitations      : No value help or text associations, to keep the example short.
 * Verification           : Illustrative or pseudocode - not activated in any SAP system.
 * Used by                : 06-RAP/02-managed-business-objects.md
 * ---------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PRA request - root view entity'
define root view entity ZR_PRA_Request
  as select from zpra_req
  composition [0..*] of ZR_PRA_Item as _Item
{
  key request_uuid          as RequestUUID,
      request_id            as RequestID,
      description           as Description,
      company_code          as CompanyCode,
      requester             as Requester,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      total_amount          as TotalAmount,
      currency_code         as CurrencyCode,
      overall_status        as OverallStatus,
      approver              as Approver,
      approval_comment      as ApprovalComment,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      -- local ETag field: changes on every instance change
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      -- total ETag field: required for draft
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _Item
}
