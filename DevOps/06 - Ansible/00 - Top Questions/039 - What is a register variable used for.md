# What is a register variable used for

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-register-variable-used-for

#### **Interviewer:**

What is a register variable used for in Ansible?

#### **Himanshu:**

Capturing the result of a task so it can be referenced by later tasks in the same play.

The registered value includes things like whether the task changed anything its return code and any output it produced.

#### **Interviewer:**

What kind of information does a registered variable contain beyond just a simple success or failure flag?

#### **Himanshu:**

- Whether the task reported a change
- The return code from any command that was executed
- Standard output and standard error captured from that command
- A failed field indicating whether the task ultimately failed

#### **Interviewer:**

Why would you need to register a task's result rather than just letting the playbook continue normally?

#### **Himanshu:**

Because a later task might need to make a decision based on what that earlier task found or did.

Without registering it that information would simply be lost once the task completed. There would be no way for a later task to reference it at all.

#### **Interviewer:**

Does registering a variable work the same way for every kind of task or only for command based ones?

#### **Himanshu:**

It works for any task type. Though the actual useful fields available in that registered result vary depending on which module produced it.

A command module's registered result will have meaningful stdout and return code fields. A different module might expose entirely different relevant fields specific to its own purpose.

#### **Interviewer:**

Have you used a registered variable to make a real decision later in a playbook?

#### **Himanshu:**

Yes we registered the result of a command checking whether a specific service configuration file already existed before deciding whether to create it.

A later task's when condition referenced that registered result to decide whether it should run. Avoiding an unnecessary duplicate creation attempt if the file was already present.

That pattern of registering a check and then conditionally acting on it later became a common building block across many of our playbooks after that.
