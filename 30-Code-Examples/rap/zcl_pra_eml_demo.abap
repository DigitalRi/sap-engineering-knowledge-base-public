*"* -----------------------------------------------------------------------------
*"* ZCL_PRA_EML_DEMO - consuming the PRA business object with ABAP EML
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
*"* Target release         : S/4HANA 2023 or higher; BTP ABAP environment
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
*"* Required objects       : BDEF ZR_PRA_REQUEST and its behavior pool
*"* Required released APIs : IF_OO_ADT_CLASSRUN
*"* Clean Core             : Level A
*"* Known limitations      : Demo console class (run with F9 in ADT). Writes data to the
*"*                          database - run only in a development system. Company code 1010
*"*                          and product TG11 are sample values of SAP demo/sandbox systems
*"*                          and may not exist in yours. The exact GET PERMISSIONS variant
*"*                          (ONLY INSTANCE / ONLY GLOBAL / both) and the component names of its
*"*                          result structure must be checked in the keyword documentation.
*"* Verification           : Illustrative or pseudocode - not activated in any SAP system.
*"* Used by                : 06-RAP/05-eml.md
*"* -----------------------------------------------------------------------------
CLASS zcl_pra_eml_demo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS write_messages
      IMPORTING reported TYPE RESPONSE FOR REPORTED zr_pra_request
                out      TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.


CLASS zcl_pra_eml_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " 1) Deep create: header and item in one MODIFY, linked by %cid / %cid_ref.
    MODIFY ENTITIES OF zr_pra_request
      ENTITY Request
        CREATE FIELDS ( Description CompanyCode CurrencyCode )
        WITH VALUE #( ( %cid         = 'REQ_1'
                        Description  = 'Shelf labels for store 0042'
                        CompanyCode  = '1010'
                        CurrencyCode = 'EUR' ) )
        CREATE BY \_Item
        FIELDS ( Product Quantity OrderUnit NetPrice CurrencyCode )
        WITH VALUE #( ( %cid_ref = 'REQ_1'
                        %target  = VALUE #(
                          ( %cid = 'ITM_1' Product = 'TG11' Quantity = 50
                            OrderUnit = 'PC' NetPrice = '0.80' CurrencyCode = 'EUR' ) ) ) )
      MAPPED   DATA(mapped)
      FAILED   DATA(failed)
      REPORTED DATA(reported).

    IF failed IS NOT INITIAL.
      write_messages( reported = CORRESPONDING #( DEEP reported ) out = out ).
      ROLLBACK ENTITIES.
      RETURN.
    ENDIF.

    " Managed UUID numbering: the key is already known after MODIFY (early numbering).
    DATA(request_key) = mapped-request[ 1 ]-%tky.

    " 2) Save. Early save errors (validations) come back with sy-subrc = 4.
    COMMIT ENTITIES
      RESPONSE OF zr_pra_request
        FAILED   DATA(commit_failed)
        REPORTED DATA(commit_reported).

    IF sy-subrc <> 0.
      write_messages( reported = CORRESPONDING #( DEEP commit_reported ) out = out ).
      ROLLBACK ENTITIES.
      RETURN.
    ENDIF.

    " 3) Read back - the semantic ID was set by a determination on save.
    READ ENTITIES OF zr_pra_request
      ENTITY Request
        FIELDS ( RequestID OverallStatus TotalAmount CurrencyCode )
        WITH VALUE #( ( %tky = request_key ) )
      RESULT DATA(requests).

    out->write( |Created request { requests[ 1 ]-RequestID }, | &&
                |status { requests[ 1 ]-OverallStatus }, | &&
                |total { requests[ 1 ]-TotalAmount } { requests[ 1 ]-CurrencyCode }| ).

    " 4) Execute an action with a result, then commit again.
    MODIFY ENTITIES OF zr_pra_request
      ENTITY Request
        EXECUTE submit FROM VALUE #( ( %tky = request_key ) )
      RESULT DATA(submit_result)
      FAILED failed
      REPORTED reported.

    IF failed IS INITIAL.
      COMMIT ENTITIES.
      out->write( |New status: { submit_result[ 1 ]-%param-OverallStatus }| ).
    ELSE.
      ROLLBACK ENTITIES.
    ENDIF.

    " 5) Ask what the current user may do (permissions = feature + auth control).
    GET PERMISSIONS ONLY INSTANCE ENTITY zr_pra_request
      FROM VALUE #( ( RequestUUID = request_key-RequestUUID ) )
      REQUEST VALUE #( %action-approve = if_abap_behv=>mk-on )
      RESULT DATA(permissions)
      FAILED DATA(perm_failed)
      REPORTED DATA(perm_reported).

    out->write( |Approve enabled: { COND #( WHEN permissions-instances[ 1 ]-%action-approve
                                              = if_abap_behv=>fc-o-enabled
                                            THEN `yes` ELSE `no` ) }| ).
  ENDMETHOD.

  METHOD write_messages.
    LOOP AT reported-request INTO DATA(message).
      IF message-%msg IS BOUND.
        out->write( message-%msg->if_message~get_text( ) ).
      ENDIF.
    ENDLOOP.
    LOOP AT reported-item INTO DATA(item_message).
      IF item_message-%msg IS BOUND.
        out->write( item_message-%msg->if_message~get_text( ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
