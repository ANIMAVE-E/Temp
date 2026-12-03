# What is alert deduplication and how does it work

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-alert-deduplication-and-how-does-it-work

#### **Interviewer:**

What is alert deduplication and how does it work?

#### **Himanshu:**

Alert deduplication recognizes when the same underlying condition keeps firing and collapses repeats into one active alert.

It works by matching alerts on identifying labels so a repeated firing updates the existing alert rather than creating a new one.

#### **Interviewer:**

Why does this matter beyond simply reducing notification count?

#### **Himanshu:**

- Without deduplication a flapping condition could generate a new notification every time it fires
- That flood makes it hard to tell whether something new happened or the same issue is still ongoing
- Deduplication keeps the state of an ongoing issue clear as a single tracked alert

#### **Interviewer:**

What would you need to define correctly for deduplication to work as intended?

#### **Himanshu:**

The set of labels considered identifying for a given alert type.

Too broad a definition merges unrelated alerts together while too narrow a one fails to deduplicate real repeats.

#### **Interviewer:**

Would you deduplicate across different alert rules or only within the same rule?

#### **Himanshu:**

Typically within the same rule since different rules usually represent truly different conditions worth tracking separately.

Merging across different rules risks hiding a distinct problem behind an unrelated existing alert.

#### **Interviewer:**

Have you tuned deduplication for a real alerting system and did it fix a flapping alert problem?

#### **Himanshu:**

Yes a flapping condition on one service was generating a new page every few minutes for hours.

Correcting the deduplication labels collapsed that into a single ongoing alert instead.

On call immediately became far less exhausting once that specific flapping pattern stopped flooding the channel.
