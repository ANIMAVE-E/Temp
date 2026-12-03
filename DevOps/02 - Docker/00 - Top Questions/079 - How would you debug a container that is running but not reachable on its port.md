# How would you debug a container that is running but not reachable on its port

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-debug-a-container-that-is-running-but-not-reachable-on-its-port

#### **Interviewer:**

A container is running but you cannot reach it on its expected port. How would you debug that?

#### **Himanshu:**

Docker ps first to confirm the port mapping is set up the way you expect.

A missing or incorrect -p flag is a surprisingly common cause of exactly this symptom.

#### **Interviewer:**

How would you check whether the application is listening on the right port from inside the container?

#### **Himanshu:**

Docker exec into the container and run something like netstat or ss checking what is listening and on which address.

A very common mistake here is an application binding specifically to localhost instead of 0.0.0.0.

#### **Interviewer:**

Why does binding to 0.0.0.0 specifically matter here? What is different about it?

#### **Himanshu:**

Binding to 0.0.0.0 means listening on every network interface inside the container.

Including the specific virtual interface Docker's own port mapping routes external traffic through.

Binding only to 127.0.0.1 restricts the application to accepting connections solely from within the container's own loopback interface.

#### **Interviewer:**

If the application is confirmed to be correctly listening on 0.0.0.0 what would you check next?

#### **Himanshu:**

- Firewall rules on the host itself which could be blocking the mapped port from outside traffic
- Whether you are testing from the correct location like a remote client
- Docker port against the container name to confirm exactly what Docker believes the port mapping to be

#### **Interviewer:**

Have you hit the localhost versus 0.0.0.0 binding issue in a real debugging session?

#### **Himanshu:**

Yes. A Node application defaulted to binding on 127.0.0.1 unless an explicit host was specified.

The Dockerfile's CMD never passed that explicit host flag so it silently bound to localhost only.

Adding an explicit --host 0.0.0.0 flag to the startup command fixed it immediately.
