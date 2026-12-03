# What is a Terraform resource

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-resource

#### **Interviewer:**

What is a Terraform resource?

#### **Himanshu:**

The basic building block describing one piece of infrastructure you want Terraform to manage. A virtual machine a database an S3 bucket and so on.

Each resource block declares its type a local name and the configuration arguments defining exactly how it should be created.

#### **Interviewer:**

What does Terraform do with a resource block once you run apply?

#### **Himanshu:**

It calls the matching provider to create that resource through the underlying platform's API.

It then records the resulting real world details in state so future runs know that resource already exists and can compare against it.

#### **Interviewer:**

What happens if you change a resource block's configuration and run apply again?

#### **Himanshu:**

- Terraform compares the new configuration against what state says currently exists
- For most changes it updates the existing resource in place
- For certain changes the provider requires destroying and recreating the resource instead

#### **Interviewer:**

Why would some changes force a full destroy and recreate rather than a simple in place update?

#### **Himanshu:**

Because some attributes on certain resource types are immutable once created according to the underlying platform's own API.

The provider itself defines which attributes require replacement. Terraform is just following that constraint rather than choosing it arbitrarily.

#### **Interviewer:**

Have you been surprised by a resource getting destroyed and recreated when you expected a simple update?

#### **Himanshu:**

Yes changing the availability zone on a resource that did not support in place modification for that specific attribute triggered a full replacement.

Terraform plan clearly showed it as a destroy and recreate before we applied it which let us catch and reconsider that change before it caused any real disruption.

That is honestly the biggest reason to always read terraform plan output carefully rather than blindly trusting that any change will be a safe in place update.
