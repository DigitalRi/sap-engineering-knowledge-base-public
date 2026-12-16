/* -----------------------------------------------------------------------------
 * test/commitment-service.test.js - API-level tests with cds.test
 * -----------------------------------------------------------------------------
 * SAP product            : CAP Node.js testing (cds.test with Jest)
 * Target release         : @sap/cds 10.x
 * ABAP language version  : Not applicable
 * Deployment model       : Local (SQLite in-memory)
 * Required objects       : Whole project; test data in db/data (not included)
 * Required released APIs : none (remote service is mocked automatically locally)
 * Clean Core             : Not applicable
 * Known limitations      : Assumes mock users from package.json and sample data.
 * Verification           : Illustrative or pseudocode - not executed.
 * Used by                : 09-CAP-Fullstack/01-cap-overview.md
 * ---------------------------------------------------------------------------*/
const cds = require('@sap/cds');
const { GET, POST, expect } = cds.test(__dirname + '/..');

describe('CommitmentService', () => {
  it('lets a supplier read only own commitments', async () => {
    const { data } = await GET('/commitments/Commitments', { auth: { username: 'sam', password: 'dev' } });
    for (const c of data.value) expect(c.supplierId).to.equal('17300001');
  });

  it('rejects anonymous access', async () => {
    await expect(GET('/commitments/Commitments')).to.be.rejectedWith(/401/);
  });

  it('rejects a negative confirmed quantity', async () => {
    await expect(POST('/commitments/Commitments',
      { purchaseOrder: '4500000001', purchaseOrderItem: '00010', supplierId: '17300001', confirmedQuantity: -1 },
      { auth: { username: 'anna', password: 'dev' } }
    )).to.be.rejectedWith(/400/);
  });
});
