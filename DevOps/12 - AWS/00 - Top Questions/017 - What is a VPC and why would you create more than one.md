# What is a VPC and why would you create more than one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-vpc-and-why-would-you-create-more-than-one

#### **Interviewer:**

What is a VPC and why would you create more than one?

#### **Himanshu:**

A VPC is an isolated virtual network within AWS where you control IP ranges subnets and routing entirely yourself.

Creating more than one is common for separating environments like production and staging or isolating different business units.

#### **Interviewer:**

Why does separating environments into distinct VPCs matter rather than using one VPC with logical separation inside it?

#### **Himanshu:**

- Separate VPCs provide a hard network boundary that a single VPC with shared subnets cannot fully guarantee
- A misconfiguration in one VPC cannot accidentally expose resources in a completely separate VPC
- Clear boundaries also simplify auditing and cost tracking per environment or team

#### **Interviewer:**

How would you connect multiple VPCs together when resources in each one need to communicate?

#### **Himanshu:**

VPC peering or a Transit Gateway depending on how many VPCs need to interconnect and how complex the routing needs to be.

A Transit Gateway scales far better once the number of interconnected VPCs grows beyond a handful.

#### **Interviewer:**

Would you ever consolidate multiple VPCs back into fewer once an organization matures its network design?

#### **Himanshu:**

Sometimes if the original separation no longer serves a clear purpose and is adding unnecessary operational complexity.

That consolidation decision should weigh the isolation benefits against the real cost of managing many separate networks.

#### **Interviewer:**

Have you designed a multi VPC architecture and seen the isolation prevent a real problem from spreading?

#### **Himanshu:**

Yes a misconfigured security rule in a staging VPC had zero impact on production since they lived in completely separate networks.

Without that isolation the same mistake could have exposed production resources during what was meant to be a safe staging test.

That incident reinforced why the extra setup complexity of multiple VPCs pays for itself the first time something goes wrong.
