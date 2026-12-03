# How would you print the value of a variable during a playbook run

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-print-the-value-of-a-variable-during-a-playbook-run

#### **Interviewer:**

How would you print the value of a specific variable during a playbook run?

#### **Himanshu:**

Adding a debug task with the var argument set to that specific variable's name.

It prints the variable's current resolved value right at that point in execution. Whatever it happens to be at that specific moment.

#### **Interviewer:**

Why would you use the var argument specifically rather than the msg argument for this purpose?

#### **Himanshu:**

- Var directly prints a variable's name and its actual value in a clean structured way
- Msg is meant for a custom formatted message you construct yourself
- Var is simpler when you just want to see exactly what a variable currently holds

#### **Interviewer:**

Could you combine both var and msg together for a more informative debugging output?

#### **Himanshu:**

Not directly in the same debug task since they are alternative ways of specifying what to display.

You could use msg with an inline Jinja2 expression referencing the variable to achieve a similarly informative combined output if needed.

#### **Interviewer:**

Would you leave these debug print statements in a production playbook permanently or remove them after debugging?

#### **Himanshu:**

Generally remove them once you have resolved whatever you were investigating. Permanent debug output just adds unnecessary noise to normal production runs.

If ongoing visibility into a specific variable is valuable a proper logging or monitoring solution is usually a better long term fit than a leftover debug task.

#### **Interviewer:**

Have you left a debug print statement in a playbook longer than intended and had it cause any real confusion?

#### **Himanshu:**

Yes a debug task added during an investigation was accidentally left in and started cluttering our normal production run output with information nobody needed to see anymore.

Someone eventually asked what that specific output meant which prompted us to finally clean it up and remove it entirely.

It became a good reminder to track and remove temporary debug tasks as a part of closing out any investigation. Not just leaving them behind indefinitely once the immediate need had passed.
