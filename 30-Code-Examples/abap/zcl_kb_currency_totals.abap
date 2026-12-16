" Example custom object: ZCL_KB_CURRENCY_TOTALS. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS zcl_kb_currency_totals DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES:
      BEGIN OF ty_amount,
        currency_code TYPE c LENGTH 3,
        minor_units   TYPE i,
      END OF ty_amount,
      ty_entries TYPE STANDARD TABLE OF ty_amount WITH EMPTY KEY,
      ty_totals TYPE SORTED TABLE OF ty_amount WITH UNIQUE KEY currency_code.
    CLASS-METHODS totals_by_currency
      IMPORTING entries TYPE ty_entries
      RETURNING VALUE(totals) TYPE ty_totals.
ENDCLASS.

CLASS zcl_kb_currency_totals IMPLEMENTATION.
  METHOD totals_by_currency.
    LOOP AT entries INTO DATA(entry).
      READ TABLE totals WITH TABLE KEY currency_code = entry-currency_code
        ASSIGNING FIELD-SYMBOL(<total>).
      IF sy-subrc = 0.
        <total>-minor_units = <total>-minor_units + entry-minor_units.
      ELSE.
        INSERT entry INTO TABLE totals.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(entries) = VALUE ty_entries(
      ( currency_code = 'USD' minor_units = 1000 )
      ( currency_code = 'EUR' minor_units =  900 )
      ( currency_code = 'USD' minor_units =  -75 )
      ( currency_code = 'USD' minor_units =  250 ) ).
    DATA(totals) = totals_by_currency( entries = entries ).
    LOOP AT totals INTO DATA(total).
      out->write( |{ total-currency_code }: { total-minor_units } minor units| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
