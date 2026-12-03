# Shipping Service

A batch request to mark several orders as shipped can contain the same order id more than once. Fix
ShippingService.markShipped() so it only ever ships each distinct order once per call.
