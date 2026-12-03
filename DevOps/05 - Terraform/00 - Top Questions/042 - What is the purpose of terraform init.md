# What is the purpose of terraform init

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-purpose-of-terraform-init

#### **Interviewer:**

What is the actual purpose of terraform init?

#### **Himanshu:**

Preparing a working directory for Terraform to use. Downloading providers configuring the backend and setting up module references.

It is the first command you need to run before any plan or apply can work in a fresh directory.

#### **Interviewer:**

What specific things does terraform init download and configure during that preparation step?

#### **Himanshu:**

- Provider plugins matching the versions specified or constrained in your configuration
- Any referenced modules including ones from a remote source like the Terraform Registry
- Backend configuration establishing where state will be read from and written to

#### **Interviewer:**

Why would you need to run terraform init again after already running it once in the same directory?

#### **Himanshu:**

Whenever you change your backend configuration provider version constraints or add a new module reference.

Terraform needs to re download or reconfigure things whenever those underlying dependencies change. Not just the very first time you set up the directory.

#### **Interviewer:**

What would happen if you skipped running init and tried to run plan directly in a brand new directory?

#### **Himanshu:**

It would fail immediately since the required provider plugins would not be present at all.

Terraform cannot function without those provider plugins already downloaded and available locally. Init is what makes that happen.

#### **Interviewer:**

Have you run into a real issue caused by forgetting to rerun init after changing something that required it?

#### **Himanshu:**

Yes after updating a provider version constraint in our configuration a teammate ran plan directly without rerunning init first.

It failed with a confusing provider version mismatch error until we realized init simply had not been rerun to pick up the new constraint.

After that we added an automatic init step at the very start of our CI pipeline specifically to avoid this exact class of easily overlooked mistake.
