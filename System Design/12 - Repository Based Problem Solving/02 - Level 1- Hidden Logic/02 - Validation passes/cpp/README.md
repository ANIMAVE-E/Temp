# Registration Service

register() correctly validates email format, but that is a separate concern from whether the email is
already registered. Fix registerUser() in services/registrationService.cpp so a duplicate email is rejected.
