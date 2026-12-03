# What is terraform state mv used for

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-terraform-state-mv-used-for

#### **Interviewer:**

What is terraform state mv used for?

#### **Himanshu:**

Renaming or moving a resource within state without destroying and recreating the actual real resource.

It updates state's own record of the resource address while leaving the underlying real infrastructure completely untouched.

#### **Interviewer:**

What would happen if you just renamed a resource in your configuration code without using state mv?

#### **Himanshu:**

- Terraform would see the old address as no longer present in configuration
- It would see the new address as a brand new resource
- The plan would show a destroy of the old and a create of the new even though logically it is the same resource

#### **Interviewer:**

Why would that destroy and recreate outcome be a serious problem for some kinds of resources?

#### **Himanshu:**

For anything holding real data or that cannot tolerate downtime that destroy and recreate could mean real data loss or a real outage.

State mv avoids that entirely by simply updating the address Terraform associates with the exact same still existing resource.

#### **Interviewer:**

Does state mv require you to also update your configuration code separately or does it handle that automatically?

#### **Himanshu:**

You still need to rename the resource block in your configuration code to match. State mv only updates the state side of that mapping.

If you only run state mv without also updating configuration the next plan would immediately show a mismatch again since the two would no longer agree.

#### **Interviewer:**

Have you used state mv to safely rename a resource in a real production configuration?

#### **Himanshu:**

Yes we needed to rename a database resource to better reflect a naming convention change without wanting to recreate that database.

Using state mv alongside updating the configuration's resource name kept the exact same underlying database intact with zero downtime and zero data loss throughout the entire rename.

Skipping that step and letting Terraform destroy and recreate it instead would have meant losing real production data. Something we obviously could not risk.
