# What does docker inspect return that docker ps does not

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-does-docker-inspect-return-that-docker-ps-does-not

#### **Interviewer:**

What does docker inspect return that docker ps does not show at all?

#### **Himanshu:**

Docker ps is a summary view meant for scanning across potentially many containers quickly at a glance.

Docker inspect returns essentially the full configuration and state of one specific container.

#### **Interviewer:**

Can you give some specific concrete examples of information you can only get from inspect?

#### **Himanshu:**

- Full list of environment variables set on the container
- Exact resource limits configured for it
- Complete mount details including the exact source path on the host for bind mounts
- The container's exit code and OOMKilled status if it has already stopped
- Its full network configuration including its internal IP on each network it is attached to

#### **Interviewer:**

Why would Docker deliberately design it this way with two separate commands?

#### **Himanshu:**

Because most of the time you just want a fast overview of what is currently running.

The full detail inspect provides would be overwhelming as a default view across many containers at once.

#### **Interviewer:**

Is there a typical workflow that combines both commands together?

#### **Himanshu:**

Yes. Docker ps first to get a quick overview and identify which specific container you care about.

Then docker inspect against that specific container once you have identified it.

#### **Interviewer:**

Have you built any tooling or scripts around this two step ps then inspect pattern?

#### **Himanshu:**

Yes. A small debugging script first runs docker ps -q to grab every running container's ID.

Then loops through docker inspect on each one checking memory usage relative to each container's configured limit.

It flags any container running above a certain percentage of its own configured limit giving us early warning before an OOM kill.
