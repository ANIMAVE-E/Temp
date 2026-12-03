# What is a NAT gateway and why does a private subnet need one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-nat-gateway-and-why-does-a-private-subnet-need-one

#### **Interviewer:**

What is a NAT gateway and why does a private subnet need one?

#### **Himanshu:**

A NAT gateway lets resources in a private subnet initiate outbound internet connections without being directly reachable from outside.

A private subnet needs one whenever its resources need to reach external services like package repositories or third party APIs.

#### **Interviewer:**

Why can a private subnet's resources not simply use the internet gateway directly for this outbound need?

#### **Himanshu:**

- Private subnet instances lack a public IP so the internet gateway has no way to route return traffic to them
- The NAT gateway sits in a public subnet and translates outbound traffic on behalf of private resources
- This design lets private resources reach out without ever becoming directly reachable from the internet

#### **Interviewer:**

Would you place one NAT gateway per private subnet or share one across multiple private subnets?

#### **Himanshu:**

Sharing across multiple private subnets in the same availability zone is common though production often uses one per zone.

That per zone pattern avoids a single NAT gateway becoming a cross zone dependency and single point of failure.

#### **Interviewer:**

What would happen to outbound connectivity for private subnet resources if their NAT gateway became unavailable?

#### **Himanshu:**

Outbound internet access would fail entirely for resources in that subnet until the NAT gateway is restored or replaced.

That risk is exactly why a per zone NAT gateway pattern matters for resilience rather than a single shared instance.

#### **Interviewer:**

Have you designed NAT gateway placement to avoid a single point of failure for outbound connectivity?

#### **Himanshu:**

Yes an early design used one NAT gateway for the whole VPC which became a clear single point of failure risk.

Redesigning it with one NAT gateway per availability zone removed that cross zone dependency entirely.

That change meant losing one zone's NAT gateway no longer affected outbound connectivity in the other zones.
