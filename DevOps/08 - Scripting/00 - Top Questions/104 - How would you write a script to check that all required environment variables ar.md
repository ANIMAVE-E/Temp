# How would you write a script to check that all required environment variables are set before starting a service

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-check-that-all-required-environment-variables-are-set-before-starting-a-service

#### **Interviewer:**

How would you write a script to check that all required environment variables are set before starting a service?

#### **Himanshu:**

Defining the full list of required variables upfront then checking each one is present before letting the service start.

If any required variable is missing the script exits with a clear message rather than letting the service start incorrectly.

#### **Interviewer:**

Why would you want this check to run before the service starts rather than letting the service itself fail on a missing variable?

#### **Himanshu:**

- A service might fail with a vague or confusing error deep inside its own startup logic
- An upfront check gives a clear message naming exactly what is missing
- That clarity saves significant debugging time compared to a confusing service level failure

#### **Interviewer:**

Would you validate just presence or also the actual format of each required environment variable?

#### **Himanshu:**

Both matter. Presence alone does not guarantee the value is correctly formatted for what the service expects.

Validating format too catches a misconfigured value before the service tries using it incorrectly at runtime.

#### **Interviewer:**

Would you maintain the list of required variables separately or derive it automatically from the service's own configuration?

#### **Himanshu:**

Deriving it automatically where possible avoids the list drifting out of sync with what the service requires.

A manually maintained list risks becoming stale as the service's actual requirements change over time without anyone updating it.

#### **Interviewer:**

Have you added this kind of startup validation to a real service and did it save debugging time?

#### **Himanshu:**

Yes a service startup script validated required environment variables before attempting to start the service itself.

It once caught a missing database connection variable immediately rather than the service failing confusingly deep in its own startup.

That upfront clarity saved significant time compared to tracing a vague failure back to the actual missing configuration.
