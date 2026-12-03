# How would you secure a CI CD pipeline against a malicious pull request

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-secure-a-ci-cd-pipeline-against-a-malicious-pull-request

#### **Interviewer:**

How would you secure a CI CD pipeline against a malicious pull request?

#### **Himanshu:**

Running untrusted pull request code in a sandboxed environment with no access to real secrets or production systems.

Requiring manual approval before a pipeline runs any code from an external or unfamiliar contributor.

#### **Interviewer:**

Why does sandboxing untrusted code specifically matter here rather than just trusting the normal pipeline environment?

#### **Himanshu:**

- A malicious pull request could contain code specifically designed to exfiltrate pipeline secrets
- The normal pipeline environment often has broad access that a sandbox deliberately restricts
- That restriction limits what a malicious contribution can reach even if it manages to execute

#### **Interviewer:**

Would you require the same manual approval for every pull request regardless of who submitted it?

#### **Himanshu:**

Trusted internal contributors can reasonably skip that gate while external or first time contributors should not.

That distinction balances real security risk against unnecessary friction for contributors already known and trusted.

#### **Interviewer:**

What would you do if a pull request needed to run tests requiring real credentials to function properly?

#### **Himanshu:**

Using scoped temporary credentials with minimal permissions rather than exposing real production secrets to untrusted code.

That scoping limits the damage even if the untrusted code did attempt something malicious during the test run.

#### **Interviewer:**

Have you secured a real CI CD pipeline against a malicious pull request risk and did it ever get tested?

#### **Himanshu:**

Yes we sandboxed pull request runs and required approval for external contributors after learning about this exact risk category.

A later external contribution did attempt to access secrets it should not have had any path to reach.

The sandboxing held and that attempt found nothing accessible confirming our safeguards worked as intended.
