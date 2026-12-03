# What is a provider version constraint and why does it matter

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-provider-version-constraint-and-why-does-it-matter

#### **Interviewer:**

What is a provider version constraint and why does it matter?

#### **Himanshu:**

A declaration in your configuration specifying which versions of a provider are acceptable to use.

It matters because providers update independently of Terraform itself and an unconstrained provider could silently pull in a breaking change.

#### **Interviewer:**

What would happen if you left a provider completely unconstrained with no version specified at all?

#### **Himanshu:**

- Terraform would default to the latest available version at the time of init
- That version could differ between team members who ran init on different days
- It could also silently introduce a breaking change the next time someone reinitializes

#### **Interviewer:**

Why does that inconsistency between team members matter in practice?

#### **Himanshu:**

Because two engineers with different provider versions could see different plan output for the exact same configuration and state.

That kind of inconsistency makes debugging harder since you cannot assume everyone is running against the same underlying provider behavior.

#### **Interviewer:**

Does a version constraint guarantee everyone gets the exact same provider version or just a compatible range?

#### **Himanshu:**

A constraint alone only narrows the acceptable range. The lock file is what pins the exact specific version everyone should be using.

Version constraint and lock file work together. The constraint defines what is acceptable and the lock file records exactly which version within that range was selected.

#### **Interviewer:**

Have you been affected by inconsistent provider versions across your team before adding proper constraints?

#### **Himanshu:**

Yes two engineers saw different plan output for the identical configuration and it took a while to realize they were simply running different provider versions locally.

Adding explicit version constraints along with committing the lock file to git ensured everyone ran the exact same provider version going forward.

That single change eliminated an entire category of confusing plan inconsistencies that had nothing to do with our actual configuration itself.
