# How would you prevent a malicious package from being pulled into a build

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-prevent-a-malicious-package-from-being-pulled-into-a-build

#### **Interviewer:**

How would you prevent a malicious package from being pulled into a build?

#### **Himanshu:**

Pinning dependency versions using a lock file and requiring review before bumping any version.

Running composition analysis on every build to catch a known malicious or vulnerable package before it ships.

#### **Interviewer:**

Why does a lock file matter here beyond just keeping builds reproducible?

#### **Himanshu:**

- Without a lock file a build could silently pull whatever the latest version happens to be at that moment
- A malicious update published between builds could slip in completely unnoticed
- The lock file forces every version change to be an explicit deliberate decision

#### **Interviewer:**

Would you allow automatic dependency updates given this risk or require manual review for every bump?

#### **Himanshu:**

Automated update tools are fine as long as each proposed update still goes through review before merging.

The goal is not blocking updates entirely but making sure a human looks before any change merges in.

#### **Interviewer:**

What would you do if composition analysis flagged a dependency as newly malicious after it was already in use?

#### **Himanshu:**

Removing or downgrading it immediately and treating any system that used it as potentially compromised.

That immediate response matters more than waiting to fully understand the malicious package's exact behavior first.

#### **Interviewer:**

Have you caught a real malicious or compromised package before it reached production?

#### **Himanshu:**

Yes composition analysis flagged a package that had been reported as compromised shortly after we had pulled it in.

We removed it immediately and audited every system that had built against that specific version.

Fortunately the audit found no real compromise but the response process itself proved valuable to have ready.
