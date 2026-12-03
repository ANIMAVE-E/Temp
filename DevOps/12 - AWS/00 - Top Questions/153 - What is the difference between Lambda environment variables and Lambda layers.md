# What is the difference between Lambda environment variables and Lambda layers

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-lambda-environment-variables-and-lambda-layers

#### **Interviewer:**

What is the difference between Lambda environment variables and Lambda layers?

#### **Himanshu:**

Environment variables hold configuration values a function reads at runtime like connection strings or feature flags.

Layers hold actual code or dependencies a function imports and executes rather than simple configuration values.

#### **Interviewer:**

Why is it important to keep this distinction clear when designing how a Lambda function is configured and structured?

#### **Himanshu:**

- Configuration values change independently of code and should not require a full deployment to update
- Shared code belongs in a layer since it needs to be imported and executed rather than just read as a value
- Confusing the two leads to awkward workarounds like stuffing code into an environment variable

#### **Interviewer:**

What would be an example of something that clearly belongs as an environment variable rather than in a layer?

#### **Himanshu:**

A database connection string or an API endpoint URL that might differ between development and production environments.

That kind of value changes per environment without needing any change to the underlying function code itself.

#### **Interviewer:**

Would you ever store a secret value directly in a Lambda environment variable?

#### **Himanshu:**

Generally avoid it since environment variables are visible to anyone with sufficient IAM permissions to view function configuration.

A dedicated secrets service is a safer place for truly sensitive values rather than plain environment variables.

#### **Interviewer:**

Have you had to correct a design that mixed up the appropriate use of environment variables versus layers for a Lambda function?

#### **Himanshu:**

Yes a team had duplicated a utility library's code as a giant environment variable string rather than using a proper layer.

Refactoring it into an actual layer with the configuration values moved to real environment variables cleaned up that awkward design significantly.

It reinforced why each mechanism has a specific intended purpose rather than being interchangeable for any kind of function content.
