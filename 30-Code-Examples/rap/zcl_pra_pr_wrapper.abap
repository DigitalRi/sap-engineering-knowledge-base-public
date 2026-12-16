*"* -----------------------------------------------------------------------------
*"* ZIF_PRA_PR_WRAPPER / ZCL_PRA_PR_WRAPPER - classic-ABAP wrapper around BAPI_PR_CREATE
*"* (interface and class shown in one file for brevity)
*"* -----------------------------------------------------------------------------
*"* SAP product            : SAP S/4HANA on-premise or Private Cloud (not available in
*"*                          Public Cloud or BTP ABAP environment, where classic code is impossible)
*"* Target release         : S/4HANA 2022 or higher
*"* ABAP language version  : Standard ABAP (wrapper, Clean Core Level B) - the interface is
*"*                          released for use in ABAP for Cloud Development (C1, use system-internally)
*"* Deployment model       : S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD
*"* Required objects       : function module BAPI_PR_CREATE, structures BAPIMEREQHEADER,
*"*                          BAPIMEREQHEADERX, BAPIMEREQITEMIMP, BAPIMEREQITEMX, BAPIRET2
*"* Required released APIs : none (the wrapper itself is what gets released)
*"* Clean Core             : Level B - wrapper around a classic API (BAPI), following the
*"*                          pattern of SAP's "ABAP Cloud API Enablement Guidelines" tutorial
*"* Known limitations      : Pattern taken from the developers.sap.com tutorial series on
*"*                          BAPI_PR_CREATE. BAPI parameter and field names are from common
*"*                          usage and must be checked in SE37 of the target system. No
*"*                          account assignment, no long texts. Prefer the released BO
*"*                          interface I_PurchaseRequisitionTP where it covers the need.
*"* Verification           : Requires target-system verification - not executed.
*"* Used by                : 06-RAP/06-unmanaged-and-legacy-wrapping.md
*"* -----------------------------------------------------------------------------

" ---- Interface (released C1 so that ABAP Cloud code can call it) -----------
INTERFACE zif_pra_pr_wrapper PUBLIC.
  TYPES:
    " Shadow types: own types so that ABAP Cloud callers never see BAPI types
    BEGIN OF ty_header,
      pr_type TYPE c LENGTH 4,
    END OF ty_header,
    BEGIN OF ty_item,
      preq_item TYPE n LENGTH 5,
      material  TYPE c LENGTH 40,
      plant     TYPE c LENGTH 4,
      pur_group TYPE c LENGTH 3,
      quantity  TYPE p LENGTH 7 DECIMALS 3,
      unit      TYPE c LENGTH 3,
      deliv_date TYPE d,
    END OF ty_item,
    ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,
    BEGIN OF ty_message,
      type    TYPE c LENGTH 1,
      id      TYPE c LENGTH 20,
      number  TYPE n LENGTH 3,
      message TYPE c LENGTH 220,
    END OF ty_message,
    ty_messages TYPE STANDARD TABLE OF ty_message WITH EMPTY KEY,
    ty_pr_number TYPE c LENGTH 10.

  METHODS create_requisition
    IMPORTING header           TYPE ty_header
              items            TYPE ty_items
              test_run         TYPE abap_bool DEFAULT abap_false
    EXPORTING requisition      TYPE ty_pr_number
    RETURNING VALUE(messages)  TYPE ty_messages.
ENDINTERFACE.


" ---- Wrapper class (Standard ABAP, not released itself) ---------------------
CLASS zcl_pra_pr_wrapper DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    INTERFACES zif_pra_pr_wrapper.
    CLASS-METHODS create_instance
      RETURNING VALUE(result) TYPE REF TO zif_pra_pr_wrapper.
ENDCLASS.


CLASS zcl_pra_pr_wrapper IMPLEMENTATION.

  METHOD create_instance.
    " A factory class (released C1 as well) is used in SAP's tutorial;
    " a static factory method keeps this example short.
    result = NEW zcl_pra_pr_wrapper( ).
  ENDMETHOD.

  METHOD zif_pra_pr_wrapper~create_requisition.
    DATA pr_header  TYPE bapimereqheader.
    DATA pr_headerx TYPE bapimereqheaderx.
    DATA pr_items   TYPE STANDARD TABLE OF bapimereqitemimp.
    DATA pr_itemsx  TYPE STANDARD TABLE OF bapimereqitemx.
    DATA return     TYPE STANDARD TABLE OF bapiret2.

    pr_header-pr_type  = header-pr_type.
    pr_headerx-pr_type = abap_true.

    LOOP AT items INTO DATA(item).
      APPEND VALUE #( preq_item  = item-preq_item
                      material   = item-material
                      plant      = item-plant
                      pur_group  = item-pur_group
                      quantity   = item-quantity
                      unit       = item-unit
                      deliv_date = item-deliv_date ) TO pr_items.
      APPEND VALUE #( preq_item  = item-preq_item
                      preq_itemx = abap_true
                      material   = abap_true
                      plant      = abap_true
                      pur_group  = abap_true
                      quantity   = abap_true
                      unit       = abap_true
                      deliv_date = abap_true ) TO pr_itemsx.
    ENDLOOP.

    " The BAPI posts with CALL FUNCTION ... IN UPDATE TASK internally. Inside RAP
    " it may therefore only be called (with test_run = abap_false) in the late
    " save phase, i.e. in save / save_modified. A test run is allowed earlier.
    CALL FUNCTION 'BAPI_PR_CREATE'
      EXPORTING
        prheader  = pr_header
        prheaderx = pr_headerx
        testrun   = test_run
      IMPORTING
        number    = requisition
      TABLES
        return    = return
        pritem    = pr_items
        pritemx   = pr_itemsx.

    " No BAPI_TRANSACTION_COMMIT: RAP owns the LUW and commits.
    messages = VALUE #( FOR r IN return
                        ( type = r-type id = r-id number = r-number message = r-message ) ).
  ENDMETHOD.

ENDCLASS.
