# What is DAST and how is it different from SAST

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-dast-and-how-is-it-different-from-sast

#### **Interviewer:**

What is DAST and how is it different from SAST?

#### **Himanshu:**

Dynamic application security testing tests a running application from the outside sending real requests.

SAST examines source code directly while DAST interacts with the live application without seeing its internal code.

#### **Interviewer:**

Why does testing from the outside like a real attacker give DAST an advantage SAST does not have?

#### **Himanshu:**

- DAST sees exactly what an external attacker would be able to reach
- It catches issues from misconfiguration and runtime behavior SAST cannot see from source code alone
- That external perspective validates the application's actual exposed attack surface

#### **Interviewer:**

What would DAST typically miss that SAST would catch instead?

#### **Himanshu:**

A vulnerability in a code path that never gets triggered by any request DAST happens to send during testing.

DAST can only find what it exercises directly while SAST examines every line of code regardless of coverage.

#### **Interviewer:**

Would you run DAST against every environment or only specific ones?

#### **Himanshu:**

Typically against a staging environment closely mirroring production rather than testing directly against real production.

Running DAST against production risks disrupting real users given its active probing nature.

#### **Interviewer:**

Have you used DAST to find a real issue that SAST alone had not caught?

#### **Himanshu:**

Yes a DAST scan against staging found a misconfigured endpoint exposing more data than intended.

That misconfiguration existed purely at the deployment level so SAST scanning the source code alone would never have caught it.

It reinforced why both testing approaches matter together rather than relying on just one.
