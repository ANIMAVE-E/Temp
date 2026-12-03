# Settings Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

update_setting() must only allow ADMIN users to change settings. Fix services/settings_service.py, the role
check is backwards.
