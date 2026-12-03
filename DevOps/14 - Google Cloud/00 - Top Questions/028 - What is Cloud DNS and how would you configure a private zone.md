# What is Cloud DNS and how would you configure a private zone

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-dns-and-how-would-you-configure-a-private-zone

#### **Interviewer:**

What is Cloud DNS and how would you configure a private zone?

#### **Himanshu:**

Cloud DNS is GCP's managed DNS service providing resolution for both public and private zones with high availability.

You would configure a private zone by creating it and explicitly binding it to the specific VPC networks that should be able to resolve those names.

#### **Interviewer:**

Why does keeping DNS resolution private matter compared to using a public zone for internal resource names?

#### **Himanshu:**

- Public DNS would expose internal naming conventions and infrastructure details to anyone querying it
- Private zones keep that resolution entirely within the trusted network boundary
- That containment matters significantly for reducing unnecessary information exposure about internal infrastructure

#### **Interviewer:**

What would happen to name resolution for resources in a VPC not bound to any private zone?

#### **Himanshu:**

Those resources would need to rely on public DNS or default internal hostname resolution rather than custom private names.

That gap is exactly why binding a private zone matters for any environment needing consistent custom internal naming.

#### **Interviewer:**

Would you bind the same private zone across multiple VPCs or use separate zones per VPC?

#### **Himanshu:**

Binding one shared zone across multiple related VPCs is common when those networks need consistent shared naming conventions.

Separate zones per VPC make sense when each network truly needs its own independent and isolated naming scheme instead.

#### **Interviewer:**

Have you configured Cloud DNS private zones to solve a real internal naming need across a multi VPC environment?

#### **Himanshu:**

Yes an environment with several peered VPCs needed consistent internal naming for services shared across all of them.

Binding one private zone across those VPCs gave every network the same consistent internal resolution without any public exposure.

That setup meaningfully simplified how services across the environment referenced each other by name rather than by raw IP address.
