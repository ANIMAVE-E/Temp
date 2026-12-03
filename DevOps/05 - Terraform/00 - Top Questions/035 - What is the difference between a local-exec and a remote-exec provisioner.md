# What is the difference between a local-exec and a remote-exec provisioner

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-local-exec-and-a-remote-exec-provisioner

#### **Interviewer:**

What is the actual difference between a local-exec and a remote-exec provisioner?

#### **Himanshu:**

Local-exec runs a command on the machine running Terraform itself.

Remote-exec runs a command on the newly created resource. Typically over SSH or WinRM.

#### **Interviewer:**

What would be a legitimate use case for local-exec specifically?

#### **Himanshu:**

- Triggering an external notification after a resource is created
- Running a local script that processes an output value
- Something that needs to happen on the machine running Terraform rather than on the created resource itself

#### **Interviewer:**

Why does remote-exec carry more risk of failure than local-exec in practice?

#### **Himanshu:**

Because it depends on network connectivity to the newly created resource being available and stable at exactly the right moment.

A freshly created instance might not be fully booted or reachable yet when remote-exec tries to connect. Causing intermittent failures that have nothing to do with your actual script logic.

#### **Interviewer:**

Does Terraform provide any way to handle that timing issue where a resource is not immediately ready for remote-exec?

#### **Himanshu:**

It has some retry and connection timeout settings but they are not a fully reliable guarantee against every timing related failure.

This is part of why remote-exec is considered even riskier than local-exec. It depends on external readiness that Terraform does not fully control.

#### **Interviewer:**

Have you experienced remote-exec failing due to this kind of timing issue?

#### **Himanshu:**

Yes a newly created instance occasionally was not fully ready for SSH connections by the time remote-exec attempted to connect. Causing an intermittent apply failure.

It was frustrating specifically because it was not consistently reproducible. It worked most of the time but failed unpredictably often enough to be disruptive.

Moving that same setup logic into the machine image itself through cloud init removed that timing dependency entirely and the flaky failures stopped completely.
