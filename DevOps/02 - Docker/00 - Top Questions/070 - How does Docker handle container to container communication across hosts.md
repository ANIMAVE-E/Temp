# How does Docker handle container to container communication across hosts

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-docker-handle-container-to-container-communication-across-hosts

#### **Interviewer:**

How does Docker handle communication between containers running on different hosts?

#### **Himanshu:**

Plain single host Docker networking does not natively span multiple hosts at all.

For cross host container communication you need an overlay network which Docker Swarm provides.

Or an orchestrator like Kubernetes with its own cluster networking model.

#### **Interviewer:**

Can you explain how an overlay network solves the cross host problem?

#### **Himanshu:**

It creates a virtual network that spans multiple hosts encapsulating container traffic inside packets.

Those packets can traverse the underlying physical or cloud network between those hosts.

From a container's own point of view it looks like a single flat network.

#### **Interviewer:**

What is happening at the packet level to make that transparent extension across hosts work?

#### **Himanshu:**

VXLAN encapsulation is the typical underlying mechanism.

- The container sends a packet as if the destination were on the same local network
- The overlay network encapsulates that packet adding the necessary routing information to reach the correct host
- The receiving host decapsulates it and delivers the original packet to the correct destination container

#### **Interviewer:**

Does this overlay approach add any meaningful performance overhead compared to same host container communication?

#### **Himanshu:**

Yes. Some overhead is unavoidable from the encapsulation work and the actual network hop between physically separate hosts.

For most typical application workloads that overhead is small and not particularly noticeable in practice.

#### **Interviewer:**

Have you operated a multi host container setup and did cross host networking overhead ever matter?

#### **Himanshu:**

Yes. Running a Swarm cluster across several hosts and for the vast majority of our services the overlay network overhead was negligible.

One particularly latency sensitive service did benefit from being deliberately co located with a service it communicated with extremely frequently on the same host.

That was a deliberate measured exception not our general default approach.
