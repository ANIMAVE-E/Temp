# What is a supply chain attack in the context of CI CD

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-supply-chain-attack-in-the-context-of-ci-cd

#### **Interviewer:**

What is a supply chain attack in the actual context of CI CD?

#### **Himanshu:**

An attack targeting something your pipeline depends on rather than your own application code directly. A compromised dependency a compromised build tool or a compromised CI plugin.

It is dangerous specifically because it exploits trust in something you did not write yourself but still rely on completely.

#### **Interviewer:**

What are the actual different points within a typical pipeline where a supply chain attack could occur?

#### **Himanshu:**

- A compromised third party dependency your application code pulls in
- A compromised CI plugin or action your pipeline uses
- A compromised base container image your build starts from

#### **Interviewer:**

Why does this category of attack feel harder to defend against than a direct attack on your own code?

#### **Himanshu:**

Because you cannot review every single line of every dependency plugin and base image the same way you would review your own actual code.

That trust boundary is exactly what makes supply chain attacks a real distinct category deserving specific dedicated defenses rather than relying purely on your normal code review process alone.

#### **Interviewer:**

What are the actual concrete defenses specifically targeted at this category of risk?

#### **Himanshu:**

Pinning dependency versions and their checksums. Using trusted verified base images. And scanning for known vulnerabilities in everything your pipeline depends on.

Each defense addresses a different point along that supply chain where a compromise could occur.

#### **Interviewer:**

Have you experienced or investigated a real supply chain related security concern for your own pipeline?

#### **Himanshu:**

Yes a dependency scanning alert once flagged a popular package that had a known compromised version published briefly before being caught and removed by its maintainers.

Our dependency pinning meant we were unaffected since we had never updated to that specific compromised version in the first place.

That near miss reinforced why treating supply chain security as a real distinct concern rather than an abstract theoretical risk matters in practice.
