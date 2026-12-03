# How would you write a script to check TLS certificate expiry across multiple domains

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-check-tls-certificate-expiry-across-multiple-domains

#### **Interviewer:**

How would you write a script to check TLS certificate expiry across multiple domains?

#### **Himanshu:**

Connecting to each domain fetching its actual presented certificate and reading the expiry date from it directly.

Comparing that expiry date against a defined warning threshold and flagging any domain approaching actual expiration.

#### **Interviewer:**

Why would you check the live presented certificate rather than relying on records from wherever the certificate was originally issued?

#### **Himanshu:**

- The live certificate reflects what is currently deployed and serving real traffic
- A issuance record could be stale if the certificate was already renewed or replaced
- Checking live confirms exactly what a real client would see when connecting

#### **Interviewer:**

Would you run these checks concurrently across many domains or sequentially one at a time?

#### **Himanshu:**

Concurrently makes sense for a large domain list since each check is mostly actual network waiting time.

That concurrency finishes the full check dramatically faster than waiting on each domain sequentially one after another.

#### **Interviewer:**

What would you do once the script identifies a domain approaching certificate expiry?

#### **Himanshu:**

Alerting the team responsible with enough lead time to renew the certificate before it truly expires.

That lead time matters since an expired certificate causes real immediate breakage for anyone connecting to that domain.

#### **Interviewer:**

Have you built and run this kind of certificate expiry check script and did it catch a real risk?

#### **Himanshu:**

Yes a scheduled script checked certificate expiry across dozens of domains weekly and alerted on anything approaching expiration.

It once caught a certificate that had been forgotten during a service migration and was about to expire.

That early catch let us renew it well before it would have caused a real outage for users connecting to that domain.
