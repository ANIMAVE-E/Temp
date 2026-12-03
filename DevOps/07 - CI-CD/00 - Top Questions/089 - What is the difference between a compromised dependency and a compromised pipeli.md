# What is the difference between a compromised dependency and a compromised pipeline script

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-compromised-dependency-and-a-compromised-pipeline-script

#### **Interviewer:**

What is the actual difference between a compromised dependency and a compromised pipeline script?

#### **Himanshu:**

A compromised dependency is a malicious or vulnerable third party package your application depends on.

A compromised pipeline script is malicious code within your own build or deployment automation itself. A different category of risk entirely.

#### **Interviewer:**

Why does distinguishing between these two categories matter for how you would defend against each one?

#### **Himanshu:**

- A compromised dependency is addressed through dependency scanning and pinning
- A compromised pipeline script is addressed through code review and access control on the pipeline itself
- Different mitigation strategies apply to each distinct category of risk

#### **Interviewer:**

Could a compromised dependency lead to a compromised pipeline indirectly?

#### **Himanshu:**

Yes possible. A malicious dependency executed during your build process could attempt to exfiltrate secrets the pipeline itself has legitimate access to.

This is exactly why dependency security and pipeline security are connected rather than being entirely separate isolated concerns.

#### **Interviewer:**

What would a comprehensive defense against both of these categories together look like?

#### **Himanshu:**

Dependency scanning and pinning to address the supply chain risk. Combined with code review and access control on your pipeline definitions themselves.

Neither defense alone covers the full real risk surface. Both are needed together for comprehensive protection.

#### **Interviewer:**

Have you experienced or investigated a real incident where a compromised dependency threatened your pipeline's own secrets?

#### **Himanshu:**

Yes a dependency scanning alert flagged a package with a known vulnerability that could have executed arbitrary code during our build process.

Investigating confirmed that vulnerability could theoretically have been used to access our pipeline's own environment variables including secrets. Even though no actual exploitation had happened in our specific case.

That investigation reinforced why we treated dependency scanning as part of our overall pipeline security posture. Not a separate unrelated concern from protecting the pipeline itself.
