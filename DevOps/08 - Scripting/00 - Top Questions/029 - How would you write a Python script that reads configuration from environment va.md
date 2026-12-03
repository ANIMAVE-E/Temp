# How would you write a Python script that reads configuration from environment variables with sensible defaults

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-that-reads-configuration-from-environment-variables-with-sensible-defaults

#### **Interviewer:**

How would you write a Python script that reads configuration from environment variables with sensible defaults?

#### **Himanshu:**

Using os environ get calls with a fallback default value for anything that is not strictly required to be set.

For required values that have no safe default the script should fail fast with a clear message if they are missing.

#### **Interviewer:**

Why would you want the script to fail fast rather than silently falling back to some default for a required value?

#### **Himanshu:**

- A silent fallback could run the script against the wrong environment without anyone noticing
- Failing fast surfaces the misconfiguration immediately rather than causing a confusing failure later
- It forces whoever is running the script to explicitly provide values that matter

#### **Interviewer:**

How would you validate that an environment variable's value is the correct type rather than just present?

#### **Himanshu:**

Explicitly converting and validating it right after reading like parsing a numeric string into an integer with error handling.

Catching that conversion failure early gives a clear error rather than a confusing type error much later in the script.

#### **Interviewer:**

Would you centralize all environment variable reading in one place or scatter it throughout the script?

#### **Himanshu:**

Centralizing it in one configuration module makes it easy to see every setting the script depends on at a glance.

Scattering it throughout the codebase makes it hard to know what configuration the script requires without reading everything.

#### **Interviewer:**

Have you built a script with this kind of centralized configuration handling and did it prevent a misconfiguration issue?

#### **Himanshu:**

Yes a deployment script centralized all its environment variable reading with validation at startup before doing anything else.

That upfront validation once caught a missing required variable immediately rather than letting the script fail midway through a deployment.

Failing fast at the very start saved us from a partially completed deployment that would have been much harder to clean up.
