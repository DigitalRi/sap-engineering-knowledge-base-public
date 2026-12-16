" Example custom object: ZCL_KB_STOCK_PROJECTION (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS zcl_kb_stock_projection DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES:
      BEGIN OF ty_stock_line,
        item_id TYPE string,
        quantity TYPE i,
        handling_note TYPE string,
      END OF ty_stock_line,
      ty_stock TYPE STANDARD TABLE OF ty_stock_line WITH EMPTY KEY,
      BEGIN OF ty_summary_line,
        item_id TYPE string,
        available_quantity TYPE i,
      END OF ty_summary_line,
      ty_summary TYPE STANDARD TABLE OF ty_summary_line WITH EMPTY KEY.
    CLASS-METHODS project
      IMPORTING stock TYPE ty_stock
                minimum_quantity TYPE i
      RETURNING VALUE(summary) TYPE ty_summary.
ENDCLASS.

CLASS zcl_kb_stock_projection IMPLEMENTATION.
  METHOD project.
    summary = VALUE #(
      FOR stock_line IN stock WHERE ( quantity >= minimum_quantity )
      ( item_id = stock_line-item_id
        available_quantity = stock_line-quantity ) ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(stock) = VALUE ty_stock(
      ( item_id = `BOLT` quantity = 4 handling_note = `Tray A` )
      ( item_id = `PIN`  quantity = 2 handling_note = `Tray B` )
      ( item_id = `NUT`  quantity = 6 handling_note = `Tray C` ) ).
    DATA(summary) = project( stock = stock minimum_quantity = 4 ).
    LOOP AT summary INTO DATA(summary_line).
      out->write( |{ summary_line-item_id }: { summary_line-available_quantity }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
