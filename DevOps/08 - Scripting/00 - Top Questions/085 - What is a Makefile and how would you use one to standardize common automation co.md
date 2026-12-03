# What is a Makefile and how would you use one to standardize common automation commands

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-makefile-and-how-would-you-use-one-to-standardize-common-automation-commands

#### **Interviewer:**

What is a Makefile and how would you use one to standardize common automation commands?

#### **Himanshu:**

A Makefile defines named targets each mapping to an actual shell command or sequence of commands.

Using it means running a short memorable target name instead of remembering the actual full underlying command every time.

#### **Interviewer:**

Why would that standardization matter for a team working on the same project?

#### **Himanshu:**

- Everyone runs the same consistent command regardless of their own personal habits
- New team members discover available actions just by reading the Makefile itself
- It reduces the chance of someone running a slightly wrong variant of a common command

#### **Interviewer:**

What kind of common tasks would you wrap into Makefile targets for a typical project?

#### **Himanshu:**

Things like running tests linting the code building an artifact or deploying to a target environment.

Wrapping those common tasks keeps the actual underlying commands consistent no matter who runs them or when.

#### **Interviewer:**

Would you use a Makefile even for a project that already has other tooling like npm scripts or a task runner?

#### **Himanshu:**

Not necessarily. If the project already has an established tool for this I would use that rather than adding another one.

A Makefile makes the most sense when nothing else already fills that standardization role for the project.

#### **Interviewer:**

Have you introduced a Makefile to a real project and did it reduce confusion for the team?

#### **Himanshu:**

Yes a project had inconsistent ad hoc commands scattered across various documentation and people's own personal notes.

Introducing a Makefile centralized every common command in one place that everyone referenced consistently.

New team members ramped up faster since the Makefile itself served as a living list of available actions.
