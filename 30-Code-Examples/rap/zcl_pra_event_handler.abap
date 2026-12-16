*"* -----------------------------------------------------------------------------
*"* ZCL_PRA_EVENT_HANDLER - local consumption of RAP business events (PRA example)
*"* Global class and its local handler class (CCIMP) are shown in one file.
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
*"* Target release         : S/4HANA 2023 or higher; BTP ABAP environment
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
*"* Required objects       : BDEF ZR_PRA_REQUEST (event Approved), table ZPRA_LOG
*"* Required released APIs : CL_ABAP_BEHAVIOR_EVENT_HANDLER, CL_ABAP_TX,
*"*                          CL_SYSTEM_UUID, CL_ABAP_CONTEXT_INFO
*"* Clean Core             : Level A
*"* Known limitations      : SAP's consumption guide describes local consumption of events
*"*                          exposed in a released BO interface. Whether a handler may
*"*                          consume the events of a BO in the same software component
*"*                          directly (as written here) must be verified in your release.
*"*                          Errors are not reported back to the raising transaction - the
*"*                          handler runs asynchronously in its own LUW.
*"* Verification           : Illustrative or pseudocode - not activated in any SAP system.
*"* Used by                : 06-RAP/07-business-events.md
*"* -----------------------------------------------------------------------------

" ---- Global class (class pool header) -------------------------------------
CLASS zcl_pra_event_handler DEFINITION PUBLIC ABSTRACT FINAL
  FOR EVENTS OF zr_pra_request.
ENDCLASS.

CLASS zcl_pra_event_handler IMPLEMENTATION.
ENDCLASS.


" ---- Local types (CCIMP include) -------------------------------------------
CLASS lhe_request DEFINITION INHERITING FROM cl_abap_behavior_event_handler.
  PRIVATE SECTION.
    METHODS on_approved FOR ENTITY EVENT approved_requests
      FOR zr_pra_request~Approved.
ENDCLASS.


CLASS lhe_request IMPLEMENTATION.

  METHOD on_approved.
    " Event handler methods start in the MODIFY transactional phase.
    " Database changes need the SAVE phase, set explicitly with CL_ABAP_TX.
    " COMMIT WORK / COMMIT ENTITIES are not allowed here - RAP owns the LUW.
    DATA log_entries TYPE STANDARD TABLE OF zpra_log WITH EMPTY KEY.

    GET TIME STAMP FIELD DATA(now).

    LOOP AT approved_requests INTO DATA(approved).
      TRY.
          APPEND VALUE #( log_uuid     = cl_system_uuid=>create_uuid_x16_static( )
                          request_uuid = approved-RequestUUID
                          request_id   = approved-%param-RequestID
                          event_name   = 'APPROVED'
                          created_at   = now ) TO log_entries.
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
    ENDLOOP.

    cl_abap_tx=>save( ).
    INSERT zpra_log FROM TABLE @log_entries.

    " A real follow-up would create a purchase requisition through the released
    " BO interface I_PurchaseRequisitionTP with EML here (MODIFY ENTITIES before
    " cl_abap_tx=>save( ), no COMMIT ENTITIES) - see 06-RAP/06 for that API.
  ENDMETHOD.

ENDCLASS.
