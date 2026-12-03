# What is an Instance Template and how does it relate to a Managed Instance Group

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-an-instance-template-and-how-does-it-relate-to-a-managed-instance-group

#### **Interviewer:**

What is an Instance Template and how does it relate to a Managed Instance Group?

#### **Himanshu:**

An Instance Template defines the configuration for creating new VM instances including machine type image and network settings.

A Managed Instance Group uses that template to create and maintain a fleet of identical instances automatically based on defined rules.

#### **Interviewer:**

Why does separating the template definition from the group managing actual instances matter for how deployments and scaling work?

#### **Himanshu:**

- A template is a static blueprint while the group provides ongoing active management of how many instances should exist
- Separating them lets the same template be reused across different groups with different scaling needs
- That separation mirrors a common pattern of defining configuration separately from the process that enforces it

#### **Interviewer:**

What would happen to a running instance if it crashed and there was no Managed Instance Group watching it based on its template?

#### **Himanshu:**

The instance would simply stop running with nothing automatically detecting or replacing it unless something else was watching.

A Managed Instance Group specifically exists to detect that kind of failure and launch a replacement instance automatically.

#### **Interviewer:**

Would you ever use an Instance Template directly to launch a single VM without wrapping it in a Managed Instance Group?

#### **Himanshu:**

Yes for one off instances that do not need the ongoing management a group provides launching directly from a template is reasonable.

A group makes sense specifically for workloads needing to maintain a steady desired running state over time.

#### **Interviewer:**

Have you configured a Managed Instance Group that automatically replaced a failed instance and kept an application running without manual intervention?

#### **Himanshu:**

Yes an instance crashed due to an unexpected memory issue and the group automatically launched a replacement within moments.

Without that group managing the template someone would have needed to manually notice and restart the failed instance.

It was a clear demonstration of why the group layer matters beyond simply having a correct template in place.
