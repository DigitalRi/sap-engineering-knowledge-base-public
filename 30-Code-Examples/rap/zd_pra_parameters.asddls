/* -----------------------------------------------------------------------------
 * Abstract entities used as action parameter and event payload (PRA example)
 * -----------------------------------------------------------------------------
 * SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
 * Target release         : S/4HANA 2023 or higher; BTP ABAP environment
 * ABAP language version  : ABAP for Cloud Development
 * Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
 * Required objects       : none
 * Required released APIs : none
 * Clean Core             : Level A
 * Known limitations      : Two DDL sources are shown in one file for brevity; in a system
 *                          each abstract entity is its own repository object
 *                          (ZD_PRA_Decision and ZD_PRA_ApprovedEvt).
 * Verification           : Illustrative or pseudocode - not activated in any SAP system.
 * Used by                : 06-RAP/03-behavior-implementation.md, 06-RAP/07-business-events.md
 * ---------------------------------------------------------------------------*/

-- Object 1: action parameter for approve and reject
@EndUserText.label: 'PRA decision parameter'
define abstract entity ZD_PRA_Decision
{
  ApprovalComment : abap.char(255);
}

-- Object 2: payload of business event Approved
@EndUserText.label: 'PRA approved event payload'
define abstract entity ZD_PRA_ApprovedEvt
{
  RequestID    : abap.numc(10);
  CompanyCode  : abap.char(4);
  @Semantics.amount.currencyCode: 'CurrencyCode'
  TotalAmount  : abap.curr(15,2);
  CurrencyCode : abap.cuky;
  Approver     : abap.char(12);
}
