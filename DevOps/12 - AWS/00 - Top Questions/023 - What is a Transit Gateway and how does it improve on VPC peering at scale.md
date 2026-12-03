# What is a Transit Gateway and how does it improve on VPC peering at scale

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-transit-gateway-and-how-does-it-improve-on-vpc-peering-at-scale

#### **Interviewer:**

What is a Transit Gateway and how does it improve on VPC peering at scale?

#### **Himanshu:**

A Transit Gateway acts as a central hub connecting many VPCs and on premises networks through one managed routing point.

It improves on peering by supporting transitive routing so every connected network can reach every other one without a mesh of individual connections.

#### **Interviewer:**

Why does centralizing routing through one hub scale so much better than the growing mesh VPC peering requires?

#### **Himanshu:**

- Adding a new VPC only requires one connection to the hub rather than a separate connection to every existing VPC
- Centralized routing tables make the overall network far easier to reason about and audit
- That linear growth pattern replaces what would otherwise be exponential connection growth under peering

#### **Interviewer:**

What tradeoffs come with adopting a Transit Gateway compared to the simplicity of direct VPC peering?

#### **Himanshu:**

Additional cost and a central point that needs careful route table management as the network grows more complex.

That complexity is a reasonable tradeoff once the scale of interconnected networks justifies the centralized approach.

#### **Interviewer:**

Would you recommend starting with a Transit Gateway from day one or migrating to it once peering becomes unwieldy?

#### **Himanshu:**

For an organization expecting meaningful growth starting with a Transit Gateway avoids a painful later migration.

A smaller organization with only a couple of VPCs can reasonably start simpler and adopt it once the need becomes clear.

#### **Interviewer:**

Have you designed a network around a Transit Gateway from the start and seen it handle growth smoothly?

#### **Himanshu:**

Yes an organization anticipating rapid VPC growth adopted a Transit Gateway early rather than starting with simple peering.

As new VPCs were added over the following year each one connected cleanly to the hub without any architectural rework needed.

That early investment avoided the painful mesh to hub migration other teams in the same organization eventually had to perform.
