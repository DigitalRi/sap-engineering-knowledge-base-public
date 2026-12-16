# ABAP CDS annotations

Use the annotation supported by the **entity kind, annotation scope and consumer**. These names are references, not an activation-tested CDS definition.

| Need | Annotation | Verify |
| --- | --- | --- |
| Human-readable title | `@EndUserText.label` | Locate it on the intended entity or element; verify the rendered label. |
| Row-level read restriction | `@AccessControl.authorizationCheck: #CHECK` | Define matching DCL and test the entity actually read. An annotation alone does not protect data if no role exists. |
| Amount or quantity semantics | `@Semantics.amount.currencyCode` / `@Semantics.quantity.unitOfMeasure` | Refer to the correct currency/unit element in the exposed entity. Verify metadata and display using multiple fixture units. |
| List or object page layout | `@UI.lineItem` / `@UI.identification` | Check the consuming projection, qualifier and OData metadata. UI visibility is not authorization. |
| Fiori value help | `@Consumption.valueHelpDefinition` | Check value-help entity/element, metadata exposure, authorizations and dependent filters. |
| Separate presentation metadata | `@Metadata.allowExtensions: true` and `@Metadata.layer` | Header opt-in and extension layer are different settings. Use only annotations permitted in the extension. |

**When a UI annotation appears ignored:** Compare ADT **Active Annotations** and **Annotation Propagation** with the service's actual `$metadata`. Check whether the value is defined locally, inherited or set by a higher-priority extension. Do not copy DDIC-based view annotations into a view entity without checking support.

**References:** [SAP CDS annotations](https://help.sap.com/docs/abap-cloud/abap-rap/cds-annotations) · [SAP Metadata Extensions](https://help.sap.com/docs/abap-cloud/abap-data-models/metadata-extensions) · [SAP authorization checks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/accesscontrol-authorizationcheck?locale=en-US&state=PRODUCTION&version=classic_2025) · [Annotation module](../05-CDS/03-annotations.md)

[Machine-readable metadata (YAML)](02-cds-annotations.meta.yaml)
