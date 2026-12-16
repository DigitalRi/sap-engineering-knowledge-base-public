" Example custom object: ZCL_KB_STOCK_LOOKUP (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS zcl_kb_stock_lookup DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES:
      BEGIN OF ty_stock_line,
        item_id TYPE string,
        quantity TYPE i,
      END OF ty_stock_line,
      ty_stock TYPE HASHED TABLE OF ty_stock_line WITH UNIQUE KEY item_id,
      BEGIN OF ty_result,
        found TYPE abap_bool,
        quantity TYPE i,
      END OF ty_result.
    CLASS-METHODS find_stock
      IMPORTING stock TYPE ty_stock
                item_id TYPE string
      RETURNING VALUE(result) TYPE ty_result.
ENDCLASS.

CLASS zcl_kb_stock_lookup IMPLEMENTATION.
  METHOD find_stock.
    result-found = abap_false.
    READ TABLE stock WITH TABLE KEY item_id = item_id INTO DATA(stock_line).
    IF sy-subrc = 0.
      result-found = abap_true.
      result-quantity = stock_line-quantity.
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(stock) = VALUE ty_stock( ( item_id = `BOLT` quantity = 0 ) ).
    DATA(present) = find_stock( stock = stock item_id = `BOLT` ).
    DATA(absent) = find_stock( stock = stock item_id = `PIN` ).
    IF present-found = abap_true.
      out->write( |BOLT exists; quantity: { present-quantity }| ).
    ENDIF.
    IF absent-found = abap_false.
      out->write( |PIN does not exist| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
