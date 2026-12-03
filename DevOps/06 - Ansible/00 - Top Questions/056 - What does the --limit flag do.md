# What does the --limit flag do

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-does-the-limit-flag-do

#### **Interviewer:**

What does the limit flag do when running a playbook?

#### **Himanshu:**

It restricts a playbook run to just a subset of hosts matching whatever pattern you specify. Rather than running against the full set of hosts a play would otherwise target.

This is useful for testing a change against just one or two hosts before rolling it out more broadly.

#### **Interviewer:**

What kind of patterns can you pass to this flag to narrow down which hosts get targeted?

#### **Himanshu:**

- A specific single hostname
- A group name narrowing to just that group
- A wildcard pattern matching multiple hosts sharing a common naming convention

#### **Interviewer:**

Why would testing against a limited subset of hosts first matter before running the full intended scope?

#### **Himanshu:**

Because catching a problem against one or two hosts is far less costly than discovering it after it has already affected your entire fleet.

This staged testing approach mirrors the same canary style thinking used in other deployment contexts. Limiting initial exposure before expanding confidently.

#### **Interviewer:**

Does the limit flag change anything about the playbook itself or purely restrict which hosts it runs against?

#### **Himanshu:**

Purely restricts which hosts. The actual playbook logic itself stays completely unchanged regardless of how narrowly or broadly it is being targeted.

This means testing with limit gives you an accurate preview of exactly how the same unmodified playbook would behave once run against its full intended scope.

#### **Interviewer:**

Have you used this flag as part of a real staged rollout process for a important playbook change?

#### **Himanshu:**

Yes for a significant configuration change we first ran with limit narrowed to just a single canary host to confirm it behaved correctly before expanding to anything wider.

Once that canary run confirmed everything looked correct we gradually widened the limit pattern across successive runs until the change had safely reached our entire intended fleet.

That staged approach caught a subtle issue on the canary host before it would have otherwise affected our whole fleet all at once in a single unrestricted run.
