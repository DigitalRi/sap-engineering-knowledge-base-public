" Example custom object: ZCL_KB_QUANTITY_SUM (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS zcl_kb_quantity_sum DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES ty_quantities TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    CLASS-METHODS sum_positive
      IMPORTING quantities TYPE ty_quantities
      RETURNING VALUE(total) TYPE i.
ENDCLASS.

CLASS zcl_kb_quantity_sum IMPLEMENTATION.
  METHOD sum_positive.
    total = REDUCE i(
      INIT accumulator = 0
      FOR quantity IN quantities WHERE ( table_line > 0 )
      NEXT accumulator = accumulator + quantity ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(quantities) = VALUE ty_quantities( ( 2 ) ( -4 ) ( 0 ) ( 3 ) ).
    DATA(total) = sum_positive( quantities = quantities ).
    out->write( |Positive total: { total }| ).
  ENDMETHOD.
ENDCLASS.
