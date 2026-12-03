# What is a landing zone in the context of AWS multi account setups

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-landing-zone-in-the-context-of-aws-multi-account-setups

#### **Interviewer:**

What is a landing zone in the context of AWS multi account setups?

#### **Himanshu:**

A landing zone is a pre configured baseline environment defining account structure guardrails and governance for a multi account setup.

It gives new accounts a consistent secure starting point rather than each one being configured manually from scratch.

#### **Interviewer:**

Why does having a consistent baseline for every new account matter so much as an organization scales its AWS footprint?

#### **Himanshu:**

- Manual per account configuration inevitably drifts and produces inconsistent security postures over time
- A defined baseline ensures every new account starts with the same guardrails and logging already in place
- That consistency significantly reduces the operational and security risk of onboarding new accounts quickly

#### **Interviewer:**

What would a typical landing zone baseline include for a new account joining the Organization?

#### **Himanshu:**

Centralized logging security guardrails through SCPs and standardized networking configuration applied consistently by default.

That baseline means a new account is immediately compliant with organizational standards rather than needing manual setup.

#### **Interviewer:**

Would you build a landing zone manually or use a service like AWS Control Tower to automate it?

#### **Himanshu:**

Control Tower automates much of this setup and is generally preferable to building and maintaining a fully custom solution.

A custom approach still makes sense for organizations with very specific needs Control Tower cannot accommodate directly.

#### **Interviewer:**

Have you built or adopted a landing zone that meaningfully improved consistency across a growing multi account environment?

#### **Himanshu:**

Yes an organization onboarding new accounts manually had accumulated significant inconsistency in security configuration over time.

Adopting a landing zone through Control Tower brought every new account to a consistent baseline automatically going forward.

That change eliminated a recurring source of security gaps that manual per account setup had been quietly introducing.
