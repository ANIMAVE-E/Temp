# What does terraform init actually do under the hood

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-terraform-init-actually-do-under-the-hood

#### **Interviewer:**

What does terraform init do under the hood step by step?

#### **Himanshu:**

It reads your configuration to determine which providers and modules are needed.

It downloads those providers into a local plugin cache and fetches any referenced modules. Then it initializes the configured backend for state access.

#### **Interviewer:**

Where do the actual downloaded provider plugins get stored on disk?

#### **Himanshu:**

- Inside a hidden.terraform directory within your working directory
- Organized by provider name and version to support multiple versions across projects
- This is why deleting.terraform and rerunning init is a common fresh start technique

#### **Interviewer:**

Why does init need to talk to the backend as part of its own initialization process?

#### **Himanshu:**

Because it needs to verify the backend configuration is valid and set up the connection Terraform will use for reading and writing state going forward.

If you are migrating between backends init is also what walks you through that migration process interactively.

#### **Interviewer:**

Does init ever modify your real infrastructure or is it purely a local setup step?

#### **Himanshu:**

It is purely local setup. It never creates updates or destroys any actual infrastructure resource.

The only exception is if you are migrating backends where it may prompt to copy existing state into the new backend location. Still not touching real infrastructure resources themselves.

#### **Interviewer:**

Have you had to troubleshoot a real problem that traced back to something init was not handling correctly?

#### **Himanshu:**

Yes a stale.terraform directory from a previous provider version caused confusing inconsistent behavior even after we updated our version constraints.

Deleting that.terraform directory entirely and rerunning init from a clean slate resolved it immediately since it forced a fresh download matching our current constraints.

That clean reinit trick became our default first troubleshooting step whenever init related behavior looked inconsistent with what the configuration specified.
