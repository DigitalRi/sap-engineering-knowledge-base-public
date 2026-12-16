" Example custom object: local tests of ZCL_KB_QUANTITY_REQUEST. Synthetic fixtures only.
" SAP BTP ABAP environment sandbox, ABAP for Cloud Development.
" Verification: Requires target-system verification. NOT syntax-checked,
" activated, or run in SAP. See 03-abap-boundary-examples.md.

CLASS ltc_quantity_request DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS omission_keeps_prior_value FOR TESTING.
    METHODS accepts_explicit_bounds FOR TESTING.
    METHODS rejects_outside_range FOR TESTING.
ENDCLASS.

CLASS ltc_quantity_request IMPLEMENTATION.
  METHOD omission_keeps_prior_value.
    DATA(decision) = zcl_kb_quantity_request=>decide( current_quantity = 7 ).
    cl_abap_unit_assert=>assert_equals(
      act = decision-status exp = zcl_kb_quantity_request=>status_omitted ).
    cl_abap_unit_assert=>assert_equals( act = decision-quantity exp = 7 ).
  ENDMETHOD.

  METHOD accepts_explicit_bounds.
    DATA(zero) = zcl_kb_quantity_request=>decide(
      current_quantity = 7 requested_quantity = 0 ).
    cl_abap_unit_assert=>assert_equals(
      act = zero-status exp = zcl_kb_quantity_request=>status_accepted ).
    cl_abap_unit_assert=>assert_equals( act = zero-quantity exp = 0 ).

    DATA(upper) = zcl_kb_quantity_request=>decide(
      current_quantity = 7 requested_quantity = 100 ).
    cl_abap_unit_assert=>assert_equals(
      act = upper-status exp = zcl_kb_quantity_request=>status_accepted ).
    cl_abap_unit_assert=>assert_equals( act = upper-quantity exp = 100 ).
  ENDMETHOD.

  METHOD rejects_outside_range.
    DATA(negative) = zcl_kb_quantity_request=>decide(
      current_quantity = 7 requested_quantity = -1 ).
    cl_abap_unit_assert=>assert_equals(
      act = negative-status exp = zcl_kb_quantity_request=>status_rejected ).
    cl_abap_unit_assert=>assert_equals( act = negative-quantity exp = 7 ).

    DATA(too_high) = zcl_kb_quantity_request=>decide(
      current_quantity = 7 requested_quantity = 101 ).
    cl_abap_unit_assert=>assert_equals(
      act = too_high-status exp = zcl_kb_quantity_request=>status_rejected ).
    cl_abap_unit_assert=>assert_equals( act = too_high-quantity exp = 7 ).
  ENDMETHOD.
ENDCLASS.
