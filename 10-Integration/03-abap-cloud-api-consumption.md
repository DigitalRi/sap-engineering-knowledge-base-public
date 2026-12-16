---
id: SAP-INT-API-CONSUMPTION-001
title: "Outbound and inbound APIs in ABAP Cloud: communication scenarios, arrangements, service consumption models, HTTP, OData, SOAP and RFC clients"
domain: INT
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CLOUD-MODEL-001
  - SAP-INT-OVERVIEW-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-SECURITY-001
  - SAP-INT-PATTERNS-001
  - SAP-INT-IDOC-RFC-001
  - SAP-INT-EVENTS-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-UNMANAGED-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-PATTERN-INTEGRATION-001
deployment_models:
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_ON_PREMISE
minimum_release: "BTP ABAP environment and S/4HANA Cloud Public Edition: current; on-premise and Private Edition: ABAP Cloud from 2022, but destination provider classes require target-system verification (see section 4.6)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 14
tags: [abap-cloud, communication-scenario, communication-arrangement, communication-system, communication-user, outbound-service, inbound-service, service-consumption-model, http-client, odata-client, soap-consumption, rfc-consumption, cloud-connector, destination, bgpf, json]
aliases: [cl_web_http_client_manager, cl_http_destination_provider, service consumption model, SCM, communication management, outbound call from ABAP Cloud, consume API ABAP Cloud, IF_HTTP_SERVICE_EXTENSION]
sources: [SRC-INT-003, SRC-INT-004, SRC-INT-005, SRC-INT-006, SRC-INT-007, SRC-INT-008, SRC-INT-009, SRC-CLOUD-004, SRC-RAP-006]
---

# Outbound and inbound APIs in ABAP Cloud

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 14 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - every side-by-side extension and every ABAP Cloud integration uses communication management; ABAP Cloud roles ask for it explicitly |
| Future relevance | High - this is the only integration model available in public cloud and the ABAP environment, and the target model on-premise |
| Clean Core relevance | Level A when only released APIs are used (released client classes, released remote APIs) |
| Products and releases | BTP ABAP environment, S/4HANA Cloud Public Edition; S/4HANA on-premise and Private Edition 2022+ with caveats |
| Deployment models | Public cloud and ABAP environment (full); Private Edition and on-premise (partly; verify per release) |

## 1. Executive summary

ABAP Cloud replaces SM59 destinations, `CL_HTTP_CLIENT` and direct `CALL FUNCTION ... DESTINATION` on
hard-coded destinations with a **communication management** model:

| Object | Who creates it | What it holds |
| --- | --- | --- |
| **Outbound service** | Developer (ADT) | A named outbound endpoint type (HTTP, SOAP, RFC) with a default path prefix |
| **Inbound service** | Developer (ADT) or generated from a service binding or HTTP service | An inbound endpoint (OData service, HTTP service, SOAP) |
| **Communication scenario** | Developer (ADT) | The bundle of inbound and outbound services plus allowed authentication methods; the transportable contract |
| **Communication system** | Administrator (Fiori app) | The remote host, port, Cloud Connector location, users and certificates |
| **Communication user** | Administrator | Technical user for inbound calls |
| **Communication arrangement** | Administrator | Binds a scenario to a system and an authentication method; the runtime configuration |

The developer writes code against the **scenario and service IDs**; the administrator decides **where and
how** the call goes. The same code works in development, test and production without change
(SRC-INT-003, SRC-INT-006).

Outbound calls use released client classes:

| Protocol | Destination | Client | Typed proxy |
| --- | --- | --- | --- |
| HTTP / REST | `CL_HTTP_DESTINATION_PROVIDER` | `CL_WEB_HTTP_CLIENT_MANAGER` -> `IF_WEB_HTTP_CLIENT` | none (JSON with `/UI2/CL_JSON` or XCO) |
| OData V2/V4 | `CL_HTTP_DESTINATION_PROVIDER` | HTTP client as above | Service consumption model, `/IWBEP/CL_CP_FACTORY_REMOTE` |
| SOAP | `CL_SOAP_DESTINATION_PROVIDER` | generated proxy class | Service consumption model (Web Service from WSDL) |
| RFC | `CL_RFC_DESTINATION_PROVIDER` | `CALL FUNCTION ... DESTINATION` or generated proxy | Service consumption model (RFC) |

Inbound calls arrive through RAP service bindings (OData) or HTTP services implementing
`IF_HTTP_SERVICE_EXTENSION`, both published through inbound communication scenarios.

> **Release note:** In the Cloudification Repository on 2026-12-15, `CL_HTTP_DESTINATION_PROVIDER`,
> `CL_SOAP_DESTINATION_PROVIDER` and `CL_RFC_DESTINATION_PROVIDER` are released in the cloud release
> information file, but none of the three is listed in the Private Edition file, while
> `CL_WEB_HTTP_CLIENT_MANAGER`, `IF_HTTP_DESTINATION`, `IF_RFC_DEST`, `CX_RFC_DEST_PROVIDER_ERROR` and
> `CX_SOAP_DESTINATION_ERROR` are (SRC-CLOUD-004). On-premise and Private Edition ABAP Cloud code must
> therefore obtain destinations differently. **Requires target-system verification** before you copy the
> examples below to an on-premise system.

## 2. Learning objectives

1. Explain the six communication management objects and who owns each.
2. Create an outbound service and communication scenario in ADT and describe the administrator's steps.
3. Call a REST API, an OData API, a SOAP service and an RFC function module from ABAP Cloud.
4. Expose an inbound OData service and an inbound HTTP service through a communication scenario.
5. Handle errors, timeouts and HTTP status codes correctly.
6. Make outbound calls asynchronous and reliable with bgPF.
7. State the differences between public cloud, ABAP environment and on-premise for these techniques.

## 3. Prerequisites

- [ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) (SAP-CLOUD-MODEL-001).
- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).
- ADT with an ABAP Cloud project (BTP ABAP environment trial or a system with developer extensibility).

## 4. Conceptual explanation

### 4.1 Why communication management

In classic ABAP the developer often hard-coded an SM59 destination name, and the destination carried host,
user and password. That mixes code with configuration, makes transports system-specific and hides which
remote systems a component talks to.

Communication management separates the **contract** (scenario, transported with the code) from the
**instance** (arrangement, configured per system). The scenario also declares which authentication methods
are allowed, so security reviewers can read the allowed options from a development object
(SRC-INT-003).

### 4.2 Outbound flow

```mermaid
sequenceDiagram
  participant C as ABAP Cloud class
  participant DP as Destination provider
  participant CA as Communication arrangement
  participant CS as Communication system
  participant HC as Web HTTP client
  participant R as Remote API
  C->>DP: create_by_comm_arrangement(comm_scenario, service_id)
  DP->>CA: Find arrangement for scenario (and system id if several)
  CA->>CS: Host, port, Cloud Connector location, auth method, credentials
  DP-->>C: Destination object
  C->>HC: create_by_http_destination(destination)
  C->>HC: build request, execute(method)
  HC->>R: HTTPS request with credentials or token
  R-->>HC: Status, headers, body
  HC-->>C: Response object
```

If a scenario allows several arrangements (for example one per supplier system), the caller passes the
**communication system ID** to pick one (the RFC tutorial shows `comm_system_id`, SRC-INT-007).

### 4.3 Inbound flow

```mermaid
sequenceDiagram
  participant Ext as External system
  participant ICF as ABAP HTTP framework
  participant Auth as Communication user / OAuth
  participant SB as Service binding or HTTP service
  participant BO as RAP BO / handler class
  Ext->>ICF: HTTPS request
  ICF->>Auth: Authenticate against arrangement
  Auth-->>ICF: Technical user with scenario role
  ICF->>SB: Dispatch to inbound service
  SB->>BO: OData request or handle_request()
  BO-->>Ext: Response
```

The communication arrangement for an inbound scenario creates the authorizations for the communication
user. There is no PFCG role maintenance for the technical user in public cloud and the ABAP environment.

### 4.4 Service consumption models

A **service consumption model** (SCM) is an ADT object generated from a remote service's metadata. It
creates typed artefacts so that your code does not build URLs or XML by hand:

| Remote consumption mode | Input metadata | Generated artefacts | Runtime class |
| --- | --- | --- | --- |
| OData | EDMX (`$metadata`) from the Business Accelerator Hub or the service | Abstract entities for entity types, a client proxy model (`repository DEFAULT`, model id, version) | `/IWBEP/CL_CP_FACTORY_REMOTE` (V2 shown in SRC-INT-003) |
| Web Service | WSDL | Proxy class (for example `ZSC_CO_EPM_PRODUCT_SOAP`), request/response types, fault class | Generated proxy plus `CL_SOAP_DESTINATION_PROVIDER` (SRC-INT-005) |
| RFC | Function module metadata exported with transaction `ACO_PROXY` on the provider system | Proxy class with one method per function module, typed parameters | Generated proxy plus `CL_RFC_DESTINATION_PROVIDER` (SRC-INT-004) |

The SCM also shows **code snippets** for each operation, which are a reliable starting point because they
match the generated names in your system.

### 4.5 Destination options

| Method (as seen in SAP tutorials) | When | Note |
| --- | --- | --- |
| `create_by_comm_arrangement( comm_scenario, service_id [, comm_system_id] )` | Standard for productive code | Requires a communication arrangement (SRC-INT-003, SRC-INT-007) |
| `create_by_cloud_destination( i_name = ... )` | ABAP environment calling through a BTP destination (for example via Cloud Connector) | Used in the RFC proxy tutorial (SRC-INT-004); authentication mode parameter requires verification |
| `create_by_url( i_url = ... )` | Tests and trials only | No credentials, no system separation (SRC-INT-005) |

> **Recommended practice:** Use `create_by_comm_arrangement` in productive code. Cloud destinations are
> acceptable in the ABAP environment when the platform team manages destinations centrally, but they move
> configuration out of the ABAP system's communication management and out of its monitoring.

### 4.6 Deployment model differences

| Aspect | BTP ABAP environment | S/4HANA Cloud Public Edition | Private Edition / on-premise (ABAP Cloud) |
| --- | --- | --- | --- |
| Communication management Fiori apps | Yes | Yes | Partly; check release and SAP Fiori app availability |
| Destination provider classes | Released (cloud file) | Released (cloud file) | Not in the Private Edition release file (SRC-CLOUD-004); verify the supported way to obtain `IF_HTTP_DESTINATION` / `IF_RFC_DEST` |
| On-premise reachability | Cloud Connector | Cloud Connector | Direct network |
| Classic alternatives | None | None | Classic ABAP (SM59, `CL_HTTP_CLIENT`) is possible but not ABAP Cloud (Level B/C; `CL_HTTP_CLIENT` is classified *notToBeReleased* with a successor concept, SRC-CLOUD-004) |
| bgPF | Available, preconfigured | Available, preconfigured | From 2023, destination `BGPF` in SBGRFCCONF (SRC-INT-008) |

> **Expert judgment:** On-premise teams often mix: ABAP Cloud code for the business logic and a small,
> documented classic wrapper (Level B/C) that obtains a destination from SM59 and hands an
> `IF_HTTP_DESTINATION` or the response data to the ABAP Cloud part. If you do this, put the wrapper in a
> dedicated package, release it for ABAP Cloud use as a custom API (C1-like for your own objects), and list it
> in the exception register (see SAP-CC-WRAPPER-001).

### 4.7 Authentication methods in a scenario

The business partner tutorial allows **basic**, **X.509** and **OAuth 2.0 with SAML 2.0 bearer assertion**
for principal propagation on the outbound service (SRC-INT-003). Which one the arrangement uses is an
administrator decision, limited by what the scenario allows. Details and the trade-offs are in
[integration security](06-integration-security-and-identity.md).

### 4.8 What you must not do in ABAP Cloud

- Use `CL_HTTP_CLIENT`, `CALL FUNCTION ... DESTINATION 'SM59NAME'` with a literal, or `OPEN DATASET`
  (not released / not permitted in ABAP for Cloud Development).
- Store credentials in code, tables or texts.
- Call non-published APIs of SAP systems (SAP API Policy, SRC-INT-009). Calling released APIs of another SAP
  system through a released client class is fine.

## 5. Internal working and architecture

- **Destination resolution** happens at runtime: the destination provider reads the arrangement and returns
  a destination object that the HTTP or SOAP runtime uses. Certificates and OAuth tokens are handled by the
  runtime; your code never sees them.
- **OAuth token handling:** for OAuth-based arrangements, the runtime fetches and caches tokens.
- **Cloud Connector:** for on-premise targets, the communication system references a Cloud Connector
  location ID; the call is tunnelled. The Cloud Connector must expose the exact resource path or RFC name
  (the RFC tutorial adds `RFC_GET_SYSTEM_INFO` as an exact name and `BAPI_EPM` as a prefix, SRC-INT-007).
- **Logging:** failed outbound calls should be written to an application log (`CL_BALI_LOG`, released) so
  that administrators see them without debugging.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Dev[Development system - transported]
    OS[Outbound service ZOS_SUPPLIER_REST]
    SC[Communication scenario ZCS_SUPPLIER]
    CODE[Class ZCL_SUPPLIER_CLIENT]
    OS --> SC
    CODE -. uses ids .-> SC
  end
  subgraph Prod[Production system - configured]
    CSYS[Communication system SUPPLIER_PRD<br/>host, port, location ID]
    CARR[Communication arrangement<br/>ZCS_SUPPLIER + SUPPLIER_PRD + OAuth]
    CSYS --> CARR
  end
  SC -->|transport| CARR
```

## 6. Business use cases

- **Supplier portal integration:** an ABAP Cloud extension on S/4HANA Cloud calls a supplier's REST API to
  fetch delivery dates for open purchase order items.
- **Side-by-side purchasing approval app (ABAP environment):** reads purchase requisitions through the
  released OData API of S/4HANA and posts approval decisions back.
- **Retail price check:** a RAP action calls a competitor price service through API Management before a
  buyer releases a price change.
- **Legacy ERP bridge:** the ABAP environment calls a BAPI in an on-premise ECC system through the Cloud
  Connector with an RFC service consumption model during a coexistence phase.

## 7. Technical use cases

- Wrapping an external REST API as an ABAP Cloud client class with a typed interface and unit tests.
- Generating an OData client from the EDMX of a released S/4HANA API.
- Publishing a RAP service as an inbound API for Integration Suite.
- Providing a simple webhook endpoint with an HTTP service.
- Decoupling outbound calls from the user transaction with bgPF.

## 8. Step-by-step implementation

### 8.1 Outbound (developer)

1. In ADT, create an **outbound service** (type HTTP, SOAP or RFC). For HTTP, set the **default path prefix**,
   for example `/sap/opu/odata/sap/API_BUSINESS_PARTNER` (SRC-INT-003).
2. Create a **communication scenario**, set allowed instances (for example one instance per client), add the
   outbound service on the *Outbound* tab, select the allowed authentication methods, save and **publish
   locally** (SRC-INT-003).
3. For OData, SOAP or RFC: create a **service consumption model** from the metadata file.
4. Write the client class against the scenario and service IDs.

### 8.2 Outbound (administrator)

1. Create a **communication system**: host, port, optional Cloud Connector location ID, outbound user or
   certificate.
2. Create a **communication arrangement** for the scenario and the system; choose the authentication method.
3. Test the connection from the arrangement app (where offered).

### 8.3 Inbound (developer and administrator)

1. For OData: create a service definition and a service binding of type OData V4 Web API (or V2 if required),
   then add the binding's inbound service to an inbound communication scenario.
2. For plain HTTP: create an **HTTP service** with a handler class implementing `IF_HTTP_SERVICE_EXTENSION`,
   then add it to an inbound scenario (SRC-INT-006).
3. Publish the scenario. The administrator creates a communication user, a communication system for the
   caller and an arrangement (SRC-INT-006).

## 9. Code examples

All classes are **example custom objects**. The examples follow the patterns of the cited SAP tutorials and
the release states in the Cloudification Repository on 2026-12-15. Nothing was executed.

### 9.1 REST call with JSON through a communication arrangement

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment; SAP S/4HANA Cloud Public Edition |
| Target release | Current cloud releases (2611 / 2608 at research date) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: outbound service `ZOS_SUPPLIER_REST`, scenario `ZCS_SUPPLIER`, class `ZCL_SUPPLIER_DELIVERY_CLIENT` |
| Required released APIs | `CL_HTTP_DESTINATION_PROVIDER`, `CL_WEB_HTTP_CLIENT_MANAGER`, `IF_WEB_HTTP_CLIENT`, `IF_WEB_HTTP_REQUEST`, `IF_WEB_HTTP_RESPONSE`, `CX_WEB_HTTP_CLIENT_ERROR`, `CX_HTTP_DEST_PROVIDER_ERROR`, `/UI2/CL_JSON` (release states checked in SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Parameter names of `create_by_comm_arrangement` and the HTTP client methods follow SAP tutorials (SRC-INT-003); the shape of `get_status( )` and the `/UI2/CL_JSON` parameters require verification; on-premise see section 4.6 |
| Verification | Requires target-system verification |

```abap
CLASS zcl_supplier_delivery_client DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_delivery_date,
             purchase_order      TYPE c LENGTH 10,
             purchase_order_item TYPE n LENGTH 5,
             confirmed_date      TYPE d,
             confirmed_quantity  TYPE p LENGTH 13 DECIMALS 3,
           END OF ty_delivery_date,
           ty_delivery_dates TYPE STANDARD TABLE OF ty_delivery_date WITH EMPTY KEY.

    METHODS get_delivery_dates
      IMPORTING iv_purchase_order TYPE ty_delivery_date-purchase_order
      RETURNING VALUE(rt_result)  TYPE ty_delivery_dates
      RAISING   cx_static_check.
ENDCLASS.

CLASS zcl_supplier_delivery_client IMPLEMENTATION.
  METHOD get_delivery_dates.
    DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                             comm_scenario = 'ZCS_SUPPLIER'
                             service_id    = 'ZOS_SUPPLIER_REST' ).

    DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

    TRY.
        DATA(lo_request) = lo_client->get_http_request( ).
        " Path is appended to the default path prefix of the outbound service
        lo_request->set_uri_path( i_uri_path = |/orders/{ iv_purchase_order }/confirmations| ).
        lo_request->set_header_field( i_name = 'Accept' i_value = 'application/json' ).

        DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
        DATA(ls_status)   = lo_response->get_status( ).

        IF ls_status-code <> 200.
          " Map remote errors to your own exception class in productive code
          RAISE EXCEPTION NEW cx_web_http_client_error( ).
        ENDIF.

        /ui2/cl_json=>deserialize(
          EXPORTING json        = lo_response->get_text( )
                    pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          CHANGING  data        = rt_result ).

      CLEANUP.
        lo_client->close( ).
    ENDTRY.
    lo_client->close( ).
  ENDMETHOD.
ENDCLASS.
```

### 9.2 OData V2 client from a service consumption model

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment calling SAP S/4HANA (any edition) |
| Target release | Current cloud releases |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: service consumption model `ZSCM_BUPA` (generated from the Business Partner A2X EDMX), scenario `ZCS_BUPA`, outbound service `ZOS_BUPA_REST`, abstract entity `ZA_BUSINESSPARTNER` (generated) |
| Required released APIs | `/IWBEP/CL_CP_FACTORY_REMOTE`, `CL_HTTP_DESTINATION_PROVIDER`, `CL_WEB_HTTP_CLIENT_MANAGER`; remote: Business Partner (A2X) OData API |
| Clean Core | Level A |
| Known limitations | Generated names (entity set name, abstract entity) depend on your SCM; copy them from the SCM code snippet. Parameter names of `create_v2_remote_proxy` follow the tutorial (SRC-INT-003) and require verification |
| Verification | Requires target-system verification |

```abap
METHOD read_business_partners.
  DATA lt_partners TYPE STANDARD TABLE OF za_businesspartner WITH EMPTY KEY.

  DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                           comm_scenario = 'ZCS_BUPA'
                           service_id    = 'ZOS_BUPA_REST' ).
  DATA(lo_http) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

  DATA(lo_proxy) = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
      is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                          proxy_model_id      = 'ZSCM_BUPA'
                                          proxy_model_version = '0001' )
      io_http_client           = lo_http
      iv_relative_service_root = '' ).   " path prefix is in the outbound service

  DATA(lo_request) = lo_proxy->create_resource_for_entity_set( 'A_BUSINESSPARTNER' )->create_request_for_read( ).

  " Filter, select and page on the server side
  DATA(lo_filter_factory) = lo_request->create_filter_factory( ).
  lo_request->set_filter( lo_filter_factory->create_by_range(
                            iv_property_path = 'BUSINESSPARTNERCATEGORY'
                            it_range         = VALUE /iwbep/t_cp_range( ( sign = 'I' option = 'EQ' low = '2' ) ) ) ).
  lo_request->set_top( 100 ).

  DATA(lo_response) = lo_request->execute( ).
  lo_response->get_business_data( IMPORTING et_business_data = lt_partners ).
ENDMETHOD.
```

### 9.3 SOAP call through a generated proxy

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment |
| Target release | Current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects generated by SCM `ZSC_SCM_PRODUCT`: proxy `ZSC_CO_EPM_PRODUCT_SOAP`, request type `ZSC_REQ_MSG_TYPE`, fault `ZSC_CX_FAULT_MSG_TYPE` (names as in SRC-INT-005) |
| Required released APIs | `CL_SOAP_DESTINATION_PROVIDER`, `CX_SOAP_DESTINATION_ERROR`, `CX_AI_SYSTEM_FAULT` |
| Clean Core | Level A |
| Known limitations | The tutorial uses `create_by_url` because the trial has no destination service; productive code should use `create_by_comm_arrangement` (method availability on the SOAP provider requires verification) |
| Verification | Documentation-verified but unexecuted |

```abap
METHOD get_price.
  TRY.
      DATA(lo_destination) = cl_soap_destination_provider=>create_by_comm_arrangement(
                               comm_scenario = 'ZCS_PRODUCT_SOAP'
                               service_id    = 'ZOS_PRODUCT_SOAP_SPRX' ).   " verify method in your system
      DATA(lo_proxy) = NEW zsc_co_epm_product_soap( destination = lo_destination ).

      DATA(ls_request) = VALUE zsc_req_msg_type( req_msg_type-product = iv_product ).
      lo_proxy->get_price( EXPORTING input  = ls_request
                           IMPORTING output = DATA(ls_response) ).

      rv_price    = ls_response-res_msg_type-price.
      rv_currency = ls_response-res_msg_type-currency.

    CATCH cx_soap_destination_error cx_ai_system_fault INTO DATA(lx_technical).
      " technical problem: log and raise a retryable exception
      RAISE EXCEPTION NEW zcx_price_service( previous = lx_technical retryable = abap_true ).
    CATCH zsc_cx_fault_msg_type INTO DATA(lx_business).
      " business fault defined in the WSDL: not retryable
      RAISE EXCEPTION NEW zcx_price_service( previous = lx_business retryable = abap_false ).
  ENDTRY.
ENDMETHOD.
```

### 9.4 RFC to an on-premise BAPI through the Cloud Connector

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment calling SAP ECC or S/4HANA on-premise |
| Target release | Current ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects: scenario `Z_OUTBOUND_RFC_CSCEN`, outbound RFC service `Z_OUTBOUND_RFC_SRFC`, communication system `Z_ONPREM_ERP` |
| Required released APIs | `CL_RFC_DESTINATION_PROVIDER`, `CX_RFC_DEST_PROVIDER_ERROR`; remote: `BAPI_MATERIAL_GET_DETAIL` is used only as an illustration of a classic BAPI on the remote system |
| Clean Core | Level A in the ABAP environment; the remote BAPI is a classic API (Level B) in the remote system |
| Known limitations | Unreleased DDIC types of the remote system are not available locally; define your own types or use an RFC service consumption model (SRC-INT-007, SRC-INT-004). Cloud Connector must expose the function module name |
| Verification | Documentation-verified but unexecuted |

```abap
METHOD read_material_description.
  TYPES: BEGIN OF ty_material_general,
           matl_desc TYPE c LENGTH 40,
           matl_type TYPE c LENGTH 4,
           matl_group TYPE c LENGTH 9,
         END OF ty_material_general.     " own type: the remote DDIC structure is not released here

  DATA ls_general TYPE ty_material_general.
  DATA lv_message TYPE c LENGTH 255.

  TRY.
      DATA(lo_destination) = cl_rfc_destination_provider=>create_by_comm_arrangement(
                               comm_scenario  = 'Z_OUTBOUND_RFC_CSCEN'
                               service_id     = 'Z_OUTBOUND_RFC_SRFC'
                               comm_system_id = 'Z_ONPREM_ERP' ).
      DATA(lv_destination) = lo_destination->get_destination_name( ).

      CALL FUNCTION 'BAPI_MATERIAL_GET_DETAIL'
        DESTINATION lv_destination
        EXPORTING
          material              = iv_material
        IMPORTING
          material_general_data = ls_general
        EXCEPTIONS
          system_failure        = 1 MESSAGE lv_message
          communication_failure = 2 MESSAGE lv_message
          OTHERS                = 3.

      CASE sy-subrc.
        WHEN 0.
          rv_description = ls_general-matl_desc.
        WHEN 1 OR 2.
          RAISE EXCEPTION NEW zcx_remote_erp( text = lv_message retryable = abap_true ).
        WHEN OTHERS.
          RAISE EXCEPTION NEW zcx_remote_erp( text = 'Unexpected RFC error' retryable = abap_false ).
      ENDCASE.

    CATCH cx_rfc_dest_provider_error INTO DATA(lx_dest).
      RAISE EXCEPTION NEW zcx_remote_erp( previous = lx_dest retryable = abap_false ).
  ENDTRY.
ENDMETHOD.
```

### 9.5 Inbound HTTP service (webhook receiver)

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment; SAP S/4HANA Cloud Public Edition |
| Target release | Current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: HTTP service `ZHTTP_CARRIER_STATUS`, handler `ZCL_CARRIER_STATUS_HANDLER`, table `ZCARRIER_EVT`, inbound scenario `ZCS_CARRIER_INBOUND` |
| Required released APIs | `IF_HTTP_SERVICE_EXTENSION`, `IF_WEB_HTTP_REQUEST`, `IF_WEB_HTTP_RESPONSE`, `/UI2/CL_JSON`, `CL_ABAP_CONTEXT_INFO` |
| Clean Core | Level A |
| Known limitations | Method names on request/response (`get_method`, `get_text`, `get_header_field`, `set_status`) require verification; idempotency logic simplified; for business objects prefer a RAP service over a plain HTTP service |
| Verification | Requires target-system verification |

```abap
CLASS zcl_carrier_status_handler DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_http_service_extension.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_payload,
             event_id    TYPE c LENGTH 36,
             tracking_id TYPE c LENGTH 30,
             status      TYPE c LENGTH 20,
           END OF ty_payload.
ENDCLASS.

CLASS zcl_carrier_status_handler IMPLEMENTATION.
  METHOD if_http_service_extension~handle_request.
    IF request->get_method( ) <> 'POST'.
      response->set_status( i_code = 405 i_reason = 'Method Not Allowed' ).
      RETURN.
    ENDIF.

    DATA ls_payload TYPE ty_payload.
    /ui2/cl_json=>deserialize( EXPORTING json = request->get_text( )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = ls_payload ).

    IF ls_payload-event_id IS INITIAL.
      response->set_status( i_code = 400 i_reason = 'Bad Request' ).
      RETURN.
    ENDIF.

    " Idempotency: the same event id twice must not create two records
    SELECT SINGLE @abap_true FROM zcarrier_evt
      WHERE event_id = @ls_payload-event_id
      INTO @DATA(lv_exists).
    IF lv_exists = abap_true.
      response->set_status( i_code = 200 i_reason = 'Already processed' ).
      RETURN.
    ENDIF.

    INSERT zcarrier_evt FROM @( VALUE #( event_id    = ls_payload-event_id
                                         tracking_id = ls_payload-tracking_id
                                         status      = ls_payload-status
                                         received_at = cl_abap_context_info=>get_system_date( ) ) ).
    response->set_status( i_code = 202 i_reason = 'Accepted' ).
  ENDMETHOD.
ENDCLASS.
```

### 9.6 Asynchronous outbound call with bgPF

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment; S/4HANA Cloud; S/4HANA 2023+ on-premise |
| Target release | Cloud current; on-premise 2023+ with bgRFC destination `BGPF` (SRC-INT-008) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Example custom objects: `ZCL_SEND_PRICE_OPERATION`, `ZCL_PRICE_CLIENT` |
| Required released APIs | `CL_BGMC_PROCESS_FACTORY`, `IF_BGMC_PROCESS_SINGLE_OP`, `IF_BGMC_OP_SINGLE_TX_UNCONTR`, `IF_SERIALIZABLE_OBJECT`, `CX_BGMC` (released in both release files, SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Method names `get_default`, `create`, `set_operation_tx_uncontrolled`, `save_for_execution` from SRC-INT-008; the `execute` method name of the operation interface requires verification. Inside RAP, use the controlled variant and let the RAP runtime commit |
| Verification | Requires target-system verification |

```abap
" Operation: runs later in its own session; must be serializable
CLASS zcl_send_price_operation DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_bgmc_op_single_tx_uncontr.
    INTERFACES if_serializable_object.
    METHODS constructor IMPORTING iv_article TYPE char40 iv_price TYPE decfloat34.
  PRIVATE SECTION.
    DATA mv_article TYPE char40.
    DATA mv_price   TYPE decfloat34.
ENDCLASS.

CLASS zcl_send_price_operation IMPLEMENTATION.
  METHOD constructor.
    mv_article = iv_article.
    mv_price   = iv_price.
  ENDMETHOD.

  METHOD if_bgmc_op_single_tx_uncontr~execute.
    " Remote call happens here, decoupled from the user's transaction
    NEW zcl_price_client( )->send_price( iv_article = mv_article iv_price = mv_price ).
  ENDMETHOD.
ENDCLASS.

" Scheduling, for example in a non-RAP job or service implementation
METHOD schedule_price_publication.
  TRY.
      DATA(lo_process) = cl_bgmc_process_factory=>get_default( )->create( ).
      lo_process->set_operation_tx_uncontrolled( NEW zcl_send_price_operation(
                                                   iv_article = iv_article
                                                   iv_price   = iv_price ) ).
      lo_process->save_for_execution( ).
      COMMIT WORK.          " the bgRFC unit is created with the commit
    CATCH cx_bgmc INTO DATA(lx_bgmc).
      RAISE EXCEPTION NEW zcx_price_publication( previous = lx_bgmc ).
  ENDTRY.
ENDMETHOD.
```

## 10. Explanation of the code

- **9.1:** The code knows only the scenario and service IDs; the arrangement supplies host and credentials.
  The status code is checked before parsing. `close( )` releases the connection; the `CLEANUP` block ensures
  it on exceptions. `/UI2/CL_JSON` is released in both release files (SRC-CLOUD-004); XCO's JSON module
  (`XCO_CP_JSON`) is an alternative.
- **9.2:** The proxy model key (`DEFAULT`, SCM name, version `0001`) is the pattern from the SAP tutorial
  (SRC-INT-003). Filters and `$top` go to the server; never read a whole entity set and filter in ABAP.
- **9.3:** SOAP faults declared in the WSDL arrive as a generated exception class; technical errors as
  `CX_AI_SYSTEM_FAULT` or `CX_SOAP_DESTINATION_ERROR` (SRC-INT-005). The code distinguishes retryable from
  non-retryable errors, which matters for 9.6 and for middleware retries.
- **9.4:** The RFC tutorial pattern: destination from the arrangement, `get_destination_name( )`, classic
  `CALL FUNCTION ... DESTINATION` with `system_failure` and `communication_failure` (SRC-INT-007). Own types
  replace the unreleased remote structure. A BAPI that writes data would also need a remote commit
  (`BAPI_TRANSACTION_COMMIT` in the same RFC session), which is why posting BAPIs through plain RFC from the
  cloud is fragile; prefer released APIs on the remote side.
- **9.5:** The handler returns 202 for accepted events, 200 for duplicates (so the sender stops retrying),
  400 for malformed input and 405 for wrong methods. The duplicate check is the minimal form of idempotency.
- **9.6:** bgPF serialises the operation object and executes it asynchronously after `COMMIT WORK`
  (SRC-INT-008). A failure in the remote call does not roll back the user's work; the bgRFC unit can be
  monitored and restarted (SBGRFCMON on-premise).

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Need to call a remote system from ABAP Cloud] --> B{Protocol?}
  B -- REST/JSON --> C[Outbound HTTP service + scenario<br/>HTTP client + JSON]
  B -- OData --> D[Outbound HTTP service + SCM from EDMX<br/>remote client proxy]
  B -- SOAP --> E[Outbound SOAP service + SCM from WSDL<br/>generated proxy]
  B -- RFC --> F[Outbound RFC service + SCM RFC or CALL FUNCTION DESTINATION]
  C --> G{Caller must wait?}
  D --> G
  E --> G
  F --> G
  G -- no --> H[Wrap call in bgPF operation]
  G -- yes --> I[Synchronous call with timeout and error mapping]
```

## 12. Best practices

1. One **communication scenario per business integration**, not one per developer or per class.
2. Allow only the authentication methods you will actually use; prefer OAuth or certificates.
3. Generate clients with **service consumption models** for OData, SOAP and RFC; do not hand-craft XML.
4. Wrap each remote API in **one client class** behind an interface so that callers and tests do not depend
   on the transport (see SAP-ABAP-OO-001).
5. Distinguish **retryable** (timeouts, 5xx, communication failures) from **non-retryable** errors (4xx,
   business faults).
6. Use **bgPF** for outbound calls that do not need to block the user.
7. Log failures to the **application log** with the remote request ID or correlation ID.
8. Keep `create_by_url` for experiments only.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Scenario not published locally | Arrangement cannot be created | Publish the scenario after each change |
| Path prefix duplicated in code and outbound service | 404 errors | Put the stable prefix in the outbound service, the variable part in code |
| Ignoring HTTP status codes | Error pages parsed as data | Check status before parsing |
| Synchronous remote call inside a RAP save sequence | Long locks, failed saves when the remote system is slow | Raise an event or schedule bgPF |
| Reading remote DDIC types that are not released | Syntax errors in ABAP Cloud | Use SCM-generated types or own types |
| Copying on-premise code with `CL_HTTP_CLIENT` | Not allowed in ABAP Cloud | Use the released web HTTP client |

## 14. Anti-patterns

- **Secrets in code or custom tables.** Credentials belong in communication systems or the destination service.
- **"God client"** that calls every external system through one class with a URL parameter.
- **Remote calls in determinations or validations** that run on every field change.
- **Swallowing exceptions** (`CATCH cx_root.` with no log).

## 15. Performance considerations

- Reuse a client within one logical unit of work instead of creating it per row.
- Use `$batch` or bulk endpoints when sending many records; respect the remote API's rate limits (the SAP API
  Policy mentions per-API rate limits and quotas, SRC-INT-009).
- Set timeouts appropriate to the use case (verify the timeout option in the released HTTP client API of your
  release).
- Prefer server-side filtering and paging (`$filter`, `$select`, `$top`, `$skip`).

## 16. Security considerations

- Inbound communication users have only the authorizations of the scenario; do not give them dialog access.
- Validate all inbound payloads; never trust client-supplied keys for authorization decisions.
- Use principal propagation when the remote system must apply the end user's authorizations; use technical
  users for system-level processes and document the decision.
- Mask personal data in application logs.

## 17. Testing strategies

- **Unit tests:** inject a test double for the client interface (`ZIF_SUPPLIER_CLIENT`) so business logic
  tests never call the network (see SAP-ABAP-UNIT-001).
- **Contract tests:** keep sample responses (JSON, EDMX extracts) in the test class and parse them.
- **Integration tests:** against a sandbox endpoint through a test arrangement.
- **Negative tests:** 401, 404, 429, 500, timeouts, malformed JSON, duplicate inbound events.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| `CX_HTTP_DEST_PROVIDER_ERROR` | No arrangement for the scenario, or several and no system ID passed | Communication arrangement app |
| 401 Unauthorized | Wrong user, expired certificate, OAuth client misconfigured | Communication system, OAuth settings |
| 403 Forbidden | Remote user lacks authorization | Remote system roles |
| 404 Not Found | Path prefix or relative path wrong | Outbound service path prefix, URL in code |
| RFC communication failure from the ABAP environment | Cloud Connector resource not exposed or not reachable | Cloud Connector access control, resource list (SRC-INT-007) |
| bgPF unit not executed on-premise | Destination `BGPF` missing or bgRFC scheduler inactive | SBGRFCCONF, SBGRFCMON (SRC-INT-008) |

## 19. Alternatives and trade-offs

| Approach | When | Trade-off |
| --- | --- | --- |
| Direct call from ABAP Cloud | One or two partners, simple mapping | Less infrastructure; mapping and monitoring in ABAP |
| Call via Integration Suite | Many partners, mappings, protocols | More moving parts, central monitoring and mapping |
| Event instead of outbound call | Several receivers, no answer needed | Needs Event Mesh; receivers pull details |
| Classic SM59 wrapper on-premise | Missing released destination API on-premise | Level B/C, must be governed |

## 20. Real-world enterprise scenarios

**Purchasing: supplier delivery confirmations.** A wholesaler on S/4HANA Cloud Public Edition needed
confirmed delivery dates from three large suppliers' REST APIs. One communication scenario
`ZCS_SUPPLIER_CONFIRMATION` with one outbound service was created; each supplier got its own communication
system and arrangement. The client class takes the communication system ID as a parameter. A nightly
application job calls each supplier through bgPF operations, so a slow supplier does not block the others.

**Retail: store app on the ABAP environment.** A store manager app reads article and stock data through
released S/4HANA OData APIs (SCM-generated clients) and posts stock corrections through a released API.
Principal propagation was chosen so that S/4HANA applies the store manager's plant authorizations.

**Coexistence: ECC and S/4HANA during migration.** During a phased rollout, the ABAP environment calls
ECC BAPIs through RFC via the Cloud Connector for the regions still on ECC. The RFC calls are isolated in one
client class per BAPI; after the cutover the class implementation switches to the released S/4HANA API.

## 21. Hands-on exercises

1. In a BTP ABAP environment trial, create an outbound HTTP service, a scenario and a class that calls a
   public REST API (no authentication). Use `create_by_url` first, then change to an arrangement.
2. Generate an OData SCM from the EDMX of a released S/4HANA API and write a read with `$filter` and `$top`.
3. Create an HTTP service with the handler from 9.5 and test it with an HTTP client tool.
4. Wrap the call from exercise 1 in a bgPF operation and observe execution after `COMMIT WORK`.

## 22. Exercises with reference solutions

**Exercise A.** Your outbound call raises `CX_HTTP_DEST_PROVIDER_ERROR` in test but works in development.
What do you check?

*Solution:* The arrangement in the test system: does one exist for the scenario, is it for the right
communication system, and if the scenario allows several instances, does the code pass the system ID? Also
check whether the scenario version transported to test is published.

**Exercise B.** A RAP action "Release price" must notify an external price engine. The engine is often slow.
Design the call.

*Solution:* Do not call synchronously inside the action. Either raise a RAP business event (if more systems
need it) or schedule a bgPF operation using the **controlled** interface inside RAP, so the call runs after
the commit. The operation logs failures and the unit can be restarted. If the engine must confirm before the
price becomes active, model a status (released / confirmed) and update it from the response or a callback.

**Exercise C.** On-premise S/4HANA 2023, ABAP Cloud development package. `CL_HTTP_DESTINATION_PROVIDER` is
not available. Options?

*Solution:* Check the release state in your system first (ADT, *API state*). If not released, use a governed
classic wrapper (Level B/C) that resolves an SM59 destination and returns an `IF_HTTP_DESTINATION` (released)
or performs the call, released for your ABAP Cloud package as a custom API; or route the call through
Integration Suite. Record the exception.

## 23. Interview questions and answers

1. **What is the difference between a communication scenario and a communication arrangement?** The scenario
   is a development object that bundles services and allowed authentication; it is transported. The
   arrangement is runtime configuration that binds the scenario to a communication system and credentials.
2. **Why not SM59 destinations in ABAP Cloud?** They are not released for ABAP Cloud and mix configuration with
   code; communication management separates contract and configuration and makes the allowed authentication
   explicit.
3. **What is a service consumption model?** A generated ADT object from OData EDMX, WSDL or RFC metadata that
   provides typed proxies and code snippets for remote calls.
4. **How do you call an on-premise BAPI from the ABAP environment?** Cloud Connector exposing the function
   module, communication system with location ID, outbound RFC service in a scenario, arrangement, then
   `CL_RFC_DESTINATION_PROVIDER` and `CALL FUNCTION ... DESTINATION` or an RFC SCM proxy.
5. **How do you expose a custom API inbound?** RAP service binding (OData V4 Web API) or HTTP service, added to
   an inbound communication scenario; administrator creates communication user, system and arrangement.
6. **How do you make an outbound call reliable?** Asynchronous with bgPF (or via middleware queue),
   idempotent receiver, retry only for retryable errors, logging and monitoring.
7. **Which JSON tools are released?** `/UI2/CL_JSON` and `XCO_CP_JSON` appear as released in the
   Cloudification Repository (SRC-CLOUD-004).
8. **What changes between the ABAP environment and on-premise?** Destination providers are cloud-released;
   on-premise needs verification or a governed wrapper; bgPF needs the `BGPF` destination on-premise.
9. **Basic authentication or OAuth for a communication arrangement?** OAuth or certificates where supported;
   basic only for legacy partners, with strong passwords, rotation and network restrictions.
10. **How do you test a client class without the network?** Interface plus test double injected into the
    business logic; contract tests on stored payloads.

## 24. Mastery checklist

- [ ] I can create an outbound service, a scenario and explain the administrator's part.
- [ ] I can call REST, OData, SOAP and RFC endpoints from ABAP Cloud.
- [ ] I can expose an OData and an HTTP inbound service.
- [ ] I can make a call asynchronous with bgPF and explain the transactional consequences.
- [ ] I can explain the on-premise caveats and how to verify release states.
- [ ] I can design error handling with retryable and non-retryable errors.

## 25. Related topics

- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [Integration security](06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)
- [Patterns, error handling and monitoring](07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [IDoc and RFC in a clean core world](05-idoc-rfc-in-a-clean-core-world.md) (SAP-INT-IDOC-RFC-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)
- [Developer extensibility on-premise](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md) (SAP-CLOUD-ONPREM-001)
- [RAP OData V4](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)

## 26. Official documentation and references

- SAP Developers tutorials: business partner outbound call (SRC-INT-003), RFC proxy generation (SRC-INT-004),
  SOAP web services (SRC-INT-005), HTTP service (SRC-INT-006), RFC via communication arrangement (SRC-INT-007).
- Background Processing Framework (SRC-INT-008).
- Cloudification Repository release files (SRC-CLOUD-004).
- RAP service binding documentation (SRC-RAP-006).
- SAP API Policy (SRC-INT-009).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Concepts and steps are documentation-based; method signatures are partly from tutorial
  excerpts.
- Verified against: SRC-INT-003 to SRC-INT-008, SRC-CLOUD-004 (release states of all classes named in the
  metadata tables).
- Not verified: exact signatures of `get_status( )`, `set_uri_path( )`, HTTP request/response helper methods,
  `/UI2/CL_JSON` parameter names, `create_by_comm_arrangement` on `CL_SOAP_DESTINATION_PROVIDER`, the bgPF
  operation method name, the supported destination mechanism for ABAP Cloud on-premise and Private Edition,
  OData V4 remote proxy factory method.
