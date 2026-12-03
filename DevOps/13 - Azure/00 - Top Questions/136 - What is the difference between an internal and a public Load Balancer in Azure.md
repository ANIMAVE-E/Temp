# What is the difference between an internal and a public Load Balancer in Azure

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-an-internal-and-a-public-load-balancer-in-azure

#### **Interviewer:**

What is the difference between an internal and a public Load Balancer in Azure?

#### **Himanshu:**

A public Load Balancer has a public IP distributing internet facing traffic to backend resources.

An internal Load Balancer has only a private IP distributing traffic purely within a virtual network without any internet exposure.

#### **Interviewer:**

Why would a workload use an internal Load Balancer rather than simply exposing everything through a public one?

#### **Himanshu:**

- Internal services that should never be directly reachable from the internet benefit from that private only exposure
- An internal Load Balancer still provides load distribution and health probing without any public attack surface
- That combination matters for internal tier services within a multi tier application architecture

#### **Interviewer:**

Could you give an example of a multi tier application architecture using both types of Load Balancer together?

#### **Himanshu:**

A public Load Balancer exposes the web tier while an internal Load Balancer distributes traffic to a purely internal backend API tier.

That combination keeps the internal tier completely inaccessible from the internet while still benefiting from proper load distribution.

#### **Interviewer:**

Would you ever expose a database tier through a public Load Balancer rather than keeping it purely internal?

#### **Himanshu:**

Almost never a database tier should stay behind an internal Load Balancer or no load balancer at all given its sensitivity.

Exposing a database tier publicly would create unnecessary attack surface for a component that never needs direct internet reachability.

#### **Interviewer:**

Have you designed a multi tier architecture correctly separating public and internal Load Balancer usage across different tiers?

#### **Himanshu:**

Yes an application had its web tier behind a public Load Balancer while its backend API tier used a purely internal one for internal traffic.

That separation kept the sensitive backend tier completely inaccessible from the internet while still properly load balancing traffic within the network.

It was a clean example of matching each Load Balancer type to the specific exposure level each application tier truly needed.
