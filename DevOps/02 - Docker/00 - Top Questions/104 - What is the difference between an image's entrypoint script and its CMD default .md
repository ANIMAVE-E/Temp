# What is the difference between an image's entrypoint script and its CMD default arguments

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-an-images-entrypoint-script-and-its-cmd-default-arguments

#### **Interviewer:**

What is the actual difference between an image's entrypoint script pattern and its CMD default arguments?

#### **Himanshu:**

A common well established pattern is having ENTRYPOINT point at a wrapper script rather than the application binary directly.

CMD provides default arguments that script then passes along to the real application.

#### **Interviewer:**

Can you walk through what a fairly typical entrypoint script does step by step?

#### **Himanshu:**

- Validate that required environment variables are set failing fast with a clear error message
- Optionally template a configuration file from environment variables
- Optionally wait for a dependency to become ready before proceeding
- Finally exec the actual application passing along whatever arguments CMD supplied as defaults

#### **Interviewer:**

Why does that specific exec detail matter rather than just calling the application normally?

#### **Himanshu:**

Without exec the shell script itself stays running as PID 1 with the actual application running underneath it as a child process.

That reintroduces the same PID 1 signal handling problem discussed earlier.

#### **Interviewer:**

What is the actual benefit of building this kind of entrypoint script pattern versus simply putting all that logic directly in the application's code?

#### **Himanshu:**

It keeps container specific concerns cleanly separated from the application's own core business logic.

It also makes the exact same image reusable across different deployment contexts.

#### **Interviewer:**

Have you built and relied on an entrypoint script like this for a real production service?

#### **Himanshu:**

Yes. A service's entrypoint script specifically validated required environment variables and waited for the database before exec-ing the real application.

That setup caught several real configuration mistakes early with clear specific error messages.
