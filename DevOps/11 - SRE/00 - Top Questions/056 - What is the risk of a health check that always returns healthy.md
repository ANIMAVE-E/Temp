# What is the risk of a health check that always returns healthy

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-risk-of-a-health-check-that-always-returns-healthy

#### **Interviewer:**

What is the risk of a health check that always returns healthy?

#### **Himanshu:**

A health check that always returns healthy hides real failures from the systems that depend on that signal.

Failover and alerting both stay silent while users experience a broken service the monitoring claims is fine.

#### **Interviewer:**

Why does this kind of silently broken health check tend to be so hard to catch before it causes real damage?

#### **Himanshu:**

- Everything looks green on every dashboard so nobody has a reason to investigate
- The failure only becomes visible once users start reporting problems directly
- By that point the gap between reality and the monitoring has already caused real impact

#### **Interviewer:**

How would a health check end up broken in this way in the first place?

#### **Himanshu:**

A common cause is a check that returns a hardcoded success response instead of testing real functionality.

Another common cause is a check testing the wrong endpoint entirely due to a configuration mistake.

#### **Interviewer:**

How would you catch this kind of silently broken health check before it causes a real incident?

#### **Himanshu:**

Periodically validate health checks by deliberately breaking the underlying component in a controlled test.

If the check does not go red during that deliberate failure the check itself is broken and needs fixing.

#### **Interviewer:**

Have you discovered a health check that was always returning healthy despite a real underlying problem?

#### **Himanshu:**

Yes a health check tested an endpoint that had been deprecated months earlier and always returned a cached success.

The real service behind it had been silently failing for users while every dashboard showed a perfectly healthy status.

Fixing that check to test the real current endpoint finally gave the team an honest signal to work from.
