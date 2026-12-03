# What is a health check in Docker and how do you define one

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-health-check-in-docker-and-how-do-you-define-one

#### **Interviewer:**

What is a health check in Docker and how do you define one?

#### **Himanshu:**

A HEALTHCHECK instruction in a Dockerfile tells Docker how to verify a container is working correctly.

Not just that its process is still running.

It runs a specified command on an interval and marks the container healthy unhealthy or still starting based on that exit code.

#### **Interviewer:**

Can you walk through a basic HEALTHCHECK example and what its options control?

#### **Himanshu:**

HEALTHCHECK with an interval a timeout and a retry count followed by a CMD checking the app's health endpoint is a common pattern.

- Interval controls how often the check runs
- Timeout controls how long a single check attempt is allowed to take before it counts as failed
- Retries controls how many consecutive failures are needed before the container is marked unhealthy
- The CMD itself is whatever command verifies health

#### **Interviewer:**

Why does a container being marked unhealthy matter? What changes as a result?

#### **Himanshu:**

On its own plain Docker does not automatically restart or replace an unhealthy container.

Docker ps just shows its status as unhealthy which is useful information but not automatically actionable.

The real value shows up when an orchestrator is involved.

Kubernetes or Swarm can use that health status to automatically stop routing traffic to an unhealthy container or replace it entirely.

#### **Interviewer:**

What makes a good health check command as opposed to a poor one?

#### **Himanshu:**

A good health check exercises something meaningful. Checking that the application can reach its database for example.

A poor health check that just checks whether the process exists tells you almost nothing useful.

A hung or deadlocked process looks exactly the same as a healthy one from that shallow a check.

#### **Interviewer:**

Have you had to fix a health check that was giving misleading results?

#### **Himanshu:**

Yes. A service's health check was just verifying the HTTP server itself responded.

Not whether it could reach the database it depended on.

During a database outage every container kept reporting healthy the entire time even though every single real request was failing.

Updating the health check to verify the database connection meant containers correctly reported unhealthy during that kind of outage going forward.
