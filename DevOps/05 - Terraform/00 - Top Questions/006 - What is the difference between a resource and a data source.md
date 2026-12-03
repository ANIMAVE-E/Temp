# What is the difference between a resource and a data source

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-resource-and-a-data-source

#### **Interviewer:**

What is the actual difference between a resource and a data source in Terraform?

#### **Himanshu:**

A resource is something Terraform creates and manages the lifecycle of.

A data source only reads existing information. It does not create or manage anything on its own.

#### **Interviewer:**

What would be a concrete real world example of when you would reach for a data source instead of a resource?

#### **Himanshu:**

- Looking up an existing VPC's ID that was created outside of this specific Terraform configuration
- Fetching the latest AMI ID published by a cloud provider
- Reading an existing Secret from a secrets manager to use as an input elsewhere

#### **Interviewer:**

Does Terraform track a data source in state the same way it tracks a resource?

#### **Himanshu:**

It does record the data source's queried value in state but it never attempts to create update or destroy anything based on it.

A data source is purely informational input to your configuration. Not something Terraform considers itself responsible for managing.

#### **Interviewer:**

Why would using a data source instead of hardcoding a value matter for a real configuration?

#### **Himanshu:**

Because a hardcoded value can silently go stale while a data source stays current by querying the actual live state at every plan and apply.

Something like an AMI ID data source ensures you always get the latest published image rather than one baked in at the time the configuration was originally written.

#### **Interviewer:**

Have you used a data source to avoid a real hardcoded value problem?

#### **Himanshu:**

Yes we used to hardcode a specific AMI ID directly in our configuration which quietly went stale every time a new patched image was published.

Switching to a data source that always fetched the latest AMI matching our criteria meant new instances automatically picked up the newest patched image without anyone needing to update the configuration manually.

It removed an entire category of forgotten manual updates that had previously been a recurring source of outdated instances in our environment.
