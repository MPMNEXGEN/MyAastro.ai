const express = require('express');
const router = express.Router();
const crypto = require('crypto');

/**
 * POST /api/payment/create-order
 * Create Razorpay order (demo mode if credentials not configured).
 * Body: { amountInr, serviceId, userId }
 */
router.post('/create-order', (req, res) => {
  const { amountInr, serviceId, userId = 'demo' } = req.body;

  if (!amountInr || amountInr <= 0) {
    return res.status(400).json({
      success: false,
      error: 'Valid amountInr is required',
      timestamp: new Date().toISOString(),
    });
  }

  const keyId = process.env.RAZORPAY_KEY_ID || 'rzp_demo_key';
  const keySecret = process.env.RAZORPAY_KEY_SECRET || 'rzp_demo_secret';

  // Demo order — replace with real Razorpay API call in production
  const orderId = `order_demo_${Date.now()}`;
  const amountInPaise = amountInr * 100;

  const order = {
    id: orderId,
    amount: amountInPaise,
    currency: 'INR',
    receipt: `receipt_${userId}_${Date.now()}`,
    status: 'created',
    serviceId,
    userId,
    amountInr,
    keyId,
    demoMode: !process.env.RAZORPAY_KEY_ID,
  };

  res.json({
    success: true,
    data: order,
    timestamp: new Date().toISOString(),
  });
});

/**
 * POST /api/payment/verify
 * Verify Razorpay payment signature (demo mode accepts any signature).
 * Body: { razorpayOrderId, razorpayPaymentId, razorpaySignature }
 */
router.post('/verify', (req, res) => {
  const { razorpayOrderId, razorpayPaymentId, razorpaySignature } = req.body;

  if (!razorpayOrderId || !razorpayPaymentId) {
    return res.status(400).json({
      success: false,
      error: 'razorpayOrderId and razorpayPaymentId are required',
      timestamp: new Date().toISOString(),
    });
  }

  const keySecret = process.env.RAZORPAY_KEY_SECRET || 'rzp_demo_secret';

  let isValid = true;

  // Real verification when secret is configured
  if (process.env.RAZORPAY_KEY_SECRET && razorpaySignature) {
    const hmac = crypto
      .createHmac('sha256', keySecret)
      .update(`${razorpayOrderId}|${razorpayPaymentId}`)
      .digest('hex');
    isValid = hmac === razorpaySignature;
  }

  const payment = {
    orderId: razorpayOrderId,
    paymentId: razorpayPaymentId,
    signature: razorpaySignature || 'demo_signature',
    status: isValid ? 'success' : 'failed',
    verifiedAt: new Date().toISOString(),
    demoMode: !process.env.RAZORPAY_KEY_ID,
  };

  if (!isValid) {
    return res.status(400).json({
      success: false,
      error: 'Invalid payment signature',
      data: payment,
      timestamp: new Date().toISOString(),
    });
  }

  res.json({
    success: true,
    data: payment,
    timestamp: new Date().toISOString(),
  });
});

/**
 * POST /api/payment/webhook
 * Razorpay webhook handler — receives payment.captured, payment.failed, order.paid, etc.
 *
 * Razorpay signs the webhook with a webhook secret. The raw body must be used
 * for signature verification (do not parse JSON before verifying).
 *
 * Required env: RAZORPAY_WEBHOOK_SECRET (from Razorpay dashboard → Webhooks)
 */
router.post('/webhook', express.raw({ type: 'application/json' }), (req, res) => {
  const secret = process.env.RAZORPAY_WEBHOOK_SECRET;
  const signature = req.headers['x-razorpay-signature'];

  if (!secret) {
    // Webhook secret not configured — accept in demo mode but log a warning
    console.warn('[webhook] RAZORPAY_WEBHOOK_SECRET not configured (demo mode)');
  } else if (!signature) {
    return res.status(401).json({
      success: false,
      error: 'Missing X-Razorpay-Signature header',
      timestamp: new Date().toISOString(),
    });
  } else {
    const expected = crypto
      .createHmac('sha256', secret)
      .update(req.body)
      .digest('hex');
    if (expected !== signature) {
      return res.status(401).json({
        success: false,
        error: 'Invalid webhook signature',
        timestamp: new Date().toISOString(),
      });
    }
  }

  let event;
  try {
    event = JSON.parse(req.body.toString());
  } catch (err) {
    return res.status(400).json({
      success: false,
      error: 'Invalid JSON payload',
      timestamp: new Date().toISOString(),
    });
  }

  const { event: eventType, payload } = event;

  console.log(`[webhook] Received event: ${eventType}`);

  switch (eventType) {
    case 'payment.captured': {
      const p = payload.payment.entity;
      console.log(`[webhook] Payment captured: ${p.id} (order ${p.order_id}, amount ${p.amount} ${p.currency})`);
      // TODO: Fulfill order / unlock service for order_id: p.order_id
      break;
    }
    case 'payment.failed': {
      const p = payload.payment.entity;
      console.log(`[webhook] Payment failed: ${p.id} (order ${p.order_id})`);
      // TODO: Mark order as failed
      break;
    }
    case 'order.paid': {
      const o = payload.order.entity;
      console.log(`[webhook] Order paid: ${o.id} (amount ${o.amount} ${o.currency})`);
      // TODO: Fulfill order / unlock service for order_id: o.id
      break;
    }
    default:
      console.log(`[webhook] Unhandled event: ${eventType}`);
  }

  res.json({
    success: true,
    received: eventType,
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;