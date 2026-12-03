# What does -P versus -p 8080:80 do differently

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-does-p-versus-p-8080-80-do-differently

#### **Interviewer:**

What is the actual difference between -P and something like -p 8080:80?

#### **Himanshu:**

-P automatically publishes every port declared with EXPOSE in the image but to a randomly assigned host port for each one.

-p 8080:80 explicitly publishes exactly one specific container port to exactly the host port you choose.

#### **Interviewer:**

Why would -P assign a random host port instead of just always using the same container port number on the host too?

#### **Himanshu:**

Because you can run multiple containers from the same image simultaneously.

Each one would otherwise try to claim the exact same host port which is simply not possible.

Random port assignment avoids that conflict automatically.

#### **Interviewer:**

How would you find out which random host port -P assigned after starting a container that way?

#### **Himanshu:**

Docker port followed by the container name shows the actual mapping that was assigned.

Docker ps also displays it directly in its own output alongside each running container.

#### **Interviewer:**

When would you prefer -p with an explicit specific mapping over -P's more automatic random approach?

#### **Himanshu:**

Whenever you need a predictable known port which in practice is the overwhelming majority of real typical use cases.

Production deployments and load balancer configuration need an explicit predictable mapping.

#### **Interviewer:**

Have you used -P deliberately for a real legitimate purpose?

#### **Himanshu:**

Yes. For local integration testing where we needed to spin up several instances of the same service simultaneously.

-P let each instance claim its own available host port automatically without any manual coordination needed.

For anything going to production though an explicit predictable -p mapping is what we always use.
