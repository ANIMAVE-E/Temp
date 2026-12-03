# How does Compose handle service dependencies with depends_on

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-compose-handle-service-dependencies-with-depends-on

#### **Interviewer:**

How does Docker Compose handle service dependencies with depends_on?

#### **Himanshu:**

It controls the order in which services are started.

It ensures a dependency starts before the service that depends on it.

Without depends_on Compose starts services roughly in parallel with no guaranteed ordering.

#### **Interviewer:**

Does depends_on guarantee the dependency is ready not just started?

#### **Himanshu:**

By default no. This trips a lot of people up the first time they run into it.

Plain depends_on only waits for the dependency's container process to start.

Not for the application inside it to be ready to accept connections.

A database container can be started while Postgres itself is still initializing internally.

#### **Interviewer:**

How would you wait for a dependency to be ready?

#### **Himanshu:**

Depends_on supports a condition called service_healthy.

It waits for the dependency's own healthcheck to pass not just for its process to start.

- Define a healthcheck on the dependency service that verifies it is truly ready
- Set condition service_healthy on the depends_on entry for the dependent service
- Compose will now wait for that healthcheck to report healthy before starting the dependent service

#### **Interviewer:**

If you cannot rely on a healthcheck are there other common approaches?

#### **Himanshu:**

A wrapper script inside the dependent service's own container that polls the dependency until it responds is a common pattern.

It is a bit more manual than a healthcheck based depends_on but it works reliably when you cannot easily define a healthcheck on the dependency itself.

#### **Interviewer:**

Have you hit a bug caused by relying on plain depends_on without a healthcheck condition?

#### **Himanshu:**

Yes. A backend service kept failing its first few connection attempts to the database on every single startup.

Depends_on only waited for the database container to start not for Postgres inside it to finish initializing.

The application did have its own retry logic so it eventually connected successfully after a few seconds.

Those early failed attempts were cluttering the logs and occasionally causing confusing false alarms in monitoring.

Adding a proper healthcheck and switching to condition service_healthy eliminated those startup failures cleanly.
