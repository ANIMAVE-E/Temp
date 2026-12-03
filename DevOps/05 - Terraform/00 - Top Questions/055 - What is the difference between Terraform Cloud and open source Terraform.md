# What is the difference between Terraform Cloud and open source Terraform

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-cloud-and-open-source-terraform

#### **Interviewer:**

What is the actual difference between Terraform Cloud and open source Terraform?

#### **Himanshu:**

Open source Terraform is the core CLI tool you run yourself against whatever backend you configure.

Terraform Cloud is a hosted platform adding remote execution collaboration features policy enforcement and a managed backend on top of that same core engine.

#### **Interviewer:**

What specific capabilities does Terraform Cloud add that plain open source Terraform on its own does not have?

#### **Himanshu:**

- Remote execution so plan and apply run consistently in a managed environment rather than locally
- A run history giving visibility into every plan and apply across the whole team
- Built in policy enforcement through Sentinel
- Team based access control for who can approve and apply changes

#### **Interviewer:**

Why would a team choose to pay for these additional Terraform Cloud features rather than just running open source Terraform through their own CI pipeline?

#### **Himanshu:**

Because building equivalent centralized run history access control and policy enforcement yourself through raw CI scripting is significant ongoing engineering effort.

Terraform Cloud packages that as a maintained product rather than something your own team needs to build and keep maintaining themselves.

#### **Interviewer:**

Is there ever a good reason to stick with plain open source Terraform through your own CI rather than adopting Terraform Cloud?

#### **Himanshu:**

Yes for smaller teams or projects where the added collaboration and policy features are not needed yet.

Introducing Terraform Cloud adds real operational and sometimes cost overhead that is only worth it once a team's scale justifies those additional capabilities.

#### **Interviewer:**

Have you made the decision either to adopt or to avoid Terraform Cloud for a real team and what drove that choice?

#### **Himanshu:**

Yes for a smaller team of just a few engineers we stuck with plain open source Terraform through our existing CI pipeline since our needs were simple.

As that same organization grew and multiple teams started managing separate infrastructure independently we eventually adopted Terraform Cloud specifically for its centralized policy enforcement and run visibility across those growing number of teams.

The decision tracked with actual organizational scale rather than being made upfront based on features we did not yet need.
