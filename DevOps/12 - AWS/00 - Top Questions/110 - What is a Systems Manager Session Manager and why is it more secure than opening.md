# What is a Systems Manager Session Manager and why is it more secure than opening SSH ports

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-systems-manager-session-manager-and-why-is-it-more-secure-than-opening-ssh-ports

#### **Interviewer:**

What is a Systems Manager Session Manager and why is it more secure than opening SSH ports?

#### **Himanshu:**

Session Manager provides interactive shell access to instances through the Systems Manager agent without needing any open SSH port.

It is more secure because there is no inbound network port to attack and access is fully controlled and logged through IAM.

#### **Interviewer:**

Why does removing the open port specifically address one of the most common sources of instance compromise?

#### **Himanshu:**

- Open SSH ports are frequently targeted by automated scanning and brute force attack attempts
- Removing that port entirely eliminates that specific well known attack vector completely
- That elimination happens without sacrificing the interactive shell access engineers still truly need

#### **Interviewer:**

How does Session Manager's logging capability compare to what a team would typically have with traditional SSH access?

#### **Himanshu:**

Every Session Manager session can be logged in full including every command run which SSH rarely captures without extra tooling.

That built in comprehensive logging gives far better audit visibility than most SSH setups provide by default.

#### **Interviewer:**

Would you say adopting Session Manager requires giving up any capability engineers previously had through SSH?

#### **Himanshu:**

Not meaningfully engineers still get a familiar interactive shell experience while gaining better security and logging.

The transition mostly involves a different connection method rather than losing any real operational capability.

#### **Interviewer:**

Have you migrated a team to Session Manager and eliminated open SSH ports across a fleet of instances?

#### **Himanshu:**

Yes a fleet with open SSH ports across every instance migrated fully to Session Manager over a couple of sprints.

Closing every SSH port afterward removed a long standing attack surface that had existed since the fleet was first provisioned.

That migration also gave the team detailed session logs they had never had visibility into under the previous SSH based setup.
