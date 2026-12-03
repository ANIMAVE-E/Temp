# What is the difference between pip requirements.txt and a lock file like poetry.lock

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-pip-requirements-txt-and-a-lock-file-like-poetry-lock

#### **Interviewer:**

What is the actual difference between a pip requirements txt file and a lock file like poetry lock?

#### **Himanshu:**

A requirements txt file lists dependencies often with loose version ranges rather than exact pinned versions.

A lock file records the exact resolved version of every dependency including transitive ones for fully reproducible installs.

#### **Interviewer:**

Why would that difference in exactness matter for an automation script running in production?

#### **Himanshu:**

- Loose version ranges mean two installs at different times could resolve to different actual versions
- A lock file guarantees the exact same dependency tree installs every single time
- That reproducibility avoids a subtle bug caused by an unexpected transitive dependency upgrade

#### **Interviewer:**

Would a pinned requirements txt file achieve the same reproducibility as a proper lock file?

#### **Himanshu:**

Mostly for direct dependencies. But transitive dependencies still resolve dynamically unless every one is pinned explicitly too.

A lock file automates that full pinning including transitive dependencies which a manually pinned requirements file rarely covers completely.

#### **Interviewer:**

Would you recommend a lock file for every automation script regardless of size?

#### **Himanshu:**

For small throwaway scripts it might be overkill. For anything running repeatedly in production it is worth the setup.

The goal is avoiding a surprise dependency change breaking a script that was working fine the day before.

#### **Interviewer:**

Have you been bitten by a dependency resolving differently between two runs due to missing a lock file?

#### **Himanshu:**

Yes a scheduled script broke overnight after a transitive dependency silently upgraded and changed its actual behavior.

Nothing in our own code had changed which made the failure confusing until we traced it to that dependency shift.

Switching to a lock file for that script's environment prevented that exact kind of surprise from happening again.
