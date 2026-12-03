# Settings Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

updateSetting() must only allow ADMIN users to change settings. Fix src/services/SettingsService.js, the
role check is backwards.
