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

module.exports = router;