# What is the difference between an AMI and a launch template

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-ami-and-a-launch-template

#### **Interviewer:**

What is the difference between an AMI and a launch template?

#### **Himanshu:**

An AMI is a machine image containing the operating system and installed software used to launch an instance.

A launch template bundles that AMI together with instance type networking and other configuration into one reusable definition.

#### **Interviewer:**

Why is bundling all that configuration into a reusable template valuable compared to specifying everything manually each time?

#### **Himanshu:**

- It ensures every instance launched from the template starts with consistent configuration
- Auto Scaling Groups rely on a template to know exactly what to launch during a scaling event
- Reusable templates reduce the chance of a manual configuration mistake during a routine launch

#### **Interviewer:**

How would you keep an AMI up to date as the underlying application or operating system changes over time?

#### **Himanshu:**

Rebuild the AMI through an automated pipeline whenever the base image or application code changes meaningfully.

Automating that rebuild avoids manually patching a stale golden image every time something needs updating.

#### **Interviewer:**

Would you version your launch templates alongside your AMI updates?

#### **Himanshu:**

Yes creating a new launch template version whenever the AMI changes keeps a clear rollback path available.

Versioning both together makes it easy to revert quickly if a new image introduces an unexpected problem.

#### **Interviewer:**

Have you built an automated pipeline that kept AMIs and launch templates in sync as your application evolved?

#### **Himanshu:**

Yes a pipeline rebuilt the AMI on every application release and published a matching new launch template version automatically.

That automation eliminated the previous manual process where images had quietly drifted out of date for months at a time.

It made every new deployment start from a known consistent and current image rather than an aging golden copy.
