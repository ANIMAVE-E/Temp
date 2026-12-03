# What is the difference between pinning an exact version and using a version range

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-pinning-an-exact-version-and-using-a-version-range

#### **Interviewer:**

What is the actual difference between pinning an exact provider version and using a version range?

#### **Himanshu:**

Pinning an exact version locks to precisely one specific release with no flexibility at all.

A version range allows any version within defined bounds. Giving Terraform room to pick up minor updates automatically.

#### **Interviewer:**

What are the actual tradeoffs between these two approaches?

#### **Himanshu:**

- Exact pinning gives maximum predictability but requires manual updates to get any improvements
- A version range allows automatic minor updates but introduces some risk of unexpected behavior change
- Most teams land somewhere in between using a range that allows patch updates but blocks major version jumps

#### **Interviewer:**

Why would allowing patch updates but blocking major version jumps be a reasonable middle ground?

#### **Himanshu:**

Because patch releases are generally meant to be safe bug fixes without intentional breaking changes.

Major version releases are where providers are explicitly allowed to introduce breaking changes according to standard semantic versioning conventions. Blocking those specifically avoids the riskiest category of unexpected change.

#### **Interviewer:**

Does the lock file matter differently depending on which of these two approaches you choose?

#### **Himanshu:**

The lock file still matters either way since it is what pins the exact version being used regardless of how wide your constraint range is.

The constraint just defines the boundaries. The lock file is what makes the actual selected version reproducible across every machine and every run.

#### **Interviewer:**

Have you settled on a specific version constraint strategy for your team and what led you there?

#### **Himanshu:**

Yes we settled on allowing patch level updates within a major version while requiring an explicit deliberate bump for any major version change.

That struck a good balance between not needing to manually approve every tiny bug fix release while still requiring a real conscious decision before adopting a version that might introduce breaking changes.

Combined with committing the lock file it gave us both flexibility for safe updates and full reproducibility for anything already pinned.
