# What is AWS Shield and how does it differ from WAF

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-aws-shield-and-how-does-it-differ-from-waf

#### **Interviewer:**

What is AWS Shield and how does it differ from WAF?

#### **Himanshu:**

Shield protects against distributed denial of service attacks operating at the network and transport layer.

WAF protects against application layer attacks by inspecting HTTP request content rather than filtering raw traffic volume.

#### **Interviewer:**

Why does a service need both of these protections rather than one being sufficient on its own?

#### **Himanshu:**

- A denial of service attack overwhelms infrastructure with volume regardless of request content
- An application layer attack targets a specific vulnerability rather than relying on raw traffic volume
- Those are fundamentally different threat categories that need fundamentally different defenses

#### **Interviewer:**

What would happen to an application protected only by WAF during a large scale volumetric denial of service attack?

#### **Himanshu:**

WAF inspecting each request would still get overwhelmed by sheer traffic volume without Shield's dedicated DDoS mitigation.

That gap is exactly why relying on WAF alone leaves a real exposure against volumetric attacks specifically.

#### **Interviewer:**

Would every AWS account automatically have some baseline level of Shield protection?

#### **Himanshu:**

Yes Shield Standard applies automatically to every AWS account at no additional cost for baseline protection.

More advanced protection requires opting into Shield Advanced for additional coverage and dedicated support.

#### **Interviewer:**

Have you seen the combination of Shield and WAF protect an application from two distinctly different kinds of attack?

#### **Himanshu:**

Yes an application faced both a volumetric traffic spike and a targeted SQL injection attempt within the same week.

Shield absorbed the volumetric spike while WAF blocked the injection attempts neither one alone would have fully addressed.

That combined incident made the case for layered protection far more convincing than any theoretical explanation could have.
