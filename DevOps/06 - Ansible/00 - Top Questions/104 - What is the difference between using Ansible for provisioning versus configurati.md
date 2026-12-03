# What is the difference between using Ansible for provisioning versus configuration

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-using-ansible-for-provisioning-versus-configuration

#### **Interviewer:**

What is the actual difference between using Ansible for provisioning versus for configuration?

#### **Himanshu:**

Provisioning means creating the underlying infrastructure resource itself. A virtual machine or a cloud resource.

Configuration means setting up software and settings on a resource that already exists. Ansible can do both though it is more commonly used purely for the configuration side.

#### **Interviewer:**

Why does Ansible more commonly get used just for configuration rather than for provisioning as well?

#### **Himanshu:**

- Terraform is more purpose built and widely adopted specifically for provisioning
- Ansible's cloud modules for provisioning exist but are less commonly the primary tool teams choose for that job
- Most teams pair Terraform for provisioning with Ansible for configuration rather than using Ansible alone for both

#### **Interviewer:**

Is there ever a good reason to use Ansible for provisioning rather than pairing it with a dedicated tool like Terraform?

#### **Himanshu:**

For a small or simple environment using Ansible's own cloud modules for provisioning can avoid needing to adopt an entirely separate additional tool.

For anything larger or more complex Terraform's more mature state tracking and planning capabilities usually make it the better dedicated choice for that specific job.

#### **Interviewer:**

Would you recommend a team already comfortable with Ansible skip Terraform entirely and just use Ansible for provisioning too?

#### **Himanshu:**

Generally not for anything beyond small simple needs. Terraform's dedicated state management and planning capabilities provide real value that Ansible's provisioning modules were never specifically designed to match.

Using each tool for what it is best suited for tends to produce a more maintainable overall setup than trying to force one tool to cover both concerns equally well.

#### **Interviewer:**

Have you seen a real team try to use Ansible alone for both provisioning and configuration and run into limitations because of it?

#### **Himanshu:**

Yes a team initially provisioned their infrastructure entirely through Ansible cloud modules without any proper state tracking equivalent to what Terraform provides.

They struggled to reliably track what infrastructure existed and ran into real duplicate resource creation issues that a proper state backed tool would have prevented.

Migrating their provisioning to Terraform while keeping Ansible for configuration resolved those issues completely and gave them the reliable state tracking they had been missing the whole time.
