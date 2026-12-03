# What is the difference between a runbook and a playbook

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-runbook-and-a-playbook

#### **Interviewer:**

What is the difference between a runbook and a playbook?

#### **Himanshu:**

A runbook covers a specific known problem with precise steps while a playbook covers a broader category of response.

A playbook might describe how to handle any severity one incident while a runbook covers one exact failure mode.

#### **Interviewer:**

Why is it useful to maintain both a broad playbook and specific narrow runbooks rather than just one type?

#### **Himanshu:**

- A playbook orients a responder when the exact problem is not yet known
- A runbook gives precise action once the specific failure has been identified
- Together they cover both the uncertain early phase and the clear diagnosis phase of an incident

#### **Interviewer:**

Could you give an example of a playbook versus a runbook for the same general incident type?

#### **Himanshu:**

A playbook might outline the general steps for any severity one outage like paging roles and starting a bridge call.

A runbook nested inside that playbook would cover the exact steps for restoring a specific failed database cluster.

#### **Interviewer:**

Would you say every team needs a formal playbook even if they already have detailed runbooks?

#### **Himanshu:**

Yes runbooks alone leave a gap during the early confused minutes before the specific cause is even known.

A playbook fills that gap by giving structure to the response before a runbook even becomes relevant.

#### **Interviewer:**

Have you used a playbook to guide an early response before the specific runbook became clear?

#### **Himanshu:**

Yes during an unclear degradation the playbook told us to open a bridge call and start triage before we knew the cause.

Once the specific database issue became clear we switched straight into the matching runbook for the fix.

That layered structure kept the response calm and organized even while the root cause was still unknown.
