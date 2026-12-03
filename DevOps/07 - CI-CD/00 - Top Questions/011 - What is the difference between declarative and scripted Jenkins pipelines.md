# What is the difference between declarative and scripted Jenkins pipelines

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-declarative-and-scripted-jenkins-pipelines

#### **Interviewer:**

What is the actual difference between declarative and scripted Jenkins pipelines?

#### **Himanshu:**

Declarative pipelines use a structured predefined syntax describing what the pipeline should do.

Scripted pipelines use raw Groovy code giving you far more flexibility but less built in structure and guardrails.

#### **Interviewer:**

Why would Jenkins introduce the declarative style as the newer recommended approach given scripted pipelines already offered more flexibility?

#### **Himanshu:**

- Declarative syntax is easier to read and validate before running
- It provides built in structure for common needs like stages and post actions
- That structure catches mistakes earlier than scripted pipelines' more freeform syntax would

#### **Interviewer:**

When would a team still need scripted pipelines rather than staying within declarative syntax?

#### **Himanshu:**

When a complex piece of logic cannot be cleanly expressed within declarative's more structured constraints.

Declarative pipelines do support embedding scripted blocks for exactly this kind of case. So you do not need to abandon declarative structure entirely just for one complex section.

#### **Interviewer:**

Would you recommend defaulting to declarative syntax for a new pipeline unless a need for scripted flexibility arises?

#### **Himanshu:**

Yes. Starting with declarative's clearer structure and only reaching for scripted blocks where necessary keeps a pipeline more maintainable overall.

Defaulting to scripted syntax purely out of habit or unfamiliarity with declarative would give up real structural benefits without an actual corresponding need.

#### **Interviewer:**

Have you migrated a real scripted pipeline to declarative syntax and what benefit did it deliver?

#### **Himanshu:**

Yes an older scripted pipeline had become hard to follow after years of incremental additions with no consistent structure.

Migrating it to declarative syntax with embedded scripted blocks only where necessary made the overall pipeline dramatically easier for anyone on the team to read and understand.

That readability improvement alone justified the migration effort even before counting the additional validation benefits declarative syntax provided.
