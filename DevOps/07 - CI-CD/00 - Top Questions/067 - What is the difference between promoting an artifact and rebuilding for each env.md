# What is the difference between promoting an artifact and rebuilding for each environment

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-promoting-an-artifact-and-rebuilding-for-each-environment

#### **Interviewer:**

What is the actual difference between promoting an artifact and rebuilding for each environment?

#### **Himanshu:**

Promotion moves one already built artifact through each environment unchanged.

Rebuilding produces a separate new artifact for each environment. Even though it comes from the exact same source code.

#### **Interviewer:**

Why does that difference matter for what you can trust about consistency between environments?

#### **Himanshu:**

- A promoted artifact is guaranteed identical across every environment it passes through
- A rebuilt artifact could differ subtly even from the exact same source
- That subtle difference risk is exactly what promotion is specifically designed to eliminate

#### **Interviewer:**

What kinds of subtle differences could creep in between two separate builds from the exact same source code?

#### **Himanshu:**

A dependency resolving to a slightly different version if not strictly pinned. Or a build tool behaving differently due to an environment difference on the build machine itself.

These are rare but real possibilities. Promotion avoids needing to worry about them at all since the build only happens once.

#### **Interviewer:**

Would rebuilding for each environment ever be a reasonable choice despite these risks?

#### **Himanshu:**

Only in narrow cases where each environment truly needs different compiled code. Not just different configuration. Which is uncommon for most typical applications.

For the vast majority of real projects promotion is the safer and more reliable default choice.

#### **Interviewer:**

Have you caught a real subtle difference caused by rebuilding separately for different environments before switching to promotion?

#### **Himanshu:**

Yes two separate builds of what we assumed was the exact same code resolved a dependency to slightly different patch versions due to a version range that was not strictly pinned.

That subtle difference caused a confusing bug that only appeared in one specific environment and took real time to trace back to its actual root cause.

Switching to artifact promotion eliminated that entire class of risk since the build only happened once and then moved unchanged through every subsequent environment.
