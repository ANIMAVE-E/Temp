# How would you validate that required arguments were passed to a Bash script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-validate-that-required-arguments-were-passed-to-a-bash-script

#### **Interviewer:**

How would you validate that required arguments were passed to a Bash script?

#### **Himanshu:**

Checking after parsing whether each required variable holds a value and exiting with a clear message if not.

That check happens right at the start before the script proceeds to do any real work.

#### **Interviewer:**

Why would you want that validation to happen immediately at the start rather than whenever the argument is first used?

#### **Himanshu:**

- Failing early avoids doing partial work before discovering a missing argument
- It gives a clear upfront error rather than a confusing failure somewhere in the middle
- Someone running the script gets immediate feedback about what they forgot to provide

#### **Interviewer:**

What would you include in the error message when a required argument is missing?

#### **Himanshu:**

The name of the missing argument and a short example of the correct actual invocation for reference.

That example saves the person running the script from having to dig through documentation separately.

#### **Interviewer:**

Would you validate the value's format too or just that it was provided at all?

#### **Himanshu:**

Both matter. Checking presence catches a missing argument while format validation catches an malformed one.

Skipping format validation risks the script failing confusingly later once it tries using a badly formatted value.

#### **Interviewer:**

Have you added this kind of upfront validation to a real script and did it save someone time?

#### **Himanshu:**

Yes a deployment script validated its required environment argument against a list of valid environment names.

Someone once typo'd the environment name and the script caught it immediately with a clear message instead of failing midway.

That upfront validation likely prevented an accidental deployment to the wrong environment entirely.
