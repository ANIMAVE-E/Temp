# What is the default Docker network driver

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-default-docker-network-driver

#### **Interviewer:**

What is the default Docker network driver?

#### **Himanshu:**

Bridge on a single Docker host is the default network type a container gets if you do not specify one explicitly.

It creates an isolated internal network on the host. Containers on it get their own internal IP addresses and can communicate with each other.

#### **Interviewer:**

How does the default bridge network behave in terms of how containers reach each other and the outside world?

#### **Himanshu:**

Containers on the same default bridge network can reach each other by IP address but not reliably by container name.

Unless they are on a user defined bridge network instead.

Outbound traffic to the internet works through NAT set up automatically by Docker.

Inbound traffic from outside the host needs an explicit port publish using -p to reach the container.

#### **Interviewer:**

You mentioned name resolution does not work reliably on the default bridge but does on a user defined one. Why is that?

#### **Himanshu:**

Docker's built in DNS resolution for container names is only enabled on user defined networks not on the original default bridge network.

That network predates that feature and was never updated to support it for backward compatibility reasons.

This is one of the most common reasons people are told to always create a custom network rather than relying on the default bridge.

#### **Interviewer:**

What other network driver options exist besides bridge?

#### **Himanshu:**

- Host which removes network isolation entirely and shares the host's network namespace directly
- None which gives the container no networking at all
- Overlay used for multi host networking primarily in Swarm or similar clustered setups
- Macvlan which assigns a container its own MAC address making it appear as a physical device on the network

Bridge covers the vast majority of single host use cases. The others are for more specific needs.

#### **Interviewer:**

Have you had to move away from the default bridge network to fix a real problem?

#### **Himanshu:**

Yes. A set of containers were trying to reach each other by service name and kept failing.

They were all sitting on the default bridge network which does not support that DNS based name resolution.

Creating a user defined bridge network and attaching all those containers to it fixed the name resolution immediately.

Containers could reach each other by name without any extra configuration.

Since then creating an explicit user defined network has just become the default habit for any multi container setup.
