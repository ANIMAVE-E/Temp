# What is an overlay network in Docker Swarm

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-an-overlay-network-in-docker-swarm

#### **Interviewer:**

What is an overlay network in Docker Swarm?

#### **Himanshu:**

A virtual network spanning every node in a Swarm cluster letting containers on different hosts communicate as if on the same local network.

It is created with docker network create using the overlay driver.

#### **Interviewer:**

How does an overlay network differ from the default single host bridge network?

#### **Himanshu:**

A bridge network is fundamentally local to one single host with no built in way to span multiple machines.

An overlay network is specifically designed to span multiple hosts using VXLAN encapsulation under the hood.

#### **Interviewer:**

What is required at the infrastructure level for an overlay network to work correctly across nodes?

#### **Himanshu:**

- Specific ports need to be open between Swarm nodes for both overlay traffic and cluster management communication
- All participating nodes need to be part of the same Swarm cluster
- Underlying network connectivity between the nodes themselves needs to already exist

#### **Interviewer:**

Does service discovery still work the same way across an overlay network as it does on a single host?

#### **Himanshu:**

Yes and that consistency is one of the real strengths of the design.

From an application's own point of view name based service discovery works essentially the same way whether the target is on the same node or a different one.

#### **Interviewer:**

Have you had to troubleshoot an overlay network connectivity issue between nodes in a real Swarm cluster?

#### **Himanshu:**

Yes. Two services on different nodes could not reach each other.

It eventually traced back to a firewall rule blocking the specific UDP port overlay networking depends on for its VXLAN traffic.

Opening that specific port between all the Swarm nodes resolved it immediately.
