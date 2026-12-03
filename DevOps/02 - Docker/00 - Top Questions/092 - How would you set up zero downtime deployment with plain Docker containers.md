# How would you set up zero downtime deployment with plain Docker containers

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-set-up-zero-downtime-deployment-with-plain-docker-containers

#### **Interviewer:**

How would you set up zero downtime deployment using plain Docker containers without a full orchestrator involved?

#### **Himanshu:**

The core idea is starting the new container and confirming it is healthy before stopping the old one.

A reverse proxy in front of both handles the traffic cutover between the old and new container.

#### **Interviewer:**

Can you walk through the actual sequence of steps in a deployment like this?

#### **Himanshu:**

- Start the new container on a different port than the currently running old one
- Wait for the new container's health check to report healthy not just for the process to have started
- Update the reverse proxy's configuration to route new traffic to the new container
- Reload the proxy configuration without dropping any currently in flight connections
- Only once traffic is confirmed flowing correctly stop and remove the old one

#### **Interviewer:**

What is the actual trickiest part of getting this reliably right with plain Docker containers?

#### **Himanshu:**

Reloading the reverse proxy configuration without dropping any existing connections is the trickiest part.

Nginx supports a graceful reload specifically for this finishing existing connections on the old configuration.

#### **Interviewer:**

Why would someone choose to build this manually rather than simply using an orchestrator that already handles this natively?

#### **Himanshu:**

For a small scale deployment the operational overhead of adopting a full orchestrator can legitimately outweigh its real benefit.

Building this manually gives you full understanding and control over exactly what is happening at every step.

#### **Interviewer:**

Have you built and operated a zero downtime deployment setup like this manually with plain containers?

#### **Himanshu:**

Yes. For a small service before we had adopted any real orchestrator we built exactly this pattern.

It worked reliably for quite a while but maintaining that same custom logic separately for each service became real overhead.

That was ultimately part of what motivated our later move to Kubernetes where this behavior comes built in.
