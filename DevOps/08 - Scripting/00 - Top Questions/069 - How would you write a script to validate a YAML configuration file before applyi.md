# How would you write a script to validate a YAML configuration file before applying it

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-validate-a-yaml-configuration-file-before-applying-it

#### **Interviewer:**

How would you write a script to validate a YAML configuration file before applying it?

#### **Himanshu:**

Parsing the YAML file first to catch a basic syntax error before attempting anything further.

Then validating the parsed structure against expected fields and types to catch a logically invalid configuration too.

#### **Interviewer:**

Why would you validate the parsed structure separately rather than just trusting successful YAML parsing alone?

#### **Himanshu:**

- Valid YAML syntax does not guarantee the actual content matches what the consuming system expects
- A missing required field would parse fine but still cause a real failure once applied
- Structural validation catches that gap before the bad configuration ever reaches production

#### **Interviewer:**

Would you write this structural validation logic yourself or use a schema validation tool?

#### **Himanshu:**

For a simple configuration writing basic checks myself keeps things lightweight without an extra dependency.

For anything more complex a proper schema validation tool catches far more edge cases than hand rolled checks would.

#### **Interviewer:**

What would you do if validation caught a problem with the configuration file?

#### **Himanshu:**

Failing clearly with a specific message pointing at exactly which field or value caused the validation to fail.

That specificity saves whoever wrote the configuration from having to guess what went wrong.

#### **Interviewer:**

Have you built and used this kind of YAML validation script and did it prevent a bad deploy?

#### **Himanshu:**

Yes a validation script caught a missing required field in a configuration file before it was applied to production.

Without that upfront check the missing field would have caused a confusing failure much later during the actual deployment.

It reinforced how much value upfront validation adds compared to discovering a problem only after it has caused damage.
