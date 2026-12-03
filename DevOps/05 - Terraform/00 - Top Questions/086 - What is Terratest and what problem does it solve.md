# What is Terratest and what problem does it solve

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-terratest-and-what-problem-does-it-solve

#### **Interviewer:**

What is Terratest and what problem does it solve?

#### **Himanshu:**

A Go testing library specifically built for writing automated tests against real infrastructure created by Terraform.

It solves the problem of verifying infrastructure works correctly. Not just that Terraform's plan looked reasonable on paper.

#### **Interviewer:**

What does a typical Terratest test do step by step?

#### **Himanshu:**

- Run terraform apply against a real disposable test environment
- Make real assertions against the actual deployed infrastructure like checking an HTTP endpoint responds correctly
- Run terraform destroy afterward to clean up regardless of whether the test passed or failed

#### **Interviewer:**

Why does Terratest apply real infrastructure rather than just testing the configuration statically?

#### **Himanshu:**

Because some bugs only surface once real infrastructure exists and behaves in the real world.

A load balancer routing rule might look correct in a plan but only prove itself correct once real traffic can reach the intended backend through it.

#### **Interviewer:**

Is there a real cost consideration to running this kind of test that creates and destroys real infrastructure?

#### **Himanshu:**

Yes each test run costs real money since it creates actual cloud resources even if only briefly.

Teams typically run these tests selectively rather than on every single commit. Balancing test coverage against the real cost of running them frequently.

#### **Interviewer:**

Have you used Terratest for a real module and what bug did it catch that a plan review alone would have missed?

#### **Himanshu:**

Yes a Terratest suite for our load balancer module verified real HTTP traffic reached the correct backend after deployment.

It caught a misconfigured health check that would have silently caused the load balancer to never mark any backend as healthy. Something plan output alone gave absolutely no indication of.

That real world verification justified the extra cost and complexity of running actual infrastructure tests for a module that critical to our production traffic.
