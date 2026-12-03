# What is the difference between a resource's id and its Terraform resource address

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-resources-id-and-its-terraform-resource-address

#### **Interviewer:**

What is the actual difference between a resource's id and its Terraform resource address?

#### **Himanshu:**

A resource's id is the identifier assigned by the actual provider platform. Something like an AWS instance ID.

A Terraform resource address is how Terraform itself refers to that resource within your configuration. Resource type plus its local name.

#### **Interviewer:**

Can you give a concrete example showing both of these side by side for the same actual resource?

#### **Himanshu:**

- The Terraform resource address might look like aws_instance.web
- The actual real world id for that same resource might be something like i-0abc123def456
- The address is what you use inside Terraform configuration and commands

#### **Interviewer:**

Why does Terraform need both of these separate identifiers rather than just using the platform's own id everywhere?

#### **Himanshu:**

Because the resource address needs to be meaningful and stable within your configuration regardless of what the underlying platform's own id happens to be.

The platform id can even change in some edge cases like a resource being recreated. The Terraform address in your configuration stays the same reference point regardless.

#### **Interviewer:**

When would you need to reference a resource by its Terraform address in a real command?

#### **Himanshu:**

Commands like terraform state show or terraform import require the resource address to identify exactly which resource block you are targeting.

The platform id is what you supply alongside that address specifically for import to know which real world resource to link to that address.

#### **Interviewer:**

Have you had to use both of these identifiers together in a real operational task?

#### **Himanshu:**

Yes running terraform import required both the resource address from our configuration and the actual real world id of the existing resource we wanted to bring under management.

Getting the platform id wrong would have linked our configuration to the wrong actual resource entirely which reinforced how carefully that specific value needs to be verified before running an import.

Double checking that real world id against the actual cloud console before running import became a standard verification step for us after a near miss on an early import attempt.
