# How would you write a script to enforce that all S3 buckets have encryption enabled

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-enforce-that-all-s3-buckets-have-encryption-enabled

#### **Interviewer:**

How would you write a script to enforce that all S3 buckets have encryption enabled?

#### **Himanshu:**

Listing every bucket in the account and checking each one's current encryption configuration against the API.

Any bucket found without encryption enabled gets flagged and optionally automatically remediated by the script.

#### **Interviewer:**

Would you have the script automatically enable encryption or just flag noncompliant buckets for manual review?

#### **Himanshu:**

- Automatic remediation closes the security gap immediately without waiting on a human
- Manual review gives someone a chance to understand why a bucket was noncompliant first
- A hybrid approach alerts immediately while still remediating automatically for lower risk cases

#### **Interviewer:**

Why would you want to understand why a bucket was noncompliant before automatically remediating it?

#### **Himanshu:**

A bucket missing encryption might reflect an intentional legacy configuration some other system still depends on.

Automatically changing that without understanding the context risks breaking something relying on the current configuration.

#### **Interviewer:**

Would you run this check continuously or as a one time audit?

#### **Himanshu:**

Running it continuously on a schedule catches new noncompliant buckets as they get created over time.

A one time audit only catches the current state and would miss anything created noncompliant after that single check.

#### **Interviewer:**

Have you built and run this kind of compliance script for a real account and did it catch a gap?

#### **Himanshu:**

Yes a scheduled script checked encryption status across every bucket and alerted on any found without it enabled.

It once caught a bucket created without encryption due to someone skipping the standard provisioning process.

That catch let us fix the gap quickly rather than leaving sensitive data exposed without encryption for an extended period.
