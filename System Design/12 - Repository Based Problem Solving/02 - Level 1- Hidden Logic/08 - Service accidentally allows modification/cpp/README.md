# Settings Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

updateSetting() must only allow ADMIN users to change settings. Fix updateSetting() in
services/settingsService.cpp, the role check is backwards.
