# What is exponential backoff and why is it used for retries

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-exponential-backoff-and-why-is-it-used-for-retries

#### **Interviewer:**

What is exponential backoff and why is it used for retries?

#### **Himanshu:**

Exponential backoff doubles the wait time between each retry attempt instead of retrying at a fixed constant interval.

It is used because a struggling service needs increasing recovery time rather than being hit at the same steady rate.

#### **Interviewer:**

Why would a fixed constant retry interval fail to give a struggling service the recovery time it needs?

#### **Himanshu:**

- A fixed interval keeps applying the same pressure regardless of how badly the service is struggling
- It gives no extra breathing room as the outage stretches on longer than expected
- Growing wait times better match a service that needs progressively more time to recover

#### **Interviewer:**

Would you cap the maximum wait time in an exponential backoff or let it grow forever?

#### **Himanshu:**

Always cap it since an uncapped exponential delay eventually becomes impractically long for any real application.

A reasonable maximum combined with a retry limit keeps the behavior predictable and bounded.

#### **Interviewer:**

How does exponential backoff interact with jitter when both are used together in a retry strategy?

#### **Himanshu:**

Jitter adds randomness on top of the growing base delay so retries from many clients do not still align into waves.

Combining both gives increasing patience toward the struggling service while also spreading retries out naturally.

#### **Interviewer:**

Have you tuned exponential backoff settings for a real client that was retrying too aggressively?

#### **Himanshu:**

Yes a client library retried with a short fixed interval and was contributing to load during every downstream outage.

Switching it to exponential backoff with jitter noticeably reduced its impact during the next few incidents we tracked.

That change made the client a much better citizen toward the services it depended on.
