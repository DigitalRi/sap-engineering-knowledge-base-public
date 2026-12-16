*"* -----------------------------------------------------------------------------
*"* ZBP_R_PRA_REQUEST - local types (handler classes and saver class)
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
*"* Target release         : S/4HANA 2023 or higher; BTP ABAP environment
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
*"* Required objects       : BDEF ZR_PRA_REQUEST and everything it references,
*"*                          number range object ZPRA_REQ (interval 01),
*"*                          custom authorization objects ZPRA_CC and ZPRA_APPR
*"* Required released APIs : CL_ABAP_BEHAVIOR_HANDLER, CL_ABAP_BEHAVIOR_SAVER,
*"*                          CL_ABAP_CONTEXT_INFO, CL_NUMBERRANGE_RUNTIME, I_CompanyCode
*"*                          (release state of the last three: confirm in the target system)
*"* Clean Core             : Level A
*"* Known limitations      : No currency conversion in the total; number range errors only
*"*                          reported; authorization objects are examples. Component names of
*"*                          derived types (%tky, %is_draft, %param, %msg, %element,
*"*                          %state_area) follow the ABAP EML cheat sheet.
*"* Verification           : Illustrative or pseudocode - not activated in any SAP system.
*"* Used by                : 06-RAP/03-behavior-implementation.md, 06-RAP/07-business-events.md,
*"*                          06-RAP/10-rap-testing.md
*"* -----------------------------------------------------------------------------

" Test classes need access to the private handler methods.
CLASS ltc_request_handler DEFINITION DEFERRED FOR TESTING.

CLASS lhc_request DEFINITION INHERITING FROM cl_abap_behavior_handler
  FRIENDS ltc_request_handler.

  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF status,
        open      TYPE c LENGTH 1 VALUE 'O',
        submitted TYPE c LENGTH 1 VALUE 'S',
        approved  TYPE c LENGTH 1 VALUE 'A',
        rejected  TYPE c LENGTH 1 VALUE 'R',
      END OF status.

  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Request RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Request RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Request RESULT result.

    METHODS setinitialvalues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Request~setInitialValues.

    METHODS setrequestid FOR DETERMINE ON SAVE
      IMPORTING keys FOR Request~setRequestId.

    METHODS validatecompanycode FOR VALIDATE ON SAVE
      IMPORTING keys FOR Request~validateCompanyCode.

    METHODS validatehasitems FOR VALIDATE ON SAVE
      IMPORTING keys FOR Request~validateHasItems.

    METHODS submit FOR MODIFY
      IMPORTING keys FOR ACTION Request~submit RESULT result.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION Request~approve RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION Request~reject RESULT result.

    METHODS copyrequest FOR MODIFY
      IMPORTING keys FOR ACTION Request~copyRequest.

    METHODS recalctotal FOR MODIFY
      IMPORTING keys FOR ACTION Request~recalcTotal.
ENDCLASS.


CLASS lhc_request IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Global authorization: decided without instance data (create button).
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      AUTHORITY-CHECK OBJECT 'ZPRA_CC'
        ID 'BUKRS' DUMMY
        ID 'ACTVT' FIELD '01'.
      result-%create = COND #( WHEN sy-subrc = 0
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    " Instance authorization: depends on the company code of each instance.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( CompanyCode ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests)
      FAILED failed.

    LOOP AT requests INTO DATA(request).
      AUTHORITY-CHECK OBJECT 'ZPRA_CC'
        ID 'BUKRS' FIELD request-CompanyCode
        ID 'ACTVT' FIELD '02'.
      DATA(may_change) = xsdbool( sy-subrc = 0 ).

      AUTHORITY-CHECK OBJECT 'ZPRA_APPR'
        ID 'BUKRS' FIELD request-CompanyCode
        ID 'ACTVT' FIELD '16'.
      DATA(may_approve) = xsdbool( sy-subrc = 0 ).

      APPEND VALUE #(
        %tky            = request-%tky
        %update         = COND #( WHEN may_change = abap_true
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized )
        %delete         = COND #( WHEN may_change = abap_true
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized )
        %action-Edit    = COND #( WHEN may_change = abap_true
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized )
        %action-approve = COND #( WHEN may_approve = abap_true
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized )
        %action-reject  = COND #( WHEN may_approve = abap_true
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    " Dynamic feature control: what is enabled depends on the status.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( OverallStatus ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests)
      FAILED failed.

    result = VALUE #( FOR r IN requests
      LET is_open      = xsdbool( r-OverallStatus = status-open )
          is_submitted = xsdbool( r-OverallStatus = status-submitted )
          is_active    = xsdbool( r-%is_draft = if_abap_behv=>mk-off ) IN
      ( %tky                   = r-%tky
        %update                = COND #( WHEN is_open = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %delete                = COND #( WHEN is_open = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %assoc-_Item           = COND #( WHEN is_open = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %action-submit         = COND #( WHEN is_open = abap_true AND is_active = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %action-approve        = COND #( WHEN is_submitted = abap_true AND is_active = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %action-reject         = COND #( WHEN is_submitted = abap_true AND is_active = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
        %field-ApprovalComment = COND #( WHEN is_submitted = abap_true
                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only ) ) ).
  ENDMETHOD.

  METHOD setinitialvalues.
    " On modify, trigger create: default status and requester.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( OverallStatus Requester ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    DELETE requests WHERE OverallStatus IS NOT INITIAL.
    CHECK requests IS NOT INITIAL.

    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( OverallStatus Requester )
        WITH VALUE #( FOR r IN requests
                      ( %tky          = r-%tky
                        OverallStatus = status-open
                        Requester     = user ) )
      REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.

  METHOD setrequestid.
    " On save, trigger create: draw the semantic ID from a number range.
    " Runs in the finalize step of the early save phase.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( RequestID ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    DELETE requests WHERE RequestID IS NOT INITIAL.
    CHECK requests IS NOT INITIAL.

    TRY.
        cl_numberrange_runtime=>number_get(
          EXPORTING nr_range_nr       = '01'
                    object            = 'ZPRA_REQ'
                    quantity          = CONV #( lines( requests ) )
          IMPORTING number            = DATA(last_number)
                    returncode        = DATA(return_code)
                    returned_quantity = DATA(returned_quantity) ).
      CATCH cx_number_ranges INTO DATA(nr_error).
        reported-request = VALUE #( FOR r IN requests
          ( %tky = r-%tky
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = nr_error->get_text( ) ) ) ).
        RETURN.
    ENDTRY.

    DATA(first_number) = CONV i( last_number ) - CONV i( returned_quantity ) + 1.

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( RequestID )
        WITH VALUE #( FOR r IN requests INDEX INTO idx
                      ( %tky      = r-%tky
                        RequestID = first_number + idx - 1 ) )
      REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.

  METHOD validatecompanycode.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( CompanyCode ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    IF requests IS NOT INITIAL.
      SELECT FROM I_CompanyCode
        FIELDS CompanyCode
        FOR ALL ENTRIES IN @requests
        WHERE CompanyCode = @requests-CompanyCode
        INTO TABLE @DATA(valid_codes).
    ENDIF.

    LOOP AT requests INTO DATA(request).
      " Clear the state messages of this validation (draft UI keeps them otherwise).
      APPEND VALUE #( %tky        = request-%tky
                      %state_area = 'VALIDATE_CC' ) TO reported-request.

      IF request-CompanyCode IS INITIAL
         OR NOT line_exists( valid_codes[ CompanyCode = request-CompanyCode ] ).
        APPEND VALUE #( %tky = request-%tky ) TO failed-request.
        APPEND VALUE #( %tky                 = request-%tky
                        %state_area          = 'VALIDATE_CC'
                        %msg                 = new_message_with_text(
                                                 severity = if_abap_behv_message=>severity-error
                                                 text     = |Company code { request-CompanyCode } is not valid| )
                        %element-CompanyCode = if_abap_behv=>mk-on ) TO reported-request.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validatehasitems.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request BY \_Item
        FIELDS ( ItemUUID ) WITH CORRESPONDING #( keys )
      LINK DATA(links).

    LOOP AT keys INTO DATA(key).
      APPEND VALUE #( %tky = key-%tky %state_area = 'VALIDATE_ITEMS' ) TO reported-request.
      IF NOT line_exists( links[ source-%tky = key-%tky ] ).
        APPEND VALUE #( %tky = key-%tky ) TO failed-request.
        APPEND VALUE #( %tky        = key-%tky
                        %state_area = 'VALIDATE_ITEMS'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Add at least one item' ) ) TO reported-request.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD submit.
    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( OverallStatus )
        WITH VALUE #( FOR key IN keys
                      ( %tky          = key-%tky
                        OverallStatus = status-submitted ) ).

    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(requests).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD approve.
    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( OverallStatus Approver ApprovalComment )
        WITH VALUE #( FOR key IN keys
                      ( %tky            = key-%tky
                        OverallStatus   = status-approved
                        Approver        = user
                        ApprovalComment = key-%param-ApprovalComment ) ).

    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(requests).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD reject.
    " A rejection needs a reason. Reject the action for instances without one.
    DATA valid_keys LIKE keys.
    LOOP AT keys INTO DATA(key).
      IF key-%param-ApprovalComment IS INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-request.
        APPEND VALUE #( %tky = key-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Enter a reason for the rejection' ) ) TO reported-request.
      ELSE.
        APPEND key TO valid_keys.
      ENDIF.
    ENDLOOP.
    CHECK valid_keys IS NOT INITIAL.

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( OverallStatus Approver ApprovalComment )
        WITH VALUE #( FOR k IN valid_keys
                      ( %tky            = k-%tky
                        OverallStatus   = status-rejected
                        Approver        = cl_abap_context_info=>get_user_technical_name( )
                        ApprovalComment = k-%param-ApprovalComment ) ).

    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request ALL FIELDS WITH CORRESPONDING #( valid_keys )
      RESULT DATA(requests).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD copyrequest.
    " Factory action: creates a new instance (header and items) from an existing one.
    DATA requests_cr TYPE TABLE FOR CREATE zr_pra_request\\Request.
    DATA items_cba   TYPE TABLE FOR CREATE zr_pra_request\\Request\_Item.

    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(requests)
      ENTITY Request BY \_Item ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(items)
      LINK DATA(links).

    LOOP AT keys INTO DATA(key).
      DATA(source) = requests[ KEY id %tky = key-%tky ].

      APPEND VALUE #( %cid         = key-%cid
                      %is_draft    = key-%param-%is_draft
                      Description  = |Copy of { source-Description }|
                      CompanyCode  = source-CompanyCode
                      CurrencyCode = source-CurrencyCode
                      %control     = VALUE #( Description  = if_abap_behv=>mk-on
                                              CompanyCode  = if_abap_behv=>mk-on
                                              CurrencyCode = if_abap_behv=>mk-on ) )
        TO requests_cr.

      APPEND VALUE #( %cid_ref  = key-%cid
                      %is_draft = key-%param-%is_draft ) TO items_cba
        ASSIGNING FIELD-SYMBOL(<cba>).

      LOOP AT links INTO DATA(link) WHERE source-RequestUUID = source-RequestUUID
                                      AND source-%is_draft   = source-%is_draft.
        DATA(item) = items[ KEY id %tky = link-target-%tky ].
        APPEND VALUE #( %cid         = |{ key-%cid }_{ sy-tabix }|
                        %is_draft    = key-%param-%is_draft
                        Product      = item-Product
                        Quantity     = item-Quantity
                        OrderUnit    = item-OrderUnit
                        NetPrice     = item-NetPrice
                        CurrencyCode = item-CurrencyCode
                        %control     = VALUE #( Product      = if_abap_behv=>mk-on
                                                Quantity     = if_abap_behv=>mk-on
                                                OrderUnit    = if_abap_behv=>mk-on
                                                NetPrice     = if_abap_behv=>mk-on
                                                CurrencyCode = if_abap_behv=>mk-on ) )
          TO <cba>-%target.
      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        CREATE FROM requests_cr
        CREATE BY \_Item FROM items_cba
      MAPPED DATA(copy_mapped)
      FAILED DATA(copy_failed)
      REPORTED DATA(copy_reported).

    mapped-request = copy_mapped-request.
    failed         = CORRESPONDING #( DEEP copy_failed ).
    reported       = CORRESPONDING #( DEEP copy_reported ).
  ENDMETHOD.

  METHOD recalctotal.
    " Internal action: called by the item determination triggerTotal.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        FIELDS ( CurrencyCode ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests)
      ENTITY Request BY \_Item
        FIELDS ( Quantity NetPrice CurrencyCode ) WITH CORRESPONDING #( keys )
      RESULT DATA(items)
      LINK DATA(links).

    LOOP AT requests ASSIGNING FIELD-SYMBOL(<request>).
      <request>-TotalAmount = 0.
      LOOP AT links INTO DATA(link) WHERE source-RequestUUID = <request>-RequestUUID
                                      AND source-%is_draft   = <request>-%is_draft.
        DATA(item) = items[ KEY id %tky = link-target-%tky ].
        " Simplification: items in another currency are ignored (no conversion).
        IF item-CurrencyCode = <request>-CurrencyCode.
          <request>-TotalAmount += item-Quantity * item-NetPrice.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        UPDATE FIELDS ( TotalAmount )
        WITH CORRESPONDING #( requests ).
  ENDMETHOD.


ENDCLASS.


CLASS lhc_item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS setitemno FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Item~setItemNo.

    METHODS triggertotal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Item~triggerTotal.

    METHODS validatequantity FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateQuantity.
ENDCLASS.


CLASS lhc_item IMPLEMENTATION.

  METHOD setitemno.
    " Number new items 10, 20, 30 ... within their request.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Item BY \_Request
        FIELDS ( RequestUUID ) WITH CORRESPONDING #( keys )
      RESULT DATA(parents).

    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request BY \_Item
        FIELDS ( ItemNo ) WITH CORRESPONDING #( parents )
      RESULT DATA(all_items)
      LINK DATA(links).

    DATA items_upd TYPE TABLE FOR UPDATE zr_pra_request\\Item.

    LOOP AT parents INTO DATA(parent).
      DATA(max_no) = 0.
      LOOP AT links INTO DATA(link) WHERE source-RequestUUID = parent-RequestUUID
                                      AND source-%is_draft   = parent-%is_draft.
        DATA(existing) = all_items[ KEY id %tky = link-target-%tky ].
        max_no = nmax( val1 = max_no val2 = CONV i( existing-ItemNo ) ).
      ENDLOOP.

      LOOP AT links INTO link WHERE source-RequestUUID = parent-RequestUUID
                                AND source-%is_draft   = parent-%is_draft.
        DATA(candidate) = all_items[ KEY id %tky = link-target-%tky ].
        IF candidate-ItemNo IS INITIAL.
          max_no += 10.
          APPEND VALUE #( %tky = candidate-%tky ItemNo = max_no ) TO items_upd.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Item UPDATE FIELDS ( ItemNo ) WITH items_upd
      REPORTED DATA(update_reported).
    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.

  METHOD triggertotal.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Item BY \_Request
        FIELDS ( RequestUUID ) WITH CORRESPONDING #( keys )
      RESULT DATA(parents).

    MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Request
        EXECUTE recalcTotal FROM CORRESPONDING #( parents )
      REPORTED DATA(action_reported).
    reported = CORRESPONDING #( DEEP action_reported ).
  ENDMETHOD.

  METHOD validatequantity.
    READ ENTITIES OF zr_pra_request IN LOCAL MODE
      ENTITY Item
        FIELDS ( Quantity ) WITH CORRESPONDING #( keys )
      RESULT DATA(items).

    LOOP AT items INTO DATA(item).
      APPEND VALUE #( %tky = item-%tky %state_area = 'VALIDATE_QTY' ) TO reported-item.
      IF item-Quantity <= 0.
        APPEND VALUE #( %tky = item-%tky ) TO failed-item.
        APPEND VALUE #( %tky              = item-%tky
                        %state_area       = 'VALIDATE_QTY'
                        %msg              = new_message_with_text(
                                              severity = if_abap_behv_message=>severity-error
                                              text     = 'Quantity must be greater than zero' )
                        %element-Quantity = if_abap_behv=>mk-on
                        %path             = VALUE #( request-%tky = CORRESPONDING #( item-%tky ) ) )
        TO reported-item.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


CLASS lsc_zr_pra_request DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.


CLASS lsc_zr_pra_request IMPLEMENTATION.

  METHOD save_modified.
    " Managed with additional save: the framework writes ZPRA_REQ and ZPRA_ITEM.
    " This method only adds what the framework does not do - raising events.
    " Runs in the late save phase (after the point of no return).
    " "with full data" makes all fields of changed instances available here.
    DATA approved_events TYPE TABLE FOR EVENT zr_pra_request~Approved.
    DATA rejected_events TYPE TABLE FOR EVENT zr_pra_request~Rejected.

    LOOP AT update-request INTO DATA(changed)
         WHERE %control-OverallStatus = if_abap_behv=>mk-on.
      CASE changed-OverallStatus.
        WHEN lhc_request=>status-approved.
          APPEND VALUE #( %key-RequestUUID = changed-RequestUUID
                          %param = VALUE #( RequestID    = changed-RequestID
                                            CompanyCode  = changed-CompanyCode
                                            TotalAmount  = changed-TotalAmount
                                            CurrencyCode = changed-CurrencyCode
                                            Approver     = changed-Approver ) )
            TO approved_events.
        WHEN lhc_request=>status-rejected.
          APPEND VALUE #( %key-RequestUUID = changed-RequestUUID ) TO rejected_events.
      ENDCASE.
    ENDLOOP.

    IF approved_events IS NOT INITIAL.
      RAISE ENTITY EVENT zr_pra_request~Approved FROM approved_events.
    ENDIF.
    IF rejected_events IS NOT INITIAL.
      RAISE ENTITY EVENT zr_pra_request~Rejected FROM rejected_events.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
