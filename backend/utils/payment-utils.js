const crypto = require('crypto');
const Razorpay = require('razorpay');
const env = require('../config/env');

/**
 * Razorpay utility: order creation and payment signature verification.
 *
 * Razorpay is initialized lazily so the server can start in demo mode
 * when RAZORPAY_KEY_ID / RAZORPAY_KEY_SECRET are not configured.
 */

let razorpay = null;

function getRazorpay() {
  if (!razorpay) {
    if (!env.RAZORPAY_KEY_ID || !env.RAZORPAY_KEY_SECRET) {
      throw new Error(
        'Razorpay credentials not configured. Set RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET in .env'
      );
    }
    razorpay = new Razorpay({
      key_id: env.RAZORPAY_KEY_ID,
      key_secret: env.RAZORPAY_KEY_SECRET,
    });
  }
  return razorpay;
}

function isDemoMode() {
  return !env.RAZORPAY_KEY_ID || !env.RAZORPAY_KEY_SECRET;
}

/**
 * Create a Razorpay order.
 * @param {Object} options
 * @param {number|string} options.amount - amount in major currency units (e.g. INR 100)
 * @param {string} [options.currency='INR']
 * @param {string} [options.receipt]
 * @param {Object} [options.notes]
 * @returns {Promise<Object>} razorpay order (or demo mock when credentials are absent)
 */
async function createOrder({ amount, currency = 'INR', receipt, notes = {} }) {
  // Demo mode: return a mock order when Razorpay is not configured
  if (isDemoMode()) {
    const orderId = `order_demo_${Date.now()}`;
    return {
      id: orderId,
      amount: Math.round(parseFloat(amount) * 100),
      currency,
      receipt: receipt || `receipt_${Date.now()}`,
      status: 'created',
      createdAt: Math.floor(Date.now() / 1000),
      demo: true,
    };
  }

  const order = await getRazorpay().orders.create({
    amount: Math.round(parseFloat(amount) * 100), // convert to paise
    currency,
    receipt: receipt || `receipt_${Date.now()}`,
    notes,
  });
  return {
    id: order.id,
    amount: order.amount,
    currency: order.currency,
    receipt: order.receipt,
    status: order.status,
    createdAt: order.created_at,
  };
}

/**
 * Verify Razorpay payment signature.
 * @param {Object} payload
 * @param {string} payload.razorpay_order_id
 * @param {string} payload.razorpay_payment_id
 * @param {string} payload.razorpay_signature
 * @returns {boolean} true if signature matches (demo mode accepts demo orders)
 */
function verifySignature({ razorpay_order_id, razorpay_payment_id, razorpay_signature }) {
  // Demo mode: accept verification for demo orders
  if (isDemoMode()) {
    return String(razorpay_order_id).startsWith('order_demo');
  }

  const body = razorpay_order_id + '|' + razorpay_payment_id;
  const expected = crypto
    .createHmac('sha256', env.RAZORPAY_KEY_SECRET)
    .update(body)
    .digest('hex');
  return expected === razorpay_signature;
}

module.exports = {
  getRazorpay,
  createOrder,
  verifySignature,
  isDemoMode,
};
