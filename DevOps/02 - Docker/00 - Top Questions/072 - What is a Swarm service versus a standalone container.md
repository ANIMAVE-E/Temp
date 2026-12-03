# What is a Swarm service versus a standalone container

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-swarm-service-versus-a-standalone-container

#### **Interviewer:**

What is the difference between a Swarm service and a standalone container?

#### **Himanshu:**

A standalone container is one specific running instance created directly with docker run.

A Swarm service is a declarative description of desired state. How many replicas should be running. Which image. Which resources.

Swarm's own manager nodes continuously work to keep the actual cluster state matching that desired description.

#### **Interviewer:**

Can you say more about what that continuous reconciliation looks like in practice?

#### **Himanshu:**

If a service is declared with five replicas and one of the underlying containers crashes.

Swarm automatically schedules a replacement container on another available node in the cluster.

A standalone container has none of that behavior built in.

#### **Interviewer:**

How would you create and scale a Swarm service compared to running standalone containers?

#### **Himanshu:**

- Docker service create with a specified number of replicas deploys a service across the cluster
- Docker service scale adjusts the replica count up or down
- Docker service update lets you roll out a new image version across the service's replicas

None of that has a direct standalone equivalent.

#### **Interviewer:**

Does a Swarm service also handle load balancing across its replicas automatically?

#### **Himanshu:**

Yes. Swarm provides built in load balancing across a service's replicas through its routing mesh.

Requests to the service's published port get distributed across whichever nodes have a running replica.

#### **Interviewer:**

Have you experienced the practical difference between these two? A standalone container crashing versus a Swarm service losing a replica?

#### **Himanshu:**

Yes. Before we adopted Swarm a standalone container crashing meant someone had to notice it was down and manually restart it.

After moving that same service to a Swarm service definition a crashed replica gets automatically replaced within seconds.

That difference from manual recovery to automatic near instant recovery was probably the single most immediately visible benefit.
