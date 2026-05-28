const assert = require('node:assert/strict');
const { createHmac } = require('node:crypto');
const test = require('node:test');

const { createPaymentLink, verifyWebhook } = require('../examples/node-backend/makepay');

test('createPaymentLink sends game metadata to MakePay', async () => {
  const result = await createPaymentLink({
    title: '1000 Credits',
    amount: '9.99',
    currency: 'USD',
    sku: 'credits_1000',
    player_id: 'player-123',
  }, {
    env: {
      MAKEPAY_KEY_ID: 'mk_test',
      MAKEPAY_KEY_SECRET: 'mksec_test',
      MAKEPAY_BASE_URL: 'https://www.makecrypto.io',
    },
    fetchImpl: async (url, options) => {
      assert.equal(url, 'https://www.makecrypto.io/api/partner/v1/makepay/payment-links');
      assert.equal(options.headers['X-MakeCrypto-Key-Id'], 'mk_test');
      const body = JSON.parse(options.body);
      assert.equal(body.payload.metadata.platform, 'godot');
      assert.equal(body.payload.metadata.playerId, 'player-123');

      return {
        ok: true,
        text: async () => JSON.stringify({
          paymentLink: {
            uid: 'pay_123',
            checkoutUrl: 'https://makepay.io/payment/pay_123',
          },
        }),
      };
    },
  });

  assert.equal(result.uid, 'pay_123');
  assert.equal(result.checkoutUrl, 'https://makepay.io/payment/pay_123');
});

test('verifyWebhook accepts signed MakePay webhook bodies', () => {
  const rawBody = '{"type":"payment.paid"}';
  const timestamp = Math.floor(Date.now() / 1000);
  const digest = createHmac('sha256', 'whsec_test').update(`${timestamp}.${rawBody}`).digest('hex');

  assert.equal(verifyWebhook(rawBody, `t=${timestamp},v1=${digest}`, 'whsec_test'), true);
});

