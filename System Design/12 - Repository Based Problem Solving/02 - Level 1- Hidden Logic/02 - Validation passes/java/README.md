# Registration Service

register() correctly validates email format, but that is a separate concern from whether the email is
already registered. Fix RegistrationService.register() so a duplicate email is rejected.
