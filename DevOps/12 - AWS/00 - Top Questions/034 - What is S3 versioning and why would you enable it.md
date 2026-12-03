# What is S3 versioning and why would you enable it

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-s3-versioning-and-why-would-you-enable-it

#### **Interviewer:**

What is S3 versioning and why would you enable it?

#### **Himanshu:**

S3 versioning keeps every version of an object rather than overwriting it whenever a new version is uploaded.

You would enable it to protect against accidental overwrites or deletions by preserving the ability to recover a prior version.

#### **Interviewer:**

Why does this protection against accidental overwrites matter so much for critical data stored in S3?

#### **Himanshu:**

- A single mistaken upload or deletion can otherwise permanently destroy important data
- Versioning turns that potentially catastrophic mistake into a simple recoverable rollback
- The protection costs relatively little compared to the risk it eliminates for critical buckets

#### **Interviewer:**

What is the cost tradeoff of enabling versioning that a team should be aware of before turning it on?

#### **Himanshu:**

Every version of every object counts toward storage cost so versioning can meaningfully increase spend without a cleanup policy.

Pairing versioning with a lifecycle policy to expire old versions keeps that cost from growing unbounded over time.

#### **Interviewer:**

Would you enable versioning on every bucket in an account or reserve it for specific critical ones?

#### **Himanshu:**

Reserve it for buckets holding data where accidental loss would be truly costly rather than enabling it universally.

Applying it everywhere without consideration just adds unnecessary storage cost for buckets holding disposable data.

#### **Interviewer:**

Have you used S3 versioning to recover from a real accidental deletion or overwrite?

#### **Himanshu:**

Yes a script accidentally overwrote a critical configuration file with an outdated version during a bad deployment.

Versioning let us restore the correct prior version within minutes instead of trying to reconstruct it from scratch.

That single recovery justified having versioning enabled on that bucket many times over.
