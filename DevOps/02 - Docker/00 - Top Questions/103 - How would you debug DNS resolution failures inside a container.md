# How would you debug DNS resolution failures inside a container

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-debug-dns-resolution-failures-inside-a-container

#### **Interviewer:**

How would you debug DNS resolution failures happening inside a container?

#### **Himanshu:**

Docker exec into the container and try resolving the specific hostname directly using nslookup or dig.

Confirming whether the failure is a DNS resolution problem versus some other connectivity problem is the essential first step.

#### **Interviewer:**

What would you check next once DNS resolution specifically has been confirmed as the actual real problem?

#### **Himanshu:**

- Check resolv.conf inside the container to confirm it has a sensible DNS server configured
- If on a Docker user defined network confirm the target hostname is a real valid container or service name
- If it is an external hostname confirm that the configured DNS server is reachable at all

#### **Interviewer:**

Can you give a specific example of a Docker networking misconfiguration that would cause exactly this kind of DNS failure?

#### **Himanshu:**

A container sitting on the original default bridge network rather than a proper user defined network.

That default network does not get Docker's embedded DNS service for container name resolution at all.

#### **Interviewer:**

What if the actual failure is specifically about resolving an external hostname not another container's name at all?

#### **Himanshu:**

Confirming the container can reach the configured DNS server at all is the natural next step.

If that server is unreachable the actual root cause is more likely a broader networking or firewall issue.

#### **Interviewer:**

Have you debugged a real DNS failure inside a container and what turned out to be the root cause?

#### **Himanshu:**

Yes. A container could not resolve any external hostnames and it eventually traced back to a custom DNS server address explicitly configured on that container.

Removing that specific custom override and letting it correctly fall back to Docker's own default DNS configuration fixed it immediately.
