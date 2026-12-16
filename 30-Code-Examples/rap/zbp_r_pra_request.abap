*"* -----------------------------------------------------------------------------
*"* ZBP_R_PRA_REQUEST - behavior pool (global class part)
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
*"* Target release         : S/4HANA 2023 or higher; BTP ABAP environment
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
*"* Required objects       : BDEF ZR_PRA_REQUEST
*"* Required released APIs : none
*"* Clean Core             : Level A
*"* Known limitations      : The global class stays empty. All logic lives in the local
*"*                          handler and saver classes (see zbp_r_pra_request.locals_imp.abap).
*"* Verification           : Illustrative or pseudocode - not activated in any SAP system.
*"* Used by                : 06-RAP/03-behavior-implementation.md
*"* -----------------------------------------------------------------------------
CLASS zbp_r_pra_request DEFINITION PUBLIC ABSTRACT FINAL
  FOR BEHAVIOR OF zr_pra_request.
ENDCLASS.

CLASS zbp_r_pra_request IMPLEMENTATION.
ENDCLASS.
