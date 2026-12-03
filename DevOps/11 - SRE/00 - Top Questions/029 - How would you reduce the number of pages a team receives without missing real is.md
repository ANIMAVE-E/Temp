# How would you reduce the number of pages a team receives without missing real issues

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-reduce-the-number-of-pages-a-team-receives-without-missing-real-issues

#### **Interviewer:**

How would you reduce the number of pages a team receives without missing real issues?

#### **Himanshu:**

Start by classifying every existing alert as either actionable or informational and stop paging for informational ones.

Tighten thresholds on the remaining actionable alerts so they only fire when real user impact is likely.

#### **Interviewer:**

Why is the distinction between actionable and informational alerts the right starting point for this work?

#### **Himanshu:**

- It immediately separates what truly needs a human response from what can wait for business hours
- Informational noise is usually the biggest contributor to page volume in most systems
- Removing it alone often cuts page counts significantly before any threshold tuning even begins

#### **Interviewer:**

How would you avoid accidentally silencing an alert that later turns out to matter?

#### **Himanshu:**

Track any incident that occurs after an alert is downgraded and review whether that downgrade was a mistake.

That feedback loop catches bad tuning decisions quickly rather than letting them go unnoticed for months.

#### **Interviewer:**

Would grouping related alerts together help reduce page volume as well?

#### **Himanshu:**

Yes correlating alerts that share a root cause into a single page avoids waking someone up multiple times for one problem.

Good alert correlation tooling makes a real difference during a cascading failure with dozens of related symptoms.

#### **Interviewer:**

Have you cut a team's page volume significantly while still catching every real incident?

#### **Himanshu:**

Yes we cut one team's weekly page count from around sixty down to under ten through classification and correlation.

No real incident went undetected during that cleanup and the team's trust in their alerts improved noticeably.

It remains one of the clearest examples I have of quality mattering far more than raw alert quantity.
