# What is a VPC in GCP and how is it different from AWS VPC being region scoped

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-vpc-in-gcp-and-how-is-it-different-from-aws-vpc-being-region-scoped

#### **Interviewer:**

What is a VPC in GCP and how is it different from AWS VPC being region scoped?

#### **Himanshu:**

A GCP VPC is a global resource spanning every region without needing to create a separate VPC per region.

An AWS VPC by contrast is scoped to a single region requiring separate VPCs and explicit peering to span multiple regions.

#### **Interviewer:**

Why does this global versus regional distinction matter so much for how a multi region architecture gets designed on each platform?

#### **Himanshu:**

- A GCP VPC lets subnets in different regions share the same network without any cross region peering setup
- AWS requires explicit peering or a Transit Gateway to connect VPCs across separate regions
- That architectural difference significantly simplifies multi region network design on GCP compared to AWS

#### **Interviewer:**

What would an engineer experienced with AWS VPCs need to adjust when first designing a multi region network in GCP?

#### **Himanshu:**

Recognizing that regional connectivity is already built in rather than needing to design and manage cross region peering themselves.

That adjustment can feel like a meaningful simplification once the engineer internalizes how differently GCP's networking model works.

#### **Interviewer:**

Would you say GCP's global VPC model is strictly better than AWS's regional model or are there tradeoffs either way?

#### **Himanshu:**

Each reflects a different architectural philosophy with real tradeoffs rather than one being strictly better in every scenario.

GCP's simplicity for multi region networking comes with its own considerations around subnet planning across that shared global space.

#### **Interviewer:**

Have you designed a multi region network in GCP and found the global VPC model simplified the architecture compared to an equivalent AWS design?

#### **Himanshu:**

Yes a multi region application needed connectivity across three regions and GCP's global VPC removed the peering complexity an equivalent AWS design would have needed.

That simplification meant less network configuration to design test and maintain compared to the cross region peering AWS would have required.

It was a clear demonstration of how this architectural difference translates into real practical design simplicity.
