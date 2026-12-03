# What is the difference between an ingress and an egress firewall rule

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-an-ingress-and-an-egress-firewall-rule

#### **Interviewer:**

What is the difference between an ingress and an egress firewall rule?

#### **Himanshu:**

An ingress rule controls inbound traffic arriving at a resource while an egress rule controls outbound traffic leaving that resource.

Both direction types need separate consideration since allowing traffic in does not automatically permit traffic going back out.

#### **Interviewer:**

Why does GCP require separately configuring both directions rather than assuming allowed inbound traffic implies allowed outbound response?

#### **Himanshu:**

- Explicit control over both directions gives finer grained security posture than an implicit assumption would provide
- Some scenarios need inbound access without allowing that same resource to freely initiate outbound connections
- That explicit separation avoids accidentally permitting traffic a team never intended to allow

#### **Interviewer:**

What would a typical restrictive egress rule look like for a resource that should never initiate unexpected outbound connections?

#### **Himanshu:**

A default deny egress rule with specific narrow exceptions for only the exact destinations that resource legitimately needs to reach.

That restrictive default limits what a compromised resource could reach out to even if an attacker gained control of it.

#### **Interviewer:**

Would you say egress rules deserve as much attention as ingress rules or are ingress rules generally the more important concern?

#### **Himanshu:**

Egress deserves real attention too since restricting outbound traffic limits what a compromised resource could exfiltrate data to.

Focusing purely on ingress while ignoring egress leaves a real security gap many teams overlook by default.

#### **Interviewer:**

Have you configured a restrictive egress rule that limited what a resource could reach and closed a real security gap?

#### **Himanshu:**

Yes a resource had unrestricted egress despite only ever needing to reach a small handful of specific external services.

Restricting egress to just those specific destinations closed a significant unnecessary exposure without affecting the resource's actual function.

That change reflected the same least privilege discipline that matters for outbound traffic just as much as inbound.
