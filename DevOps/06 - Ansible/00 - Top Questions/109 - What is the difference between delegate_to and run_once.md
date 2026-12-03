# What is the difference between delegate_to and run_once

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-delegate-to-and-run-once

#### **Interviewer:**

What is the actual difference between delegate_to and run_once?

#### **Himanshu:**

Delegate_to changes which host a task executes on.

Run_once ensures a task runs only a single time across the whole play rather than once per targeted host. Two different concerns.

#### **Interviewer:**

Can these two settings be combined together on the same task?

#### **Himanshu:**

- Yes a common pattern combining both together
- Run_once ensures the task fires only once across all targeted hosts
- Delegate_to controls exactly where that single execution happens

#### **Interviewer:**

Why would combining run_once with delegate_to matter for a real coordinated task?

#### **Himanshu:**

Because without run_once a task delegated to one specific host would still fire once for every host in the play. Redundantly executing on that same delegated target repeatedly.

Combining both ensures a coordinated action like a single database migration happens exactly once on exactly the correct host regardless of how many hosts the overall play is targeting.

#### **Interviewer:**

What would go wrong if you used delegate_to alone without run_once for something that should only happen once?

#### **Himanshu:**

The delegated action would run once for every host in the play. Potentially causing a database migration or similar action to run many redundant times against the exact same target.

For anything non idempotent that repeated execution could cause a real problem rather than just wasted redundant work.

#### **Interviewer:**

Have you combined delegate_to and run_once together for a real coordinated action in production?

#### **Himanshu:**

Yes a database migration needed to run exactly once delegated to our designated migration host rather than once per application server in the play.

Combining run_once with delegate_to on that specific task guaranteed it fired exactly one single time against exactly the correct host regardless of how many application servers the overall play was targeting.

Getting that combination right was important since running that migration multiple times would have caused real data consistency problems we could not afford to risk.
