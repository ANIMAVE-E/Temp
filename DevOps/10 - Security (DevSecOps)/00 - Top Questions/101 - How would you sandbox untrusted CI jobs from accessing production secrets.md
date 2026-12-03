# How would you sandbox untrusted CI jobs from accessing production secrets

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-sandbox-untrusted-ci-jobs-from-accessing-production-secrets

#### **Interviewer:**

How would you sandbox untrusted CI jobs from accessing production secrets?

#### **Himanshu:**

Running untrusted jobs in an isolated environment with no network path to the secrets store at all.

Even if the job tried to request a secret there would be no route reaching the system holding real production values.

#### **Interviewer:**

Why does removing network access entirely work better than relying purely on permission checks alone?

#### **Himanshu:**

- A permission check depends on the requesting code behaving as expected and asking correctly
- Removing network access removes the path entirely regardless of what the code attempts to do
- That structural barrier is stronger than a policy that a clever attacker might find a way around

#### **Interviewer:**

What would a trusted job need that an untrusted sandboxed job would not have access to at all?

#### **Himanshu:**

A trusted job might need real deployment credentials while an untrusted one only needs whatever a test truly requires.

Scoping access precisely to that real need keeps the sandbox boundary meaningful rather than a loose approximation.

#### **Interviewer:**

Would you ever relax this sandboxing for a specific trusted internal job that truly needs broader access?

#### **Himanshu:**

Yes for jobs explicitly designated as trusted with a clear reviewed reason for that broader access requirement.

That exception should remain visible and documented rather than becoming a quiet routine bypass over time.

#### **Interviewer:**

Have you sandboxed CI jobs in a real pipeline and did it prevent a real secret exposure attempt?

#### **Himanshu:**

Yes an untrusted job attempted to reach an internal secrets endpoint and found no network path available to it.

That structural isolation meant the attempt simply failed rather than depending on a permission check catching it.

It reinforced why structural barriers tend to hold up better than purely policy based restrictions alone.
