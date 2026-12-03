# What is Blob versioning and why would you enable it

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-blob-versioning-and-why-would-you-enable-it

#### **Interviewer:**

What is Blob versioning and why would you enable it?

#### **Himanshu:**

Blob versioning keeps every version of a blob rather than overwriting it whenever a new version is uploaded.

You would enable it to protect against accidental overwrites or deletions by preserving the ability to recover a prior version.

#### **Interviewer:**

Why does this protection against accidental overwrites matter so much for critical data stored in Blob Storage?

#### **Himanshu:**

- A single mistaken upload or deletion can otherwise permanently destroy important data
- Versioning turns that potentially catastrophic mistake into a simple recoverable rollback
- The protection costs relatively little compared to the risk it eliminates for critical containers

#### **Interviewer:**

What is the cost tradeoff of enabling versioning that a team should be aware of before turning it on?

#### **Himanshu:**

Every version of every blob counts toward storage cost so versioning can meaningfully increase spend without a cleanup policy.

Pairing versioning with a lifecycle policy to expire old versions keeps that cost from growing unbounded over time.

#### **Interviewer:**

Would you enable versioning on every storage container or reserve it for specific critical ones?

#### **Himanshu:**

Reserve it for containers holding data where accidental loss would be truly costly rather than enabling it universally.

Applying it everywhere without consideration just adds unnecessary storage cost for containers holding disposable data.

#### **Interviewer:**

Have you used Blob versioning to recover from a real accidental deletion or overwrite?

#### **Himanshu:**

Yes a script accidentally overwrote a critical configuration blob with an outdated version during a bad deployment.

Versioning let us restore the correct prior version within minutes instead of trying to reconstruct it from scratch.

That single recovery justified having versioning enabled on that container many times over.
