*"* -----------------------------------------------------------------------------
*"* ZBP_R_PRA_CART - managed BO with UNMANAGED SAVE that posts a purchase
*"* requisition through the wrapper ZIF_PRA_PR_WRAPPER (local types of the ABP)
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA on-premise or Private Cloud
*"* Target release         : S/4HANA 2022 or higher
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD
*"* Required objects       : single-node BO ZR_PRA_Cart (table ZPRA_CART with fields
*"*                          cart_uuid, product, quantity, unit, plant, pur_group,
*"*                          overall_status, pr_number), wrapper ZIF_PRA_PR_WRAPPER /
*"*                          ZCL_PRA_PR_WRAPPER (released C1)
*"* Required released APIs : CL_ABAP_BEHAVIOR_HANDLER, CL_ABAP_BEHAVIOR_SAVER,
*"*                          ZIF_PRA_PR_WRAPPER (own release)
*"* Clean Core             : The BO is Level A; the wrapper it calls is Level B, so the
*"*                          solution as a whole is Level B.
*"* Known limitations      : Based on the developers.sap.com tutorial "Integrate the Wrapper
*"*                          into the Shopping Cart RAP BO". That tutorial switches the BDEF
*"*                          to strict ( 1 ) because the wrapped BAPI triggers authorization
*"*                          checks during save, which strict ( 2 ) does not tolerate.
*"*                          Only create and update are posted; delete is not handled.
*"* Verification           : Illustrative or pseudocode - not activated in any SAP system.
*"* Used by                : 06-RAP/06-unmanaged-and-legacy-wrapping.md
*"* -----------------------------------------------------------------------------
*"*
*"* Behavior definition ZR_PRA_CART (excerpt, shown as comment):
*"*
*"*   managed implementation in class zbp_r_pra_cart unique;
*"*   strict ( 1 );
*"*   define behavior for ZR_PRA_Cart alias Cart
*"*   with unmanaged save              // replaces "persistent table zpra_cart"
*"*   lock master
*"*   authorization master ( instance )
*"*   etag master LocalLastChangedAt
*"*   {
*"*     create; update; delete;
*"*     field ( numbering : managed, readonly ) CartUUID;
*"*     field ( readonly ) OverallStatus, PRNumber;
*"*     action ( features : instance ) orderCart result [1] $self;
*"*     validation checkRequisition on save { field OverallStatus; }
*"*     mapping for zpra_cart corresponding { CartUUID = cart_uuid; PRNumber = pr_number; ... }
*"*   }
*"* -----------------------------------------------------------------------------

CLASS lhc_cart DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    CONSTANTS status_ordered TYPE c LENGTH 1 VALUE 'O'.
    CLASS-METHODS to_wrapper_items
      IMPORTING carts         TYPE ANY TABLE
      RETURNING VALUE(result) TYPE zif_pra_pr_wrapper=>ty_items.
  PRIVATE SECTION.
    METHODS ordercart FOR MODIFY
      IMPORTING keys FOR ACTION Cart~orderCart RESULT result.
    METHODS checkrequisition FOR VALIDATE ON SAVE
      IMPORTING keys FOR Cart~checkRequisition.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Cart RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Cart RESULT result.
ENDCLASS.


CLASS lhc_cart IMPLEMENTATION.

  METHOD ordercart.
    " Only sets the status. The posting happens later, in save_modified.
    MODIFY ENTITIES OF zr_pra_cart IN LOCAL MODE
      ENTITY Cart
        UPDATE FIELDS ( OverallStatus )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky OverallStatus = status_ordered ) ).

    READ ENTITIES OF zr_pra_cart IN LOCAL MODE
      ENTITY Cart ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(carts).
    result = VALUE #( FOR c IN carts ( %tky = c-%tky %param = c ) ).
  ENDMETHOD.

  METHOD checkrequisition.
    " Early save: call the BAPI in TEST mode so that errors reach the user while
    " the transaction can still be corrected (before the point of no return).
    READ ENTITIES OF zr_pra_cart IN LOCAL MODE
      ENTITY Cart ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(carts).
    DELETE carts WHERE OverallStatus <> status_ordered.

    DATA(wrapper) = zcl_pra_pr_wrapper=>create_instance( ).

    LOOP AT carts INTO DATA(cart).
      DATA(messages) = wrapper->create_requisition(
                         header   = VALUE #( pr_type = 'NB' )
                         items    = to_wrapper_items( VALUE #( ( cart ) ) )
                         test_run = abap_true ).

      LOOP AT messages INTO DATA(message) WHERE type CA 'EAX'.
        APPEND VALUE #( %tky = cart-%tky ) TO failed-cart.
        APPEND VALUE #( %tky = cart-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = CONV #( message-message ) ) ) TO reported-cart.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    " Simplified for the example: everything allowed.
    result = VALUE #( FOR key IN keys ( %tky = key-%tky
                                        %update = if_abap_behv=>auth-allowed
                                        %delete = if_abap_behv=>auth-allowed
                                        %action-orderCart = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zr_pra_cart IN LOCAL MODE
      ENTITY Cart FIELDS ( OverallStatus ) WITH CORRESPONDING #( keys )
      RESULT DATA(carts).
    result = VALUE #( FOR c IN carts
      ( %tky              = c-%tky
        %action-orderCart = COND #( WHEN c-OverallStatus = status_ordered
                                    THEN if_abap_behv=>fc-o-disabled
                                    ELSE if_abap_behv=>fc-o-enabled ) ) ).
  ENDMETHOD.

  METHOD to_wrapper_items.
    " Maps cart instances to the wrapper's shadow type (one item per cart).
    LOOP AT carts ASSIGNING FIELD-SYMBOL(<cart>).
      ASSIGN COMPONENT 'PRODUCT'  OF STRUCTURE <cart> TO FIELD-SYMBOL(<product>).
      ASSIGN COMPONENT 'QUANTITY' OF STRUCTURE <cart> TO FIELD-SYMBOL(<quantity>).
      ASSIGN COMPONENT 'UNIT'     OF STRUCTURE <cart> TO FIELD-SYMBOL(<unit>).
      ASSIGN COMPONENT 'PLANT'    OF STRUCTURE <cart> TO FIELD-SYMBOL(<plant>).
      ASSIGN COMPONENT 'PURGROUP' OF STRUCTURE <cart> TO FIELD-SYMBOL(<pur_group>).
      APPEND VALUE #( preq_item  = '00010'
                      material   = <product>
                      quantity   = <quantity>
                      unit       = <unit>
                      plant      = <plant>
                      pur_group  = <pur_group>
                      deliv_date = cl_abap_context_info=>get_system_date( ) + 14 ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


CLASS lsc_zr_pra_cart DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.


CLASS lsc_zr_pra_cart IMPLEMENTATION.

  METHOD save_modified.
    " UNMANAGED SAVE: the framework does NOT write ZPRA_CART. This method must
    " persist creates, updates and deletes itself, and may call legacy code that
    " uses CALL FUNCTION ... IN UPDATE TASK (allowed only in the late save).
    DATA carts TYPE STANDARD TABLE OF zpra_cart WITH EMPTY KEY.

    IF create-cart IS NOT INITIAL.
      carts = CORRESPONDING #( create-cart MAPPING FROM ENTITY ).
      INSERT zpra_cart FROM TABLE @carts.
    ENDIF.

    IF update-cart IS NOT INITIAL.
      " Only changed fields are filled; %control says which ones.
      UPDATE zpra_cart FROM TABLE @update-cart
        INDICATORS SET STRUCTURE %control MAPPING FROM ENTITY.
    ENDIF.

    IF delete-cart IS NOT INITIAL.
      DELETE zpra_cart FROM TABLE @( CORRESPONDING #( delete-cart MAPPING FROM ENTITY ) ).
    ENDIF.

    " Post a purchase requisition for every cart that was just ordered.
    DATA(wrapper) = zcl_pra_pr_wrapper=>create_instance( ).
    LOOP AT update-cart INTO DATA(changed)
         WHERE %control-OverallStatus = if_abap_behv=>mk-on
           AND OverallStatus = lhc_cart=>status_ordered.

      " Without "with full data" only changed fields are filled - read the rest.
      SELECT SINGLE FROM zpra_cart FIELDS *
        WHERE cart_uuid = @changed-CartUUID
        INTO @DATA(cart_db).

      DATA(messages) = wrapper->create_requisition(
                         EXPORTING header      = VALUE #( pr_type = 'NB' )
                                   items       = VALUE #( ( preq_item  = '00010'
                                                                material   = cart_db-product
                                                                quantity   = cart_db-quantity
                                                                unit       = cart_db-unit
                                                                plant      = cart_db-plant
                                                                pur_group  = cart_db-pur_group
                                                                deliv_date = cl_abap_context_info=>get_system_date( ) + 14 ) )
                                   test_run    = abap_false
                         IMPORTING requisition = DATA(pr_number) ).

      " Point of no return: errors here cannot be shown as validation errors.
      " The early-save test run (checkRequisition) is what protects the user.
      IF NOT line_exists( messages[ type = 'E' ] ) AND NOT line_exists( messages[ type = 'A' ] ).
        UPDATE zpra_cart SET pr_number = @pr_number WHERE cart_uuid = @cart_db-cart_uuid.
      ENDIF.
    ENDLOOP.
    " Technical failures here should be logged (for example application log)
    " and monitored; see 06-RAP/06 for the late-save failure options.
  ENDMETHOD.

ENDCLASS.
