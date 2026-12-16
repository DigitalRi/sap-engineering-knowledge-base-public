" Example custom object: local tests of ZCL_KB_LABEL_NORMALIZER. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS ltc_label_normalizer DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS normalizes_case_and_blanks FOR TESTING.
    METHODS separates_blank_label FOR TESTING.
    METHODS remains_stable FOR TESTING.
ENDCLASS.

CLASS ltc_label_normalizer IMPLEMENTATION.
  METHOD normalizes_case_and_blanks.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_kb_label_normalizer=>normalize( label = `  Small   Batch  ` )
      exp = `SMALL BATCH` ).
  ENDMETHOD.

  METHOD separates_blank_label.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_kb_label_normalizer=>normalize( label = `   ` )
      exp = `` ).
  ENDMETHOD.

  METHOD remains_stable.
    DATA(once) = zcl_kb_label_normalizer=>normalize( label = `  Small Batch` ).
    cl_abap_unit_assert=>assert_equals(
      act = zcl_kb_label_normalizer=>normalize( label = once )
      exp = once ).
  ENDMETHOD.
ENDCLASS.
