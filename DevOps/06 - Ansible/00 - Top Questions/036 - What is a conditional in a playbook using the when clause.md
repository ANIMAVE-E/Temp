# What is a conditional in a playbook using the when clause

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-conditional-in-a-playbook-using-the-when-clause

#### **Interviewer:**

What is a conditional in a playbook using the when clause?

#### **Himanshu:**

A task level condition that determines whether that specific task runs at all against a given host.

If the when expression evaluates false the task is skipped entirely for that host rather than running unnecessarily.

#### **Interviewer:**

What are some concrete real world examples of when you would reach for a when clause?

#### **Himanshu:**

- Only running a task on hosts matching a specific operating system fact
- Skipping a task based on the result of an earlier registered task
- Only performing an action when a specific variable is defined

#### **Interviewer:**

Does a when condition apply per host individually or does it evaluate once for the whole play?

#### **Himanshu:**

It evaluates individually per host. One host might skip a task while another host in the same play runs it. Depending on each host's own actual facts and variables.

This per host evaluation is what lets one single playbook correctly adapt its behavior across a diverse set of target machines.

#### **Interviewer:**

Can a when clause combine multiple conditions together rather than checking just one thing?

#### **Himanshu:**

Yes through logical and or expressions combining multiple conditions into one single evaluated result.

This lets you express nuanced conditions like only running a task on production hosts that also match a specific operating system all in one single when clause.

#### **Interviewer:**

Have you used a complex combined when condition to correctly target a specific narrow set of hosts?

#### **Himanshu:**

Yes a task needed to run only on production database servers running a specific operating system version. Requiring combining three separate conditions together in one when clause.

Getting that combined condition exactly right took some careful testing since a mistake there could have either skipped hosts that needed the task or run it somewhere it should not have.

Once verified it correctly and precisely targeted exactly the intended narrow set of hosts without accidentally affecting anything outside that specific scope.
