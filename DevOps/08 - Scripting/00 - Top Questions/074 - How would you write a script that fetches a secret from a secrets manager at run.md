# How would you write a script that fetches a secret from a secrets manager at runtime

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-fetches-a-secret-from-a-secrets-manager-at-runtime

#### **Interviewer:**

How would you write a script that fetches a secret from a secrets manager at runtime?

#### **Himanshu:**

Calling the secrets manager's API using the script's own IAM role or identity rather than a separately embedded credential.

Retrieving the secret value into memory only for as long as it is needed during that script's execution.

#### **Interviewer:**

Why would you want the secret to only exist in memory briefly rather than writing it to disk during the script's run?

#### **Himanshu:**

- A value written to disk could persist and be read later by something unrelated
- Keeping it only in memory limits its actual exposure window significantly
- That minimal footprint reduces the real risk if the machine were ever compromised

#### **Interviewer:**

What would you do if fetching the secret failed during the script's execution?

#### **Himanshu:**

Failing the script clearly rather than falling back to some default or continuing without the actual secret.

A missing secret usually means something is misconfigured and continuing without it risks a much more confusing later failure.

#### **Interviewer:**

Would you cache the fetched secret for reuse across multiple runs or fetch it fresh every single time?

#### **Himanshu:**

Fetching it fresh each run is simpler and safer unless performance requires caching for a very frequent script.

If caching becomes necessary I would still respect the secret's actual expiration rather than caching it indefinitely.

#### **Interviewer:**

Have you built a real script fetching secrets at runtime this way and did it work reliably?

#### **Himanshu:**

Yes a deployment script fetched a database credential from our secrets manager at runtime using its attached IAM role.

That approach meant no credential ever lived in the script's code or configuration files at all.

It worked reliably and became the standard pattern for every script needing a sensitive credential afterward.
