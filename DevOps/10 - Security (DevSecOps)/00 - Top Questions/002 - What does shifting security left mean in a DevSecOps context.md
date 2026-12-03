# What does shifting security left mean in a DevSecOps context

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-does-shifting-security-left-mean-in-a-devsecops-context

#### **Interviewer:**

What does shifting security left mean in a DevSecOps context?

#### **Himanshu:**

It means moving security checks earlier in the development timeline rather than leaving them until right before release.

The name comes from a left to right pipeline diagram where earlier stages sit further left.

#### **Interviewer:**

Why does catching a problem earlier in that timeline matter well beyond just convenience?

#### **Himanshu:**

- A vulnerability found while writing code is a quick local fix
- The same vulnerability found in production could mean an active incident
- The cost and blast radius of a problem grow the further right it travels before being caught

#### **Interviewer:**

What are some concrete practices that shift a specific security check to the left?

#### **Himanshu:**

Running a linter or static analysis tool directly in a developer's editor rather than only in CI.

Scanning dependencies at commit time rather than waiting for a separate periodic audit.

#### **Interviewer:**

Is there a limit to how far left you can reasonably shift a given security check?

#### **Himanshu:**

Yes some checks truly need runtime context and cannot meaningfully run before code executes.

Shifting everything possible left still leaves a smaller set of checks that belong later by necessity.

#### **Interviewer:**

Have you shifted a specific security check left on a real project and did it change developer behavior?

#### **Himanshu:**

Yes moving a dependency vulnerability scan from a weekly audit into every pull request changed things quickly.

Developers started fixing flagged dependencies immediately rather than letting them pile up for a periodic review.

That immediate feedback loop caught problems while the relevant code change was still fresh in the developer's mind.
