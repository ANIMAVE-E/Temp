# What is SAST and what does it analyze

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-sast-and-what-does-it-analyze

#### **Interviewer:**

What is SAST and what does it analyze?

#### **Himanshu:**

Static application security testing analyzes source code directly without ever running the application.

It looks for patterns like unsafe input handling hardcoded secrets and known insecure coding constructs.

#### **Interviewer:**

Why would analyzing code without running it be valuable compared to testing the running application?

#### **Himanshu:**

- It can run extremely early even before a build ever completes
- It finds a whole class of coding mistakes regardless of whether a specific test happens to exercise them
- That early broad coverage catches issues dynamic testing would only find if the exact vulnerable path got triggered

#### **Interviewer:**

What kind of issue would SAST typically miss that a running application test would catch?

#### **Himanshu:**

Anything depending on runtime configuration or the interaction between multiple deployed components.

SAST reasons about code in isolation so it cannot see a vulnerability only present when pieces run together.

#### **Interviewer:**

Would you rely on SAST alone as your only line of security testing?

#### **Himanshu:**

No SAST covers one important layer but misses runtime and configuration issues entirely on its own.

A complete security testing strategy pairs it with dynamic testing and other complementary approaches.

#### **Interviewer:**

Have you used SAST to catch a real coding mistake before it reached a running environment?

#### **Himanshu:**

Yes a SAST scan flagged an unsafe pattern building a database query directly from unsanitized input.

Catching that in code review before it was ever deployed avoided a real injection vulnerability reaching production.

It reinforced why SAST running on every pull request matters rather than treating it as an occasional check.
