/* -----------------------------------------------------------------------------
 * db/schema.cds - domain model of the supplier commitments example
 * -----------------------------------------------------------------------------
 * SAP product            : SAP Cloud Application Programming Model (CAP), Node.js
 * Target release         : @sap/cds 10.x (latest observed 10.2.2 on 2026-12-15)
 * ABAP language version  : Not applicable
 * Deployment model       : BTP_CLOUD_FOUNDRY (also BTP_KYMA); SQLite locally
 * Required objects       : @sap/cds, @cap-js/sqlite (local), @cap-js/hana (cloud)
 * Required released APIs : none in this file
 * Clean Core             : Not applicable (BTP side); the app calls only released S/4 APIs
 * Known limitations      : Simplified model; no currency/unit handling, no texts.
 * Verification           : Illustrative or pseudocode - not compiled or executed.
 * Used by                : 09-CAP-Fullstack/01-cap-overview.md, 03-cap-service-with-hana-cloud.md
 * ---------------------------------------------------------------------------*/
namespace scm.commit;

using { cuid, managed, sap.common.CodeList } from '@sap/cds/common';

/** Status of a supplier commitment (code list, like a domain with fixed values) */
entity CommitmentStatus : CodeList {
  key code : String(1);   // O = open, C = confirmed, R = rejected
}

/** One commitment = a supplier's answer to a purchase order item */
entity Commitments : cuid, managed {
  purchaseOrder     : String(10) @mandatory;
  purchaseOrderItem : String(5)  @mandatory;
  supplierId        : String(10) @mandatory;   // S/4HANA supplier number
  material          : String(40);
  requestedQuantity : Decimal(13, 3);
  confirmedQuantity : Decimal(13, 3);
  requestedDate     : Date;
  confirmedDate     : Date;
  status            : Association to CommitmentStatus default 'O';
  notes             : Composition of many CommitmentNotes on notes.commitment = $self;
}

/** Free-text conversation between buyer and supplier */
entity CommitmentNotes : cuid, managed {
  commitment : Association to Commitments;
  text       : String(1000);
}
