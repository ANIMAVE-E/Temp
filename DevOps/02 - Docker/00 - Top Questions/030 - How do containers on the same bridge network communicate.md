# How do containers on the same bridge network communicate

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-containers-on-the-same-bridge-network-communicate

#### **Interviewer:**

How do containers on the same bridge network communicate with each other?

#### **Himanshu:**

Docker creates a virtual bridge interface on the host and each container gets a virtual ethernet pair connecting it to that bridge.

Traffic between two containers on the same bridge network flows through that shared virtual bridge.

Similar conceptually to how devices on the same physical switch communicate.

#### **Interviewer:**

On a user defined bridge network specifically how do containers address each other by IP or by name?

#### **Himanshu:**

By name which is one of the main reasons to use a user defined network instead of the original default bridge.

Docker runs an embedded DNS server for user defined networks.

It automatically resolves a container's name or its Compose service name to its current internal IP address.

#### **Interviewer:**

Why does resolving by name matter more than just using IP addresses directly?

#### **Himanshu:**

Because a container's internal IP address is not stable.

It can change if the container is recreated and definitely changes if it moves to a different host entirely.

Hardcoding an IP address into application configuration would break the moment that container restarted with a new IP.

Referring to it by name instead keeps working automatically since Docker's DNS resolves the current name to whatever the current IP is.

#### **Interviewer:**

Does this same name based communication work automatically with Docker Compose as well?

#### **Himanshu:**

Yes. Compose automatically creates a user defined network for the whole project by default.

Every service defined in the compose file can reach every other service simply by using that service's name as the hostname.

- A web service can connect to a database service just by using the database service's name as the host
- No explicit IP configuration or manual network setup is needed
- This is exactly why Compose files can be portable across different environments without hardcoding IP addresses

#### **Interviewer:**

Have you run into a case where this name based communication did not work as expected and what caused it?

#### **Himanshu:**

Yes. Two containers could not reach each other by name.

It turned out they had been started on two separate custom networks rather than the same one.

An easy mistake when networks are created in different compose files or by different commands without realizing it.

Docker's name resolution only works between containers on the same network. Containers on different networks are completely isolated by default.
