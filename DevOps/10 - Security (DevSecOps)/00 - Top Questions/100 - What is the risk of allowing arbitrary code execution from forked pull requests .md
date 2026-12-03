# What is the risk of allowing arbitrary code execution from forked pull requests in CI

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-risk-of-allowing-arbitrary-code-execution-from-forked-pull-requests-in-ci

#### **Interviewer:**

What is the risk of allowing arbitrary code execution from forked pull requests in CI?

#### **Himanshu:**

A forked pull request could run code with access to secrets meant only for trusted internal contributors.

That access could let an attacker exfiltrate credentials or otherwise abuse the pipeline's real permissions.

#### **Interviewer:**

Why do forked pull requests specifically pose more risk than pull requests from within the same repository?

#### **Himanshu:**

- A fork can come from anyone with no established trust relationship with the project
- The code in that fork has not been reviewed before the pipeline potentially runs it
- Combining unreviewed code with real secret access is exactly the dangerous combination worth avoiding

#### **Interviewer:**

How would many CI systems handle this risk for forked pull requests specifically by default?

#### **Himanshu:**

Restricting secret access for fork triggered runs unless a maintainer explicitly approves the workflow to run.

That default restriction closes the gap without requiring every project to configure the protection manually themselves.

#### **Interviewer:**

Would you ever grant a forked pull request full secret access despite this known risk?

#### **Himanshu:**

Only after a maintainer has properly reviewed the code and confirmed it does not attempt anything malicious.

Skipping that review before granting access defeats the entire purpose of restricting fork triggered runs in the first place.

#### **Interviewer:**

Have you seen a real attempt to exploit this fork based CI risk before proper restrictions were in place?

#### **Himanshu:**

Yes an early open source project we maintained had this exact gap before we tightened the workflow permissions.

A submitted pull request attempted to print environment variables which would have exposed real secrets under the old configuration.

Catching that during review before merging confirmed the restriction we later added was truly necessary.
