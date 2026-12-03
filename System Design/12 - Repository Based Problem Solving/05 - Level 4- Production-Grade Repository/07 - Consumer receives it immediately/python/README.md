# User Service

A small layered user backend: repositories/ hold in-memory state, services/ implement the business
logic. Registering a user writes a database record and publishes a "user registered" event. A welcome
email consumer reacts to the event by immediately looking up the user's email.

register_user(user_id, email) must not publish the event until the database write has actually
committed. Fix services/user_service.py so the welcome email consumer can always find the user's email.
