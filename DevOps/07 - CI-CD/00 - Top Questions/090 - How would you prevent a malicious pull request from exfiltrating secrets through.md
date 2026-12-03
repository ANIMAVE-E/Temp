# How would you prevent a malicious pull request from exfiltrating secrets through CI

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-prevent-a-malicious-pull-request-from-exfiltrating-secrets-through-ci

#### **Interviewer:**

How would you prevent a malicious pull request from exfiltrating secrets through CI?

#### **Himanshu:**

Restricting what secrets are available to pipeline runs triggered by pull requests. Especially from external untrusted contributors.

Many CI systems support explicitly withholding secrets from pull request triggered workflows unless a maintainer explicitly approves that specific run.

#### **Interviewer:**

What would a malicious pull request try to do if it had unrestricted access to your pipeline's secrets?

#### **Himanshu:**

- Add a script step that sends secret values to an external attacker controlled location
- Modify a build step to embed a secret into an artifact where it should never appear
- Exploit legitimate pipeline behavior to leak secrets through seemingly normal output

#### **Interviewer:**

Why would requiring maintainer approval before running CI on an external pull request help prevent this?

#### **Himanshu:**

Because a maintainer reviewing the pull request's actual changes first could catch a suspicious pipeline modification before it ever runs with real access to secrets.

That human review checkpoint adds a layer of defense beyond automated restrictions alone.

#### **Interviewer:**

Does this kind of restriction add meaningful friction for legitimate external contributors?

#### **Himanshu:**

Yes some friction since their pipeline run might not have full access until a maintainer explicitly approves it.

That friction is a real deliberate tradeoff. Worth accepting given the real security risk unrestricted secret access to untrusted pull requests would otherwise create.

#### **Interviewer:**

Have you configured this kind of restriction for a real open source or externally contributed project?

#### **Himanshu:**

Yes our project required explicit maintainer approval before any pull request from a first time or external contributor could run with access to our real secrets.

That restriction meant a malicious pull request attempting to exfiltrate secrets would first need to pass human review. Something that would likely catch the attempt before it could succeed.

It was a important safeguard for a project accepting external contributions given how attractive CI secret access can be as a real target for a motivated attacker.
