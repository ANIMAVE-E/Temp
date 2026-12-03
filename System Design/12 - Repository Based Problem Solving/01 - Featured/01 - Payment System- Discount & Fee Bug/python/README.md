# Payment System

A small backend service that processes payments: applies a discount, calculates tax, and charges a flat processing fee.

Finance flagged that customers with a discount code are being charged the wrong final amount. Fix the service layer in `src/services/` so every test in `test/` passes.

Rule: discounts apply to the pre-tax subtotal, tax is calculated on the discounted amount, and the flat processing fee is added last, never discounted, never taxed.
