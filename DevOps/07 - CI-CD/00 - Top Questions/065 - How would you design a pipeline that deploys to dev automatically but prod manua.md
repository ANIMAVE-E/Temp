# How would you design a pipeline that deploys to dev automatically but prod manually

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-design-a-pipeline-that-deploys-to-dev-automatically-but-prod-manually

#### **Interviewer:**

How would you design a pipeline that deploys to dev automatically but prod manually?

#### **Himanshu:**

Configuring automatic deployment triggered on every merge for the dev stage while adding a manual approval gate before the production stage.

Everything up through dev flows automatically. The pipeline pauses at production until someone explicitly approves it continuing.

#### **Interviewer:**

What would the actual overall pipeline structure look like expressing this different behavior per environment?

#### **Himanshu:**

- A build and test stage running the same way regardless of target environment
- A dev deployment stage triggering automatically once tests pass
- A production deployment stage gated behind an explicit manual approval

#### **Interviewer:**

Why would a team want dev deployments to happen automatically rather than also gating those behind manual approval?

#### **Himanshu:**

Because dev serves as a fast feedback environment. Adding manual friction there would slow down the exact iteration speed dev is meant to provide.

The stakes of a bad dev deployment are meaningfully lower than production. Making that added friction unjustified there.

#### **Interviewer:**

Does this kind of differentiated pipeline structure require separate pipeline definitions for each environment or can one pipeline express both behaviors?

#### **Himanshu:**

Most CI systems let one single pipeline definition express different behavior per stage. Using environment specific triggers and gate configuration within that same file.

This keeps the actual build and test logic shared and consistent while only the deployment behavior differs by environment.

#### **Interviewer:**

Have you built a real pipeline with this exact differentiated automatic dev manual production structure?

#### **Himanshu:**

Yes our pipeline automatically deployed every merged change to dev within minutes while production required an explicit approval from our on call engineer before proceeding.

That structure gave developers fast feedback in dev while still preserving a deliberate human checkpoint before anything reached our real production environment.

It struck exactly the right balance between fast iteration where the stakes were low and careful control where they were not.
