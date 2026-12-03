# What is the difference between application logs and container runtime logs

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-application-logs-and-container-runtime-logs

#### **Interviewer:**

What is the difference between application logs and container runtime logs?

#### **Himanshu:**

Application logs come from your own actual code. Request handling. Business logic. Errors and warnings your application deliberately chooses to record.

Container runtime logs come from the Docker daemon and container engine itself.

#### **Interviewer:**

Where would you go to look at each of these two categories specifically?

#### **Himanshu:**

Docker logs against a specific container shows that container's own stdout and stderr output.

Runtime level events instead show up in the Docker daemon's own logs typically accessible through journalctl on systemd based systems.

#### **Interviewer:**

Can you give a concrete example of something you would only ever find in runtime logs never in application logs?

#### **Himanshu:**

- A container failing to start due to a resource constraint before the application inside it ever ran at all
- The Docker daemon itself restarting which would affect every container on that host simultaneously
- A health check transitioning a container's status which is Docker's own runtime level assessment

#### **Interviewer:**

Why does this distinction matter when you are debugging a real incident?

#### **Himanshu:**

Because the actual root cause of a problem might live in either layer.

A container that never even started has no application logs to check at all since the application code never got a chance to run.

#### **Interviewer:**

Have you had an incident where checking only application logs delayed diagnosing the real root cause?

#### **Himanshu:**

Yes. A service appeared down and we spent real time searching through application logs for any errors but found nothing there.

Checking the Docker daemon's own runtime logs directly revealed the container had failed to start due to a resource constraint.

Our standard runbook now explicitly includes checking both layers right from the start of any investigation.
