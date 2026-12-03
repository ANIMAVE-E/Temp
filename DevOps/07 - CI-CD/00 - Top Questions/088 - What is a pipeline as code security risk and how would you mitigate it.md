# What is a pipeline as code security risk and how would you mitigate it

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-pipeline-as-code-security-risk-and-how-would-you-mitigate-it

#### **Interviewer:**

What is a pipeline as code security risk and how would you mitigate it?

#### **Himanshu:**

Since a pipeline definition is just code someone with the ability to modify it could inject malicious logic. Like exfiltrating secrets or modifying a build in a harmful way.

Mitigating it means treating pipeline code with the same review rigor as application code. Requiring review before any change takes effect.

#### **Interviewer:**

What are the actual concrete ways a malicious pipeline change could cause real harm?

#### **Himanshu:**

- Exfiltrating secrets the pipeline has legitimate access to
- Injecting malicious code into a build artifact that later gets deployed
- Weakening security checks so a vulnerable release passes through undetected

#### **Interviewer:**

Why would this matter more for a pull request pipeline specifically than other parts of your CI CD system?

#### **Himanshu:**

Because a pull request pipeline often runs against external or less trusted contributions. Making it a attractive target for exactly this kind of malicious pipeline manipulation.

This is exactly why running pull request pipelines with restricted permissions and never exposing sensitive secrets to them matters as a real deliberate precaution.

#### **Interviewer:**

What would a well designed permission model for pull request pipelines look like to guard against this risk?

#### **Himanshu:**

Restricting what secrets and permissions are available to a pull request triggered pipeline run. Especially for pull requests from external untrusted contributors.

Many CI systems support this distinction directly. Treating pull request pipeline runs with meaningfully reduced trust compared to runs triggered by your own trusted branch.

#### **Interviewer:**

Have you had to tighten your own pipeline security specifically to guard against this kind of risk?

#### **Himanshu:**

Yes we discovered our pull request pipelines had access to the exact same broad secrets as our main branch pipelines. A real unnecessary exposure given how pull requests can come from external contributors.

Restricting pull request pipeline runs to a minimal set of secrets closed that real gap without affecting our normal trusted branch pipelines at all.

It was a important reminder to think through pipeline security with the same rigor as application security. Not treating it as somehow exempt from that same scrutiny.
