# What is the difference between using workspaces versus separate directories per environment

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-using-workspaces-versus-separate-directories-per-environment

#### **Interviewer:**

What is the actual difference between using workspaces versus separate directories per environment?

#### **Himanshu:**

Workspaces share the same configuration code and backend while tracking separate state within that shared backend.

Separate directories are independent. Different code paths different backends if needed and different state entirely.

#### **Interviewer:**

What are the actual practical tradeoffs between these two structural choices?

#### **Himanshu:**

- Workspaces reduce code duplication since everything shares the exact same configuration files
- Separate directories make the current environment visually unambiguous
- Separate directories allow different backend or provider configuration per environment
- Workspaces are quicker to set up initially for similar environments

#### **Interviewer:**

Why would that visual unambiguity of separate directories matter enough to outweigh the convenience of workspaces?

#### **Himanshu:**

Because accidentally applying against the wrong workspace is a easy mistake. Especially under time pressure during an incident.

Separate directories force you to be in the correct location before running any command at all. Removing that entire class of mistake structurally rather than relying on discipline alone.

#### **Interviewer:**

Would you recommend a hybrid approach using both structures for different purposes?

#### **Himanshu:**

Yes. Workspaces for lower stakes ephemeral environments like feature branch previews. Separate directories for anything critical like staging and production.

That hybrid approach captures the convenience of workspaces where the risk is low while keeping the extra safety of separate directories where the stakes justify it.

#### **Interviewer:**

Have you settled on this kind of hybrid approach for a real team's infrastructure?

#### **Himanshu:**

Yes we used workspaces for ephemeral preview environments spun up automatically for each pull request since those were low stakes and short lived.

Staging and production lived in their own separate directories with their own separate backends given how much higher the stakes were for those two environments.

That split let us get the convenience benefit where it mattered without compromising safety where it counted the most.
