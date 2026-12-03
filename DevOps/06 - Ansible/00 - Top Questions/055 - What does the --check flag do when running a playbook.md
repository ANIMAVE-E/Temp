# What does the --check flag do when running a playbook

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-does-the-check-flag-do-when-running-a-playbook

#### **Interviewer:**

What does the check flag do when running a playbook?

#### **Himanshu:**

It runs the entire playbook in check mode. Simulating what would happen without making any real changes.

It is the command line switch that activates the check mode behavior discussed earlier as a standalone concept.

#### **Interviewer:**

What would you want to review from a run using this flag before deciding to run it for real?

#### **Himanshu:**

- Which tasks reported they would make a change
- Whether any task reported a failure even in simulation
- Whether the overall summary of proposed changes matches what you expected

#### **Interviewer:**

Does combining this flag with diff mode give you a more complete preview than using check alone?

#### **Himanshu:**

Yes. Check alone tells you what would change. Diff mode adds the actual content level detail of exactly what would be different.

Using both together gives you a thorough preview before ever committing to a real run against actual infrastructure.

#### **Interviewer:**

Would you recommend making this flag a mandatory step before every single production playbook run?

#### **Himanshu:**

For anything critical yes. For very routine well understood changes it can feel like unnecessary friction. Though the safety benefit is usually still worth it.

Many teams build this check step directly into their CI pipeline as a mandatory gate before allowing the real apply to proceed.

#### **Interviewer:**

Have you built a real pipeline that mandates this check flag as a gate before allowing a real run?

#### **Himanshu:**

Yes our CI pipeline runs every playbook with the check flag first and requires a human to review that output before the real unrestricted run is ever allowed to proceed.

That gate has caught several unexpected proposed changes before they ever reached real production infrastructure. Exactly the kind of safety net it was designed to provide.

It added a small amount of friction to our deployment process but the confidence it gave us in every real production change was worth that small tradeoff.
