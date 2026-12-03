# What is the difference between MFA and single sign on

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-mfa-and-single-sign-on

#### **Interviewer:**

What is the difference between MFA and single sign on?

#### **Himanshu:**

MFA strengthens a single authentication event by requiring multiple proofs of identity.

Single sign on lets one authentication event grant access across multiple separate systems without logging in again.

#### **Interviewer:**

Why do these two mechanisms complement each other rather than compete for the same purpose?

#### **Himanshu:**

- MFA makes the single authentication event itself stronger and harder to compromise
- Single sign on reduces how many times a user authenticates without weakening that authentication
- Combining both gives strong security without forcing repeated logins across every system

#### **Interviewer:**

Would single sign on without MFA be riskier than requiring separate logins for each system instead?

#### **Himanshu:**

In some ways yes since a single compromised credential could grant access to every connected system at once.

That amplified risk is exactly why pairing single sign on with strong MFA matters rather than treating either alone as sufficient.

#### **Interviewer:**

What would you check to confirm single sign on is properly paired with MFA across every connected system?

#### **Himanshu:**

Verifying the MFA requirement is enforced at the identity provider level rather than optionally per connected application.

A gap at even one connected system could undermine the security benefit the combined setup was meant to provide.

#### **Interviewer:**

Have you deployed single sign on paired with MFA for a real organization and did it improve security meaningfully?

#### **Himanshu:**

Yes consolidating access through single sign on with enforced MFA closed several gaps from inconsistent per system authentication.

Some systems previously had weak or no MFA requirement at all which the consolidated setup finally addressed consistently.

That consistency improved our overall security posture far more than any single system's individual authentication ever could.
