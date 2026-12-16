" Example custom object: ZCL_KB_LABEL_NORMALIZER. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS zcl_kb_label_normalizer DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS normalize
      IMPORTING label TYPE string
      RETURNING VALUE(normalized) TYPE string.
ENDCLASS.

CLASS zcl_kb_label_normalizer IMPLEMENTATION.
  METHOD normalize.
    normalized = to_upper( condense( val = label ) ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(normalized) = normalize( label = `  Small   Batch  ` ).
    out->write( |Label: [{ normalized }]| ).
  ENDMETHOD.
ENDCLASS.
