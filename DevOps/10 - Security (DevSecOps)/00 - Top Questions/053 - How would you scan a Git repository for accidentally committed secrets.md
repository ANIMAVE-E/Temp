# How would you scan a Git repository for accidentally committed secrets

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-scan-a-git-repository-for-accidentally-committed-secrets

#### **Interviewer:**

How would you scan a Git repository for accidentally committed secrets?

#### **Himanshu:**

Running a dedicated secret scanning tool against both the current branch and the full commit history.

Matching known credential patterns like API key formats and high entropy strings that look like real secrets.

#### **Interviewer:**

Why does scanning the full commit history matter as much as scanning the current state of the code?

#### **Himanshu:**

- A secret removed from the latest commit still exists in every prior commit
- Anyone with repository access can browse that history and find it there
- Scanning only the current state would completely miss that lingering exposure

#### **Interviewer:**

What would you do once a scan flags a real secret sitting in repository history?

#### **Himanshu:**

Rotating that secret immediately since it must be treated as compromised the moment it was committed.

Rewriting history to remove it is a secondary cleanup step that never replaces the actual rotation.

#### **Interviewer:**

Would you run this scan once as a cleanup or make it a continuous ongoing check?

#### **Himanshu:**

Continuous. Running it on every new commit through CI catches a fresh leak before it ever spreads further.

A one time historical scan handles legacy exposure but does nothing to prevent a new one tomorrow.

#### **Interviewer:**

Have you run a real secret scan against an existing repository and what did it turn up?

#### **Himanshu:**

Yes a full history scan on an older repository surfaced several credentials nobody remembered were ever committed.

Every one of them got rotated immediately even though most were likely already stale and unused.

That scan became the baseline before we enabled continuous scanning on every future commit going forward.
