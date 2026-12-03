# What is the .terraform directory used for

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-terraform-directory-used-for

#### **Interviewer:**

What is the.terraform directory used for?

#### **Himanshu:**

A local working directory created by terraform init to hold downloaded providers and module references.

It is local scaffolding. Not something meant to be committed to version control or shared between machines.

#### **Interviewer:**

What are the actual contents you would typically find inside a.terraform directory?

#### **Himanshu:**

- A providers subdirectory holding the actual downloaded provider plugin binaries
- A modules subdirectory or reference for any downloaded remote modules
- Backend configuration metadata used to connect to your configured state backend

#### **Interviewer:**

Why is it considered bad practice to commit the.terraform directory to git?

#### **Himanshu:**

Because it is regenerable local scaffolding that init recreates automatically and can be large depending on how many providers are involved.

Committing it would bloat your repository unnecessarily and could even introduce inconsistency if different machines end up with different cached versions inside it.

#### **Interviewer:**

Is there ever a legitimate reason to delete the.terraform directory manually rather than leaving it alone?

#### **Himanshu:**

Yes when troubleshooting inconsistent provider or module behavior that a normal rerun of init does not seem to fix cleanly.

Deleting it entirely and rerunning init forces a completely fresh download rather than relying on whatever cached state might already be sitting there.

#### **Interviewer:**

Have you had to explain to a newer engineer why the.terraform directory should never be committed?

#### **Himanshu:**

Yes someone accidentally committed it during their first Terraform project setup before we had a proper gitignore in place.

Explaining that it was regenerable local scaffolding rather than configuration helped them understand why removing it from version control and adding it to gitignore was the correct fix.

It became a standard part of our onboarding checklist to add that gitignore entry before anyone even ran their first terraform init on a new project.
