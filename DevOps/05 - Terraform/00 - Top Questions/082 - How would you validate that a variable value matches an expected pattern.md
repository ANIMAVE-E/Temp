# How would you validate that a variable value matches an expected pattern

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-validate-that-a-variable-value-matches-an-expected-pattern

#### **Interviewer:**

How would you validate that a variable value matches an expected pattern beyond just its basic type?

#### **Himanshu:**

Using a validation block inside the variable declaration with a condition expression and a clear error message.

It runs during plan and rejects the value with your custom error message if the condition evaluates false.

#### **Interviewer:**

What are some concrete real world examples of the kind of pattern validation you might want beyond basic typing?

#### **Himanshu:**

- Requiring a string to match a specific naming convention through a regex check
- Requiring a number to fall within an acceptable range
- Requiring a string to be one of a specific set of allowed values

#### **Interviewer:**

Why would this kind of custom validation matter beyond what basic type constraints already provide?

#### **Himanshu:**

Because a type constraint alone only confirms something is a string. It says nothing about whether that string is a valid value for your specific use case.

Custom validation catches domain specific mistakes that a generic type check was never designed to catch on its own.

#### **Interviewer:**

Does a validation block's error message matter for how useful this feature ends up being in practice?

#### **Himanshu:**

Yes a lot. A clear specific error message tells the caller exactly what was wrong and how to fix it.

A vague or generic error message defeats much of the purpose since the caller would still need to dig through the variable's own definition to understand what was expected.

#### **Interviewer:**

Have you written a real validation block that caught a mistake before it caused a bigger problem?

#### **Himanshu:**

Yes we added a validation block requiring an environment variable to be exactly one of dev staging or prod rather than any arbitrary string.

It caught a typo where someone had entered production instead of prod. Something that would have silently created a mismatched or missing environment specific configuration if left unvalidated.

That clear error message pointing out the exact expected values meant the mistake was fixed within seconds rather than becoming a confusing downstream issue.
