" Example custom object: local tests of ZCL_KB_QUANTITY_SUM (synthetic fixtures only).
" Target: SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification; NOT syntax-checked,
" activated, or executed in SAP. See 02-self-contained-abap-examples.md.

CLASS ltc_quantity_sum DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS sums_only_positives FOR TESTING.
    METHODS empty_is_zero FOR TESTING.
ENDCLASS.

CLASS ltc_quantity_sum IMPLEMENTATION.
  METHOD sums_only_positives.
    DATA(quantities) = VALUE zcl_kb_quantity_sum=>ty_quantities(
      ( 2 ) ( -4 ) ( 0 ) ( 3 ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = 5
      act = zcl_kb_quantity_sum=>sum_positive( quantities = quantities ) ).
  ENDMETHOD.

  METHOD empty_is_zero.
    DATA quantities TYPE zcl_kb_quantity_sum=>ty_quantities.
    cl_abap_unit_assert=>assert_equals(
      exp = 0
      act = zcl_kb_quantity_sum=>sum_positive( quantities = quantities ) ).
  ENDMETHOD.
ENDCLASS.
