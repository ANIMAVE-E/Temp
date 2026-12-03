# What is a soak test and what kind of issues does it uncover that a short load test misses

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-soak-test-and-what-kind-of-issues-does-it-uncover-that-a-short-load-test-misses

#### **Interviewer:**

What is a soak test and what kind of issues does it uncover that a short load test misses?

#### **Himanshu:**

A soak test applies sustained load over an extended period rather than the brief burst a typical load test uses.

It uncovers slow accumulating problems like memory leaks or resource exhaustion that only appear after prolonged operation.

#### **Interviewer:**

Why do these slow accumulating problems stay completely invisible during a short duration load test?

#### **Himanshu:**

- A short test simply does not run long enough for a slow leak or gradual resource drift to become visible
- The system can look perfectly healthy throughout a brief test while quietly accumulating a growing problem
- Only sustained duration reveals whether resource usage stabilizes or keeps climbing over time

#### **Interviewer:**

How long would a typical soak test need to run to reliably surface these slow accumulating issues?

#### **Himanshu:**

Often many hours or even multiple days depending on how slowly the specific issue being sought tends to accumulate.

Shorter soak tests risk missing an issue that only manifests after the longer real world duration production sees.

#### **Interviewer:**

What metrics would you specifically watch during a soak test to catch a developing problem early?

#### **Himanshu:**

Memory usage connection counts and file descriptor counts over the full duration of the sustained test run.

A steady upward trend in any of those over time signals a real accumulating issue worth investigating further.

#### **Interviewer:**

Have you run a soak test that caught a slow accumulating problem a short load test had previously missed?

#### **Himanshu:**

Yes a forty eight hour soak test revealed a slow file descriptor leak that a standard thirty minute load test never caught.

That leak would have eventually caused a real production outage days after any short test would have given a false all clear.

It convinced the team to add regular soak testing as a standard step before any major release going forward.
