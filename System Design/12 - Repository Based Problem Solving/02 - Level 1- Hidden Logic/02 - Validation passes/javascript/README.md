# Registration Service

A layered backend: exceptions/ has a DomainException hierarchy, models/ define the User entity,
repositories/ hold in-memory state, validators/ checks request shape, services/ implement the business logic.

register() correctly validates email format, but that is a separate concern from whether the email is
already registered. Fix src/services/RegistrationService.js so a duplicate email is rejected.
