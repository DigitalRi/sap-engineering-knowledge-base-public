" Example custom object: ZCL_KB_QUANTITY_REQUEST. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS zcl_kb_quantity_request DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS:
      status_omitted  TYPE string VALUE `OMITTED`,
      status_accepted TYPE string VALUE `ACCEPTED`,
      status_rejected TYPE string VALUE `REJECTED`.
    TYPES:
      BEGIN OF ty_decision,
        status   TYPE string,
        quantity TYPE i,
      END OF ty_decision.
    CLASS-METHODS decide
      IMPORTING current_quantity   TYPE i
                requested_quantity TYPE i OPTIONAL
      RETURNING VALUE(decision) TYPE ty_decision.
  PRIVATE SECTION.
    CONSTANTS max_quantity TYPE i VALUE 100.
ENDCLASS.

CLASS zcl_kb_quantity_request IMPLEMENTATION.
  METHOD decide.
    decision-quantity = current_quantity.
    IF requested_quantity IS NOT SUPPLIED.
      decision-status = status_omitted.
    ELSEIF requested_quantity < 0 OR requested_quantity > max_quantity.
      decision-status = status_rejected.
    ELSE.
      decision-status = status_accepted.
      decision-quantity = requested_quantity.
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(omitted) = decide( current_quantity = 7 ).
    DATA(zero) = decide( current_quantity = 7 requested_quantity = 0 ).
    DATA(rejected) = decide( current_quantity = 7 requested_quantity = -1 ).
    out->write( |{ omitted-status }: { omitted-quantity }| ).
    out->write( |{ zero-status }: { zero-quantity }| ).
    out->write( |{ rejected-status }: { rejected-quantity }| ).
  ENDMETHOD.
ENDCLASS.
