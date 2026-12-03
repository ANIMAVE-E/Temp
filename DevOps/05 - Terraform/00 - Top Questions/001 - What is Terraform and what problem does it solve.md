# What is Terraform and what problem does it solve

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-terraform-and-what-problem-does-it-solve

#### **Interviewer:**

What is Terraform and what problem does it solve?

#### **Himanshu:**

An infrastructure as code tool that lets you define cloud and on premises resources in configuration files.

It solves the problem of manually clicking through consoles or running one off scripts to create infrastructure that nobody can reliably reproduce later.

#### **Interviewer:**

What does that manual console based approach break down on as infrastructure grows?

#### **Himanshu:**

- No durable record of exactly what was created or why
- No easy way to reproduce the same environment twice
- Changes made by one person are invisible to the rest of the team
- Auditing who changed what becomes difficult

#### **Interviewer:**

How does Terraform know what changes to make when you update your configuration?

#### **Himanshu:**

It compares your configuration against a state file recording what it believes currently exists.

From that comparison it computes exactly which resources need to be created updated or destroyed to match your new desired configuration.

#### **Interviewer:**

Is Terraform tied to any single cloud provider or does it work more broadly than that?

#### **Himanshu:**

It works broadly through a provider plugin system supporting AWS Azure GCP and hundreds of other providers including on premises systems.

That same declarative workflow applies regardless of which provider you are targeting.

#### **Interviewer:**

Have you adopted Terraform to replace a manual infrastructure process and what changed for your team?

#### **Himanshu:**

Yes our infrastructure used to be created by hand through the cloud console with no consistent record of what existed or why.

Moving it into Terraform gave us a reviewable git history of every infrastructure change and let us confidently recreate an entire environment from scratch when we needed a new staging environment.

That reproducibility alone was worth the migration effort even before counting the review and audit benefits it brought along with it.
