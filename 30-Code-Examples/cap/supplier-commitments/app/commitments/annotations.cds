/* -----------------------------------------------------------------------------
 * app/commitments/annotations.cds - Fiori elements UI annotations
 * -----------------------------------------------------------------------------
 * SAP product            : CAP with SAP Fiori elements for OData V4
 * Target release         : @sap/cds 10.x; SAPUI5 current (1.154 observed on npm)
 * ABAP language version  : Not applicable
 * Deployment model       : BTP_CLOUD_FOUNDRY (UI via HTML5 repo and Work Zone)
 * Required objects       : srv/commitment-service.cds
 * Required released APIs : none
 * Clean Core             : Not applicable
 * Known limitations      : List report and object page basics only; no value helps.
 * Verification           : Illustrative or pseudocode - not rendered in a browser.
 * Used by                : 09-CAP-Fullstack/05-sapui5-and-fiori-elements.md
 * ---------------------------------------------------------------------------*/
using CommitmentService as service from '../../srv/commitment-service';

annotate service.Commitments with @(
  UI.HeaderInfo: {
    TypeName      : 'Commitment',
    TypeNamePlural: 'Commitments',
    Title         : { Value: purchaseOrder },
    Description   : { Value: purchaseOrderItem }
  },
  UI.SelectionFields: [ supplierId, status_code, requestedDate ],
  UI.LineItem: [
    { Value: purchaseOrder,     Label: 'Purchase Order' },
    { Value: purchaseOrderItem, Label: 'Item' },
    { Value: supplierId,        Label: 'Supplier' },
    { Value: requestedQuantity, Label: 'Requested Qty' },
    { Value: confirmedQuantity, Label: 'Confirmed Qty' },
    { Value: status_code,       Label: 'Status' },
    { $Type: 'UI.DataFieldForAction', Action: 'CommitmentService.confirm', Label: 'Confirm' }
  ],
  UI.Facets: [
    { $Type: 'UI.ReferenceFacet', Label: 'Commitment', Target: '@UI.FieldGroup#Main' }
  ],
  UI.FieldGroup #Main: {
    Data: [
      { Value: material },
      { Value: requestedQuantity },
      { Value: requestedDate },
      { Value: confirmedQuantity },
      { Value: confirmedDate }
    ]
  }
);
