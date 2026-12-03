# What is the difference between Systems Manager Run Command and SSH access

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-systems-manager-run-command-and-ssh-access

#### **Interviewer:**

What is the difference between Systems Manager Run Command and SSH access?

#### **Himanshu:**

Run Command executes commands on instances through IAM controlled API calls without opening any inbound network port.

SSH access requires an open port and managed key pairs creating a network attack surface Run Command avoids entirely.

#### **Interviewer:**

Why does avoiding an open inbound network port matter so much for overall instance security posture?

#### **Himanshu:**

- An open SSH port is a constant potential attack surface regardless of how carefully access is managed
- Run Command's API based approach means there is no network port for an attacker to target at all
- That removal of the attack surface is a meaningful security improvement independent of how well SSH itself is configured

#### **Interviewer:**

How does access control and auditing differ between these two approaches in practice?

#### **Himanshu:**

Run Command access is controlled and logged through IAM and CloudTrail while SSH access relies on key management and separate logging.

That IAM based control integrates naturally with the same access model already used for every other AWS permission.

#### **Interviewer:**

Would you say Run Command fully replaces the need for SSH access or are there scenarios still requiring it?

#### **Himanshu:**

Run Command handles most routine operational needs though some deep interactive debugging scenarios might still benefit from direct shell access.

Session Manager directly bridges that gap by providing interactive shell access without SSH's open port requirement.

#### **Interviewer:**

Have you migrated a team from SSH based operations to Run Command and seen a real security improvement result?

#### **Himanshu:**

Yes a team relying on SSH access across their fleet had accumulated stale key pairs nobody had audited in years.

Migrating to Run Command eliminated that entire SSH attack surface and gave IAM based auditable access to every operation instead.

That migration closed a security gap that had been quietly accumulating risk for a long time before anyone addressed it.
