# What is a GitHub Actions workflow

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-github-actions-workflow

#### **Interviewer:**

What is a GitHub Actions workflow?

#### **Himanshu:**

An automated process defined in YAML within your repository describing what should happen in response to specific events.

It lives directly in your repository under a dedicated workflows directory. Version controlled alongside your actual project code.

#### **Interviewer:**

What are some concrete events that might trigger a GitHub Actions workflow?

#### **Himanshu:**

- A push to a specific branch
- A pull request being opened or updated
- A scheduled time based trigger similar to a cron job
- A manual trigger initiated by someone directly through the GitHub interface

#### **Interviewer:**

Why does GitHub Actions let a workflow be triggered by so many different kinds of events rather than just code pushes?

#### **Himanshu:**

Because real automation needs extend well beyond just responding to code changes. Scheduled maintenance tasks or manually triggered one off operations are equally common real needs.

That flexibility is exactly what lets GitHub Actions serve as a general purpose automation platform. Not just a narrow CI tool limited purely to code triggered builds.

#### **Interviewer:**

Can a single repository have multiple independent workflows defined at once?

#### **Himanshu:**

Yes a common pattern. Separate workflow files each responding to their own specific trigger and performing their own specific job.

This lets you keep distinct automation concerns cleanly separated rather than trying to cram everything into one single monolithic workflow file.

#### **Interviewer:**

Have you set up multiple independent workflows in a real repository and what did each one handle separately?

#### **Himanshu:**

Yes we maintained a build and test workflow triggered on every push alongside a separate scheduled workflow that ran a nightly dependency vulnerability scan.

Keeping those as separate workflow files meant each one stayed focused on its own specific concern rather than being tangled together in one overly complex combined file.

It also meant a failure in one workflow never blocked or confused the other since they were completely independent from each other.
