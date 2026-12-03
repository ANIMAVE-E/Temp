# What is schema validation and how would you apply it to configuration files in a script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-schema-validation-and-how-would-you-apply-it-to-configuration-files-in-a-script

#### **Interviewer:**

What is schema validation and how would you apply it to configuration files in a script?

#### **Himanshu:**

Schema validation checks a configuration's structure against a defined set of required fields types and constraints.

Applying it means loading a schema definition and running the parsed configuration through it before trusting the file.

#### **Interviewer:**

Why would you define a formal schema rather than writing manual if checks for each required field?

#### **Himanshu:**

- A schema centralizes validation rules in one clear declarative place
- Manual if checks scatter validation logic and are easy to forget updating consistently
- A schema also produces clearer error messages automatically without extra custom code

#### **Interviewer:**

Would you version the schema itself as the configuration format evolves over time?

#### **Himanshu:**

Yes versioning the schema lets old and new configuration formats coexist during a migration period.

Without versioning an update to the schema could break validation for configurations still written in the older format.

#### **Interviewer:**

What would you do if a configuration file failed schema validation in an automated pipeline?

#### **Himanshu:**

Failing the pipeline immediately with a clear error rather than letting an invalid configuration proceed further.

That fail fast behavior prevents a structurally broken configuration from ever reaching a real environment.

#### **Interviewer:**

Have you introduced schema validation into a real pipeline and did it catch configuration mistakes?

#### **Himanshu:**

Yes I added schema validation as an early pipeline step checking every configuration file before deployment proceeded.

It caught several configuration mistakes early including missing fields that would have caused real runtime failures otherwise.

That early catch saved the team from discovering those mistakes only after they had reached a live environment.
