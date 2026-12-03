# What is a Docker network's DNS resolution mechanism for service names

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-docker-networks-dns-resolution-mechanism-for-service-names

#### **Interviewer:**

How does DNS resolution for service names work on a Docker network?

#### **Himanshu:**

On a user defined network Docker runs an embedded DNS server at a fixed internal address.

Every container on that network is automatically configured to use it for name resolution.

When a container looks up another container's name that DNS server resolves it to the correct current internal IP address.

#### **Interviewer:**

How does that embedded DNS server stay accurate as containers get created restarted or removed over time?

#### **Himanshu:**

Docker updates its internal DNS records automatically as container state changes.

This is exactly why referencing a container by name is more reliable than referencing it by IP.

The name based DNS lookup always reflects whatever the current correct IP is.

#### **Interviewer:**

Does every alias a container might have work equally well for this DNS resolution?

#### **Himanshu:**

- The container's own name resolves by default
- Any explicit network alias configured for that container also resolves
- In Compose the service name defined in the file is what other services use to reach it

#### **Interviewer:**

What happens if two different containers on the same network end up with the same name or alias?

#### **Himanshu:**

Docker generally will not let you create a second container with a name that conflicts with an existing one on the same network.

It fails outright at creation time with a clear naming conflict error.

Aliases have a bit more flexibility since multiple containers can sometimes share the same alias.

#### **Interviewer:**

Have you relied on this DNS mechanism to solve a real service discovery need without reaching for something more heavyweight?

#### **Himanshu:**

Yes. For a fairly small set of services running together via Compose Docker's built in DNS resolution was enough for reliable service discovery.

As that same system grew and moved toward Kubernetes for actual production deployment we adopted Kubernetes's own equivalent DNS based service discovery.
