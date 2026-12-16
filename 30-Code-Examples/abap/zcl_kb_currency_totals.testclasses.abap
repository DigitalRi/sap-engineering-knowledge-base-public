" Example custom object: local tests of ZCL_KB_CURRENCY_TOTALS. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS ltc_currency_totals DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS keeps_currencies_separate FOR TESTING.
    METHODS empty_input_has_no_totals FOR TESTING.
ENDCLASS.

CLASS ltc_currency_totals IMPLEMENTATION.
  METHOD keeps_currencies_separate.
    DATA(entries) = VALUE zcl_kb_currency_totals=>ty_entries(
      ( currency_code = 'USD' minor_units = 1000 )
      ( currency_code = 'EUR' minor_units =  900 )
      ( currency_code = 'USD' minor_units =  -75 )
      ( currency_code = 'USD' minor_units =  250 ) ).
    DATA(expected) = VALUE zcl_kb_currency_totals=>ty_totals(
      ( currency_code = 'EUR' minor_units =  900 )
      ( currency_code = 'USD' minor_units = 1175 ) ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_kb_currency_totals=>totals_by_currency( entries = entries )
      exp = expected ).
  ENDMETHOD.

  METHOD empty_input_has_no_totals.
    DATA entries TYPE zcl_kb_currency_totals=>ty_entries.
    DATA(totals) = zcl_kb_currency_totals=>totals_by_currency( entries = entries ).
    cl_abap_unit_assert=>assert_equals( act = lines( totals ) exp = 0 ).
  ENDMETHOD.
ENDCLASS.
