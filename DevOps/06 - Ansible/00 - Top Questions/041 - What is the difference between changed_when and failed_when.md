# What is the difference between changed_when and failed_when

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-changed-when-and-failed-when

#### **Interviewer:**

What is the actual difference between changed_when and failed_when?

#### **Himanshu:**

Changed_when controls whether a task reports itself as having made a change.

Failed_when controls whether a task reports itself as having failed. They control two separate independent aspects of a task's reported outcome.

#### **Interviewer:**

Why would a task need custom logic for either of these rather than relying on Ansible's own default behavior?

#### **Himanshu:**

- Command and shell tasks report changed by default regardless of whether anything changed
- A command might exit with a nonzero code that does not represent a real failure
- Custom conditions let you accurately express what change and failure mean for that specific command

#### **Interviewer:**

Can you give a concrete example of when you would need a custom failed_when condition?

#### **Himanshu:**

A command that returns a specific nonzero exit code to indicate a benign already exists condition rather than a error.

Without a custom failed_when Ansible would treat that nonzero exit code as an actual failure even though it represented an acceptable outcome for that specific command.

#### **Interviewer:**

Would you recommend adding these custom conditions to every single command or shell task defensively?

#### **Himanshu:**

Not universally. Only when the command's actual default exit code or output does not accurately represent what change or failure means for that specific case.

Adding custom conditions everywhere regardless of need just adds unnecessary complexity without any real corresponding benefit.

#### **Interviewer:**

Have you written a custom failed_when condition to correctly handle a command with a misleading default failure behavior?

#### **Himanshu:**

Yes a command legitimately returned a specific nonzero exit code when a resource already existed. Which was a perfectly fine outcome for our use case rather than a failure.

Adding a failed_when condition that only treated unexpected exit codes as real failures let that task correctly succeed on runs where the resource already existed rather than incorrectly failing every single time.

Getting that condition exactly right required carefully reading the command's own documentation for what each possible exit code meant before writing the correct failed_when logic.
