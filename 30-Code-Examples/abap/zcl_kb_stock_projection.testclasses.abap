" Example custom object: local tests of ZCL_KB_STOCK_PROJECTION (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS ltc_stock_projection DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS includes_boundary_and_maps FOR TESTING.
    METHODS no_match_is_empty FOR TESTING.
ENDCLASS.

CLASS ltc_stock_projection IMPLEMENTATION.
  METHOD includes_boundary_and_maps.
    DATA(stock) = VALUE zcl_kb_stock_projection=>ty_stock(
      ( item_id = `BOLT` quantity = 4 handling_note = `Tray A` )
      ( item_id = `PIN`  quantity = 2 handling_note = `Tray B` )
      ( item_id = `NUT`  quantity = 6 handling_note = `Tray C` ) ).
    DATA(expected) = VALUE zcl_kb_stock_projection=>ty_summary(
      ( item_id = `BOLT` available_quantity = 4 )
      ( item_id = `NUT`  available_quantity = 6 ) ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_kb_stock_projection=>project( stock = stock minimum_quantity = 4 )
      exp = expected ).
  ENDMETHOD.

  METHOD no_match_is_empty.
    DATA(stock) = VALUE zcl_kb_stock_projection=>ty_stock(
      ( item_id = `PIN` quantity = 2 ) ).
    DATA(summary) = zcl_kb_stock_projection=>project(
      stock = stock minimum_quantity = 3 ).

    cl_abap_unit_assert=>assert_equals( act = lines( summary ) exp = 0 ).
  ENDMETHOD.
ENDCLASS.
