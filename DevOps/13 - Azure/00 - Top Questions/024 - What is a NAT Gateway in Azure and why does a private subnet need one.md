# What is a NAT Gateway in Azure and why does a private subnet need one

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-nat-gateway-in-azure-and-why-does-a-private-subnet-need-one

#### **Interviewer:**

What is a NAT Gateway in Azure and why does a private subnet need one?

#### **Himanshu:**

A NAT Gateway lets resources in a subnet initiate outbound internet connections without being directly reachable from the internet.

A private subnet needs one whenever its resources need to reach external services like package repositories or third party APIs.

#### **Interviewer:**

Why can resources without public IPs not simply route outbound traffic directly without a NAT Gateway involved?

#### **Himanshu:**

- Resources without a public IP have no way to receive return traffic directly from the internet
- The NAT Gateway translates outbound traffic on their behalf allowing return traffic to route back correctly
- This design lets private resources reach out without ever becoming directly reachable from outside

#### **Interviewer:**

What would happen to outbound connectivity for resources in a subnet if their NAT Gateway became unavailable?

#### **Himanshu:**

Outbound internet access would fail entirely for resources in that subnet until the NAT Gateway is restored or replaced.

That single point of failure risk is worth considering carefully when designing NAT Gateway placement for critical workloads.

#### **Interviewer:**

Would you use a single NAT Gateway shared across an entire virtual network or one per subnet needing outbound access?

#### **Himanshu:**

A shared NAT Gateway across multiple subnets is common though the right granularity depends on the network's specific scale and needs.

A single shared gateway simplifies management but concentrates risk into one point that needs to be sized appropriately for total demand.

#### **Interviewer:**

Have you configured a NAT Gateway to solve real outbound connectivity needs for private resources in Azure?

#### **Himanshu:**

Yes a set of private VMs needed to reach an external package repository during deployment without any inbound exposure at all.

Configuring a NAT Gateway for that subnet gave them reliable outbound connectivity while keeping the VMs fully private from any inbound access.

It was a straightforward solution to a common need for outbound only connectivity from otherwise fully private resources.
