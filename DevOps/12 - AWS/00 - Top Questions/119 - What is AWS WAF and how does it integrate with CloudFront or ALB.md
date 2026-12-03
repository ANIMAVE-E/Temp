# What is AWS WAF and how does it integrate with CloudFront or ALB

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-aws-waf-and-how-does-it-integrate-with-cloudfront-or-alb

#### **Interviewer:**

What is AWS WAF and how does it integrate with CloudFront or ALB?

#### **Himanshu:**

AWS WAF is a web application firewall inspecting HTTP requests for common attack patterns before they reach your application.

It attaches directly to CloudFront or an ALB filtering malicious traffic at the edge or load balancer layer before it hits your backend.

#### **Interviewer:**

Why does filtering malicious traffic at this layer matter compared to relying purely on application level defenses?

#### **Himanshu:**

- Blocking attacks before they reach application code reduces load on the backend from malicious requests
- Common attack patterns like SQL injection can be caught centrally without every application implementing its own defense
- That centralized filtering provides a consistent baseline of protection across every application behind it

#### **Interviewer:**

What kind of attack pattern would AWS WAF's managed rule sets typically catch automatically without custom configuration?

#### **Himanshu:**

Common patterns like SQL injection cross site scripting and known bad bot signatures are covered by AWS managed rule groups.

Using those managed rules gives baseline protection without needing to research and write custom detection rules from scratch.

#### **Interviewer:**

Would you rely solely on WAF for application security or combine it with other defensive layers?

#### **Himanshu:**

Combine it since WAF is one layer of defense and application level input validation and secure coding practices still matter.

Defense in depth means no single layer alone should be trusted as complete protection against every possible attack.

#### **Interviewer:**

Have you deployed AWS WAF in front of an application and seen it block a real attack attempt?

#### **Himanshu:**

Yes WAF logs showed repeated SQL injection attempts being blocked automatically before they ever reached the application layer.

Without WAF those requests would have hit the application directly and relied entirely on its own input validation to catch them.

It was a clear demonstration of the value that layer adds even alongside solid application level security practices.
