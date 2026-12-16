/* -----------------------------------------------------------------------------
 * srv/commitment-service.js - service implementation (event handlers)
 * -----------------------------------------------------------------------------
 * SAP product            : SAP Cloud Application Programming Model (CAP), Node.js
 * Target release         : @sap/cds 10.x
 * ABAP language version  : Not applicable
 * Deployment model       : BTP_CLOUD_FOUNDRY, BTP_KYMA
 * Required objects       : srv/commitment-service.cds; cds.requires.API_BUSINESS_PARTNER
 *                          configured in package.json (destination S4HANA in production)
 * Required released APIs : API_BUSINESS_PARTNER
 * Clean Core             : Level A for the S/4 call
 * Known limitations      : No retry/circuit breaker shown; error texts not translated.
 * Verification           : Illustrative or pseudocode - not executed. Handler API
 *                          (cds.ApplicationService, before/on/after, req.reject,
 *                          req.subject, cds.connect.to) follows capire documentation.
 * Used by                : 09-CAP-Fullstack/01-cap-overview.md, 04-cap-consuming-s4hana-apis.md
 * ---------------------------------------------------------------------------*/
const cds = require('@sap/cds');

module.exports = class CommitmentService extends cds.ApplicationService {
  async init() {
    const { Commitments, Suppliers } = this.entities;

    // Validation before write - comparable to a RAP validation
    this.before(['CREATE', 'UPDATE'], Commitments, (req) => {
      const { confirmedQuantity, requestedQuantity } = req.data;
      if (confirmedQuantity != null && confirmedQuantity < 0) {
        req.error(400, 'Confirmed quantity must not be negative', 'confirmedQuantity');
      }
      if (confirmedQuantity != null && requestedQuantity != null &&
          confirmedQuantity > requestedQuantity) {
        req.warn('Confirmed quantity exceeds requested quantity');
      }
    });

    // Bound action "confirm" - comparable to a RAP action
    this.on('confirm', Commitments, async (req) => {
      const { quantity, date } = req.data;
      const current = await SELECT.one.from(req.subject);
      if (!current) return req.reject(404, 'Commitment not found');
      if (current.status_code !== 'O') return req.reject(409, 'Only open commitments can be confirmed');
      await UPDATE(req.subject).with({
        confirmedQuantity: quantity,
        confirmedDate: date,
        status_code: 'C'
      });
      return SELECT.one.from(req.subject);
    });

    this.on('reject', Commitments, async (req) => {
      await UPDATE(req.subject).with({ status_code: 'R' });
    });

    // Delegate reads of the remote entity to S/4HANA (or to the mock locally)
    const bupa = await cds.connect.to('API_BUSINESS_PARTNER');
    this.on('READ', Suppliers, (req) => bupa.run(req.query));

    return super.init();
  }
};
