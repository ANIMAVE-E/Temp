# Shipping Service

A batch request to mark several orders as shipped can contain the same order id more than once. Fix
services/shipping_service.py's mark_shipped() so it only ever ships each distinct order once per call.
