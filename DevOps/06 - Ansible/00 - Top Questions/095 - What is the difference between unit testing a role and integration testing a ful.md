# What is the difference between unit testing a role and integration testing a full playbook

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-unit-testing-a-role-and-integration-testing-a-full-playbook

#### **Interviewer:**

What is the actual difference between unit testing a role and integration testing a full playbook?

#### **Himanshu:**

Unit testing a role verifies that one specific role behaves correctly in isolation.

Integration testing a full playbook verifies that multiple roles and plays work correctly together as a complete coordinated system.

#### **Interviewer:**

Why would you need both of these testing levels rather than relying on just one alone?

#### **Himanshu:**

- A role could pass its own isolated tests perfectly while still failing when combined with other roles
- Integration issues only surface once multiple pieces interact together
- Unit tests are faster and catch problems earlier while integration tests catch a different class of issue

#### **Interviewer:**

What kind of problem would integration testing catch that a role's own isolated unit test would never reveal?

#### **Himanshu:**

Something like two roles both trying to manage the exact same file or service in conflicting ways. Neither role's own isolated test would ever reveal that conflict.

Only running them together as part of a full integration test against a realistic combined scenario would surface that kind of interaction problem.

#### **Interviewer:**

Would you recommend running full integration tests on every single commit or only at certain checkpoints?

#### **Himanshu:**

Given their higher cost in time and resources many teams run full integration tests less frequently. Perhaps on merge to a main branch rather than every single commit.

Unit tests for individual roles being fast and cheap makes sense to run on every commit while reserving the more expensive integration tests for meaningful checkpoints.

#### **Interviewer:**

Have you caught a real integration level problem that individual role unit tests had completely missed?

#### **Himanshu:**

Yes two roles that each passed their own isolated tests perfectly both happened to manage the exact same configuration file when combined together in a real full playbook.

Only our integration test running the complete combined playbook against a realistic scenario revealed that conflict between the two roles.

It reinforced why relying purely on isolated unit tests without any broader integration testing would have left a real problem completely undetected until it reached production.
