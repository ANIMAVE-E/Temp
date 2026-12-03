# How would you handle a command that might not exist on all systems in a portable script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-a-command-that-might-not-exist-on-all-systems-in-a-portable-script

#### **Interviewer:**

How would you handle a command that might not exist on all systems in a portable script?

#### **Himanshu:**

Checking whether the command exists using something like command dash v before relying on it.

If it is missing the script can either fall back to an alternative or exit with a clear message about what is required.

#### **Interviewer:**

Why would you prefer checking upfront rather than just letting the script fail naturally if the command is missing?

#### **Himanshu:**

- A upfront check gives a clear error naming exactly what is missing
- Letting it fail naturally produces a confusing generic command not found error
- Upfront checking also lets the script offer a fallback rather than just failing outright

#### **Interviewer:**

What would a reasonable fallback look like if a preferred command was missing?

#### **Himanshu:**

Falling back to a more universally available alternative command that accomplishes roughly the same actual task.

If no reasonable fallback exists the script should fail clearly rather than silently skipping that functionality.

#### **Interviewer:**

Would you document these external command dependencies somewhere for whoever runs the script?

#### **Himanshu:**

Yes listing required commands near the top of the script or in accompanying documentation helps set expectations upfront.

That documentation combined with the runtime check gives someone a clear picture of what the script needs to run.

#### **Interviewer:**

Have you run into a real script breaking on a system missing an assumed command?

#### **Himanshu:**

Yes a script assumed a specific JSON processing tool was installed which was missing on a freshly provisioned system.

It failed with a confusing command not found error until we traced it back to that actual missing dependency.

Adding an upfront check with a clear error message would have saved significant time diagnosing that specific failure.
