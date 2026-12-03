# What is file integrity monitoring and where would you apply it

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-file-integrity-monitoring-and-where-would-you-apply-it

#### **Interviewer:**

What is file integrity monitoring and where would you apply it?

#### **Himanshu:**

It tracks changes to critical files and alerts when something changes unexpectedly outside a known legitimate process.

You would apply it to system binaries configuration files and anything else where an unauthorized change signals real trouble.

#### **Interviewer:**

Why would you specifically focus this monitoring on files rather than trying to monitor every possible system change?

#### **Himanshu:**

- Files represent a concrete stable target that is meaningful to compare against a known baseline
- Focusing broadly on every possible change would create overwhelming noise with little real signal
- Critical files are also where an attacker's persistence mechanisms most commonly show up

#### **Interviewer:**

What would you do to avoid false alarms from legitimate file changes like a normal software update?

#### **Himanshu:**

Establishing a maintenance window where expected changes are excluded from triggering an alert.

Without that exclusion every legitimate update would generate noise that trains people to ignore real alerts eventually.

#### **Interviewer:**

Would you apply file integrity monitoring to every system or focus it on the most critical ones?

#### **Himanshu:**

Focusing on the most critical systems first gives the best return given the real overhead of running this monitoring everywhere.

Expanding coverage over time as resources allow still makes sense rather than stopping at just the initial critical set.

#### **Interviewer:**

Have you used file integrity monitoring to catch a real unauthorized change on a critical system?

#### **Himanshu:**

Yes file integrity monitoring flagged an unexpected modification to a configuration file outside any known deployment process.

Investigating it revealed an unauthorized manual change that had bypassed our normal review process entirely.

That catch closed both the immediate issue and a process gap that had let the unauthorized change happen in the first place.
