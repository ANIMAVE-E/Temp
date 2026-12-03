# What does the debug module do

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-does-the-debug-module-do

#### **Interviewer:**

What does the debug module do?

#### **Himanshu:**

Prints a message or a variable's value during a playbook run. Useful for inspecting what a variable contains at a specific point in execution.

It never changes anything on the target host. It is purely for visibility into what is happening during a run.

#### **Interviewer:**

What are the actual different ways you can use the debug module for inspecting different kinds of information?

#### **Himanshu:**

- Printing a simple custom message for context
- Printing the value of a specific variable directly
- Printing an entire registered result to see everything a previous task returned

#### **Interviewer:**

Why would printing an entire registered result be more useful than just printing one specific field from it?

#### **Himanshu:**

Because seeing the full structure reveals exactly what fields are available. Something you might not know in advance without inspecting it fully first.

That full visibility often reveals a field you did not even realize existed that turns out to be exactly what you needed for a later task.

#### **Interviewer:**

Does using debug tasks add any real overhead to a playbook run that would matter for production use?

#### **Himanshu:**

Negligible overhead for the debug module itself. Though leaving many debug tasks scattered throughout a production playbook can add unnecessary noise to its output.

Most teams remove or comment out debug tasks once they have finished the actual debugging they were added for. Rather than leaving them permanently cluttering production run output.

#### **Interviewer:**

Have you used the debug module to solve a real confusing variable related problem in a playbook?

#### **Himanshu:**

Yes a template was rendering with an unexpected value and adding a debug task right before that template task revealed the actual variable value being fed into it at that exact point.

Seeing that unexpected actual value immediately made the root cause obvious. A variable was being overridden earlier in the play by something we had not realized was taking effect.

That single debug task turned a confusing mystery into an obvious two minute fix once we could see what was happening at that specific point in the run.
