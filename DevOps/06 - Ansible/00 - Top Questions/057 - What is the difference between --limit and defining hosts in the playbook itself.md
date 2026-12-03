# What is the difference between --limit and defining hosts in the playbook itself

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-limit-and-defining-hosts-in-the-playbook-itself

#### **Interviewer:**

What is the actual difference between the limit flag and defining hosts directly in the playbook itself?

#### **Himanshu:**

The playbook's own hosts field defines the maximum possible scope that play could ever target.

The limit flag further narrows that scope for one specific run without permanently changing the playbook's own actual definition at all.

#### **Interviewer:**

Why does that distinction between a permanent scope and a temporary narrowing matter?

#### **Himanshu:**

- Editing the playbook's hosts field directly would permanently change its default target for every future run
- Using limit only narrows scope for that one specific invocation
- This lets you safely test a subset without risking accidentally leaving the playbook permanently misconfigured

#### **Interviewer:**

Can the limit flag expand a playbook's scope beyond what its own hosts field originally defined?

#### **Himanshu:**

No it can only narrow. It cannot add hosts outside of what the playbook's own hosts field already includes as its maximum possible scope.

Trying to limit to a host outside that original defined scope would simply match nothing at all rather than expanding beyond it.

#### **Interviewer:**

Would you recommend editing a playbook's hosts field temporarily for testing rather than using the limit flag?

#### **Himanshu:**

No. That approach risks accidentally committing that temporary narrowed scope or simply forgetting to revert it before the next real run.

Using limit keeps the playbook's own actual definition completely untouched while still letting you safely test against a narrower subset whenever needed.

#### **Interviewer:**

Have you seen a real mistake caused by someone temporarily editing a playbook's hosts field instead of using limit?

#### **Himanshu:**

Yes someone once temporarily narrowed a playbook's hosts field for testing and forgot to revert it before committing. Which silently narrowed that playbook's actual production scope for everyone else afterward.

That mistake went unnoticed for a while until someone else's real intended run against the full fleet quietly only affected a small subset instead.

It became a strong lesson for our team to always use the limit flag for any temporary scope narrowing rather than ever touching the playbook's own actual hosts definition for that purpose.
