*"* -----------------------------------------------------------------------------
*"* ZBP_R_PRA_REQUEST - ABAP Unit test classes for the behavior pool
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA (on-premise, Private Cloud) or SAP BTP ABAP environment
*"* Target release         : S/4HANA 2023 or higher; BTP ABAP environment
*"*                          (RAP BO test double framework availability: verify per release)
*"* ABAP language version  : ABAP for Cloud Development
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT
*"* Required objects       : behavior pool ZBP_R_PRA_REQUEST (local handler lhc_request with
*"*                          FRIENDS ltc_request_handler), BDEF ZR_PRA_REQUEST
*"* Required released APIs : CL_BOTD_TXBUFDBL_BO_TEST_ENV, IF_BOTD_TXBUFDBL_BO_TEST_ENV,
*"*                          IF_BOTD_TXBUFDBL_TEST_DOUBLE, CL_OSQL_TEST_ENVIRONMENT,
*"*                          IF_OSQL_TEST_ENVIRONMENT, CL_RAP_EVENT_TEST_ENVIRONMENT,
*"*                          IF_RAP_EVENT_TEST_ENVIRONMENT, CL_ABAP_UNIT_ASSERT
*"* Clean Core             : Level A
*"* Known limitations      : API usage follows the ABAP Unit cheat sheet (SAP-samples) and the
*"*                          "Test" chapter of the RAP development guide. Whether the managed
*"*                          save in ltc_events is redirected to the SQL test double for
*"*                          ZPRA_REQ must be checked in the target system.
*"* Verification           : Requires target-system verification - not executed.
*"* Used by                : 06-RAP/10-rap-testing.md
*"* -----------------------------------------------------------------------------

"! @testing BDEF:ZR_PRA_REQUEST
CLASS ltc_request_handler DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA txbuf_env TYPE REF TO if_botd_txbufdbl_bo_test_env.
    CLASS-DATA sql_env   TYPE REF TO if_osql_test_environment.

    DATA cut         TYPE REF TO lhc_request.
    DATA test_double TYPE REF TO if_botd_txbufdbl_test_double.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.

    METHODS insert_request
      IMPORTING status       TYPE c
                company_code TYPE c DEFAULT '1010'
      RETURNING VALUE(key)   TYPE sysuuid_x16.

    METHODS submit_sets_status_submitted FOR TESTING.
    METHODS approve_disabled_when_open   FOR TESTING.
    METHODS reject_without_reason_fails  FOR TESTING.
    METHODS invalid_company_code_fails   FOR TESTING.
ENDCLASS.


CLASS ltc_request_handler IMPLEMENTATION.

  METHOD class_setup.
    " Transactional buffer double: EML READ/MODIFY of ZR_PRA_REQUEST inside the
    " handler works on an in-memory buffer, not on the database.
    txbuf_env = cl_botd_txbufdbl_bo_test_env=>create(
      environment_config = cl_botd_txbufdbl_bo_test_env=>prepare_environment_config(
        )->set_bdef_dependencies( bdef_dependencies = VALUE #( ( 'ZR_PRA_REQUEST' ) ) ) ).

    " SQL test double for the released company code view read by the validation.
    sql_env = cl_osql_test_environment=>create(
      i_dependency_list = VALUE #( ( 'I_COMPANYCODE' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    txbuf_env->destroy( ).
    sql_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    txbuf_env->clear_doubles( ).
    sql_env->clear_doubles( ).
    test_double = txbuf_env->get_test_double( 'ZR_PRA_REQUEST' ).
    CREATE OBJECT cut FOR TESTING.
  ENDMETHOD.

  METHOD teardown.
    ROLLBACK ENTITIES.
  ENDMETHOD.

  METHOD insert_request.
    TRY.
        key = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        cl_abap_unit_assert=>fail( 'UUID creation failed' ).
    ENDTRY.

    DATA instances TYPE TABLE FOR CREATE zr_pra_request\\Request.
    instances = VALUE #( ( %key-RequestUUID = key
                           RequestUUID      = key
                           Description      = 'Unit test request'
                           CompanyCode      = company_code
                           CurrencyCode     = 'EUR'
                           OverallStatus    = status
                           %control = VALUE #( RequestUUID   = if_abap_behv=>mk-on
                                               Description   = if_abap_behv=>mk-on
                                               CompanyCode   = if_abap_behv=>mk-on
                                               CurrencyCode  = if_abap_behv=>mk-on
                                               OverallStatus = if_abap_behv=>mk-on ) ) ).
    test_double->insert_test_data( instances = instances ).
  ENDMETHOD.

  METHOD submit_sets_status_submitted.
    DATA(key) = insert_request( status = lhc_request=>status-open ).

    DATA keys     TYPE TABLE FOR ACTION IMPORT zr_pra_request\\Request~submit.
    DATA result   TYPE TABLE FOR ACTION RESULT zr_pra_request\\Request~submit.
    DATA mapped   TYPE RESPONSE FOR MAPPED EARLY zr_pra_request.
    DATA failed   TYPE RESPONSE FOR FAILED EARLY zr_pra_request.
    DATA reported TYPE RESPONSE FOR REPORTED EARLY zr_pra_request.

    keys = VALUE #( ( RequestUUID = key ) ).

    cut->submit( EXPORTING keys     = keys
                 CHANGING  result   = result
                           mapped   = mapped
                           failed   = failed
                           reported = reported ).

    cl_abap_unit_assert=>assert_initial( failed ).
    cl_abap_unit_assert=>assert_equals( act = lines( result ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = result[ 1 ]-%param-OverallStatus
                                        exp = lhc_request=>status-submitted ).
  ENDMETHOD.

  METHOD approve_disabled_when_open.
    DATA(key) = insert_request( status = lhc_request=>status-open ).

    DATA keys               TYPE TABLE FOR INSTANCE FEATURES KEY zr_pra_request\\Request.
    DATA requested_features TYPE STRUCTURE FOR INSTANCE FEATURES REQUEST zr_pra_request\\Request.
    DATA result             TYPE TABLE FOR INSTANCE FEATURES RESULT zr_pra_request\\Request.
    DATA failed             TYPE RESPONSE FOR FAILED EARLY zr_pra_request.
    DATA reported           TYPE RESPONSE FOR REPORTED EARLY zr_pra_request.

    keys = VALUE #( ( RequestUUID = key ) ).
    requested_features = VALUE #( %action-approve = if_abap_behv=>mk-on ).

    cut->get_instance_features( EXPORTING keys               = keys
                                          requested_features = requested_features
                                CHANGING  result             = result
                                          failed             = failed
                                          reported           = reported ).

    cl_abap_unit_assert=>assert_equals( act = result[ 1 ]-%action-approve
                                        exp = if_abap_behv=>fc-o-disabled ).
  ENDMETHOD.

  METHOD reject_without_reason_fails.
    DATA(key) = insert_request( status = lhc_request=>status-submitted ).

    DATA keys     TYPE TABLE FOR ACTION IMPORT zr_pra_request\\Request~reject.
    DATA result   TYPE TABLE FOR ACTION RESULT zr_pra_request\\Request~reject.
    DATA mapped   TYPE RESPONSE FOR MAPPED EARLY zr_pra_request.
    DATA failed   TYPE RESPONSE FOR FAILED EARLY zr_pra_request.
    DATA reported TYPE RESPONSE FOR REPORTED EARLY zr_pra_request.

    keys = VALUE #( ( RequestUUID = key %param-ApprovalComment = `` ) ).

    cut->reject( EXPORTING keys     = keys
                 CHANGING  result   = result
                           mapped   = mapped
                           failed   = failed
                           reported = reported ).

    cl_abap_unit_assert=>assert_equals( act = lines( failed-request ) exp = 1 ).
    cl_abap_unit_assert=>assert_not_initial( reported-request ).
    cl_abap_unit_assert=>assert_initial( result ).
  ENDMETHOD.

  METHOD invalid_company_code_fails.
    " The SQL double for I_CompanyCode contains only 1010, so 9999 is invalid.
    DATA company_codes TYPE STANDARD TABLE OF I_CompanyCode WITH EMPTY KEY.
    company_codes = VALUE #( ( CompanyCode = '1010' ) ).
    sql_env->insert_test_data( i_data = company_codes ).

    DATA(key) = insert_request( status = lhc_request=>status-open company_code = '9999' ).

    DATA keys     TYPE TABLE FOR VALIDATION zr_pra_request\\Request~validateCompanyCode.
    DATA failed   TYPE RESPONSE FOR FAILED LATE zr_pra_request.
    DATA reported TYPE RESPONSE FOR REPORTED LATE zr_pra_request.

    keys = VALUE #( ( RequestUUID = key ) ).

    cut->validatecompanycode( EXPORTING keys     = keys
                              CHANGING  failed   = failed
                                        reported = reported ).

    cl_abap_unit_assert=>assert_equals( act = lines( failed-request ) exp = 1 ).
  ENDMETHOD.

ENDCLASS.


"! Integration-style test: verifies that approving and committing raises
"! the Approved business event. Uses the RAP event test double.
"! @testing BDEF:ZR_PRA_REQUEST
CLASS ltc_events DEFINITION FINAL FOR TESTING
  DURATION MEDIUM RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA event_env TYPE REF TO if_rap_event_test_environment.
    CLASS-DATA sql_env   TYPE REF TO if_osql_test_environment.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.

    METHODS approve_raises_event FOR TESTING.
ENDCLASS.


CLASS ltc_events IMPLEMENTATION.

  METHOD class_setup.
    event_env = cl_rap_event_test_environment=>create(
      VALUE #( ( entity_name = 'ZR_PRA_REQUEST' event_name = 'APPROVED' ) ) ).

    " Keep test data away from real tables (see "Known limitations" in the header).
    sql_env = cl_osql_test_environment=>create(
      i_dependency_list = VALUE #( ( 'ZPRA_REQ' ) ( 'ZPRA_ITEM' ) ( 'I_COMPANYCODE' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    event_env->destroy( ).
    sql_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    event_env->clear( ).
    sql_env->clear_doubles( ).
    DATA company_codes TYPE STANDARD TABLE OF I_CompanyCode WITH EMPTY KEY.
    company_codes = VALUE #( ( CompanyCode = '1010' ) ).
    sql_env->insert_test_data( i_data = company_codes ).
  ENDMETHOD.

  METHOD teardown.
    ROLLBACK ENTITIES.
  ENDMETHOD.

  METHOD approve_raises_event.
    " Arrange: create a submitted request with one item (active instance).
    MODIFY ENTITIES OF zr_pra_request
      ENTITY Request
        CREATE FIELDS ( Description CompanyCode CurrencyCode )
        WITH VALUE #( ( %cid = 'R1' Description = 'Event test'
                        CompanyCode = '1010' CurrencyCode = 'EUR' ) )
        CREATE BY \_Item FIELDS ( Product Quantity OrderUnit NetPrice CurrencyCode )
        WITH VALUE #( ( %cid_ref = 'R1'
                        %target  = VALUE #( ( %cid = 'I1' Product = 'TEST-ARTICLE'
                                              Quantity = 2 OrderUnit = 'PC'
                                              NetPrice = '10.00' CurrencyCode = 'EUR' ) ) ) )
      MAPPED DATA(mapped).

    DATA(key) = mapped-request[ 1 ]-%tky.

    MODIFY ENTITIES OF zr_pra_request
      ENTITY Request EXECUTE submit FROM VALUE #( ( %tky = key ) ).
    COMMIT ENTITIES.

    " Act
    MODIFY ENTITIES OF zr_pra_request
      ENTITY Request EXECUTE approve
        FROM VALUE #( ( %tky = key %param-ApprovalComment = 'ok' ) )
      FAILED DATA(failed).
    COMMIT ENTITIES RESPONSES FAILED DATA(commit_failed).

    " Assert
    cl_abap_unit_assert=>assert_initial( failed ).
    cl_abap_unit_assert=>assert_initial( commit_failed ).

    DATA(event) = event_env->get_event( entity_name = 'ZR_PRA_REQUEST'
                                        event_name  = 'APPROVED' ).
    event->verify( )->is_raised_times( 1 ).

    DATA payload TYPE TABLE FOR EVENT zr_pra_request~Approved.
    payload = event->get_payload( )->*.
    cl_abap_unit_assert=>assert_equals( act = payload[ 1 ]-%param-CompanyCode exp = '1010' ).
  ENDMETHOD.

ENDCLASS.
