# Shipping Service

A layered backend: exceptions/ has a DomainException hierarchy, models/ define the Order entity and its
status enum, repositories/ hold in-memory state, services/ implement the business logic.

A batch request to mark several orders as shipped can contain the same order id more than once. Fix
src/services/ShippingService.js so markShipped() only ever ships each distinct order once per call.
