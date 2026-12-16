" Example custom object: local tests of ZCL_KB_STOCK_LOOKUP (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS ltc_stock_lookup DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS positive_stock_exists FOR TESTING.
    METHODS zero_stock_exists FOR TESTING.
    METHODS unknown_item_is_missing FOR TESTING.
ENDCLASS.

CLASS ltc_stock_lookup IMPLEMENTATION.
  METHOD positive_stock_exists.
    DATA(stock) = VALUE zcl_kb_stock_lookup=>ty_stock(
      ( item_id = `NUT` quantity = 3 ) ).

    DATA(result) = zcl_kb_stock_lookup=>find_stock(
      stock = stock item_id = `NUT` ).
    cl_abap_unit_assert=>assert_equals( act = result-found exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = result-quantity exp = 3 ).
  ENDMETHOD.

  METHOD zero_stock_exists.
    DATA(stock) = VALUE zcl_kb_stock_lookup=>ty_stock(
      ( item_id = `BOLT` quantity = 0 ) ).

    DATA(result) = zcl_kb_stock_lookup=>find_stock(
      stock = stock item_id = `BOLT` ).
    cl_abap_unit_assert=>assert_equals( act = result-found exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = result-quantity exp = 0 ).
  ENDMETHOD.

  METHOD unknown_item_is_missing.
    DATA(stock) = VALUE zcl_kb_stock_lookup=>ty_stock(
      ( item_id = `BOLT` quantity = 0 ) ).

    DATA(result) = zcl_kb_stock_lookup=>find_stock(
      stock = stock item_id = `PIN` ).
    cl_abap_unit_assert=>assert_equals( act = result-found exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = result-quantity exp = 0 ).
  ENDMETHOD.
ENDCLASS.
