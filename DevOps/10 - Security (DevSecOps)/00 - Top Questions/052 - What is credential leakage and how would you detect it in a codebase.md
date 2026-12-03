# What is credential leakage and how would you detect it in a codebase

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-credential-leakage-and-how-would-you-detect-it-in-a-codebase

#### **Interviewer:**

What is credential leakage and how would you detect it in a codebase?

#### **Himanshu:**

Credential leakage happens when a real secret ends up committed into source code or configuration by mistake.

Detecting it means scanning every commit for patterns matching known credential formats before that commit ever merges.

#### **Interviewer:**

Why would automated scanning catch this more reliably than relying on developers noticing it themselves?

#### **Himanshu:**

- A developer under time pressure can easily overlook a hardcoded value they meant to remove
- Automated scanning checks every single commit consistently without ever getting tired or distracted
- That consistency catches a mistake regardless of who made it or how busy they were

#### **Interviewer:**

What would you do if scanning flagged something that turned out to be a false positive rather than a real secret?

#### **Himanshu:**

Marking it explicitly as reviewed and safe rather than just ignoring the alert without any documented reasoning.

That documented decision prevents the same false positive from repeatedly triggering confusing alerts later.

#### **Interviewer:**

Would you scan only new commits going forward or also the full historical commit log?

#### **Himanshu:**

Both matter. New commits need continuous scanning while a one time historical scan catches anything leaked long ago.

A credential leaked years ago in history is just as real a risk as one committed yesterday.

#### **Interviewer:**

Have you caught a real credential leak through automated scanning before it caused actual harm?

#### **Himanshu:**

Yes a scan flagged an API key accidentally committed in a configuration file during a routine change.

Rotating that key immediately and removing it from the commit prevented what could have become a real exposure.

It reinforced why automated scanning on every commit matters far more than trusting manual review alone.
