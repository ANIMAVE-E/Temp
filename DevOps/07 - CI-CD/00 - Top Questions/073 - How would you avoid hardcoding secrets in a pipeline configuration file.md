# How would you avoid hardcoding secrets in a pipeline configuration file

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-avoid-hardcoding-secrets-in-a-pipeline-configuration-file

#### **Interviewer:**

How would you avoid hardcoding secrets directly in a pipeline configuration file?

#### **Himanshu:**

Storing secrets in your CI system's own dedicated secret storage or an external secrets manager. Referencing them by name in the pipeline rather than writing the actual value anywhere.

The pipeline file itself only ever contains a reference. Never the actual secret value.

#### **Interviewer:**

Why does that distinction between a reference and the actual value matter for security?

#### **Himanshu:**

- A reference committed to version control reveals nothing sensitive if the repository is ever exposed
- The actual secret value only exists at run time and is resolved from secure storage
- This keeps your repository's full history free of any sensitive values

#### **Interviewer:**

What would happen if someone accidentally committed a real secret value directly into a pipeline file despite this practice?

#### **Himanshu:**

That secret would exist in your repository's history forever. Even if later removed from the current file. Since git history retains every prior version.

Recovering from that mistake requires rotating the exposed credential immediately. Removing it from history alone is not sufficient protection on its own.

#### **Interviewer:**

Would you recommend a automated scan checking for accidentally committed secrets rather than relying purely on manual discipline?

#### **Himanshu:**

Yes valuable as an additional safety net. A pre commit or CI level secret scanning tool catches this mistake before it ever reaches a shared repository.

Relying purely on manual discipline without that automated backstop leaves real room for an honest accidental mistake to slip through.

#### **Interviewer:**

Have you caught a real accidental secret commit through this kind of automated scanning before it caused a problem?

#### **Himanshu:**

Yes an automated secret scanner flagged a real API key accidentally committed in a configuration file during a rushed change.

Catching it within minutes let us rotate that credential immediately before it had been exposed for any meaningful length of time.

That catch reinforced why automated scanning matters as a real safety net rather than relying purely on everyone remembering to be careful every single time.
