# How would you inspect the low level configuration of a running container

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-inspect-the-low-level-configuration-of-a-running-container

#### **Interviewer:**

How would you inspect the low level configuration of a running container?

#### **Himanshu:**

Docker inspect followed by the container name or ID returns a full JSON document with essentially everything Docker knows about that container.

It covers network settings mounted volumes environment variables resource limits and much more.

#### **Interviewer:**

Given how much data docker inspect returns how would you extract just the specific field you care about?

#### **Himanshu:**

The --format flag accepts a Go template letting you pull out exactly the specific field you need directly.

- Docker inspect with a format string for State.Status prints just the current status
- Docker inspect with a format string for NetworkSettings.IPAddress prints just the container's internal IP
- Docker inspect with a JSON format for Mounts prints just the mount configuration

#### **Interviewer:**

What kind of information would you specifically look at in docker inspect that you cannot get from docker ps at all?

#### **Himanshu:**

Full environment variables. The exact resource limits configured. Complete volume mount details.

The container's actual exit code and any specific OOMKilled state if it has already stopped.

#### **Interviewer:**

Have you used docker inspect to track down a real non obvious configuration issue?

#### **Himanshu:**

Yes. A container was behaving unexpectedly and docker inspect revealed it had a completely different memory limit than what our deployment configuration specified.

A stale older deployment had never been properly replaced.

Docker inspect has become a standard first step whenever a running container's actual behavior does not match what we expect.
