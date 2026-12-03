# What is a Runbook in Azure Automation and how does it differ from an Azure DevOps pipeline

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-runbook-in-azure-automation-and-how-does-it-differ-from-an-azure-devops-pipeline

#### **Interviewer:**

What is a Runbook in Azure Automation and how does it differ from an Azure DevOps pipeline?

#### **Himanshu:**

A Runbook is a script executed by Azure Automation typically for operational tasks like resource cleanup or configuration management.

An Azure DevOps pipeline is specifically designed for building testing and deploying application code through a structured CI CD process.

#### **Interviewer:**

Why do these two tools serve distinctly different purposes despite both being able to execute automated scripted actions?

#### **Himanshu:**

- A Runbook is optimized for operational infrastructure tasks running independently of any application code deployment
- A pipeline is optimized for the specific structured workflow of building testing and deploying application code
- That distinction reflects the different problems each tool was specifically designed to solve

#### **Interviewer:**

Could you give an example of a task that clearly belongs as a Runbook rather than a pipeline?

#### **Himanshu:**

A scheduled task cleaning up unused resources across a subscription fits a Runbook well since it has no relationship to code deployment.

Forcing that kind of task into a pipeline would be an awkward fit for a tool designed around the code deployment lifecycle.

#### **Interviewer:**

Would you ever trigger a Runbook from within a pipeline rather than running each tool completely independently?

#### **Himanshu:**

Yes a pipeline might trigger a Runbook as part of a broader deployment process needing some operational automation step included.

That combination lets each tool handle the part of the overall workflow it was specifically designed to handle best.

#### **Interviewer:**

Have you used a Runbook for an operational task that would have been an awkward fit for a standard Azure DevOps pipeline?

#### **Himanshu:**

Yes a scheduled task rotating expired resource tags across a large environment ran naturally as a Runbook with no code deployment involved.

Building that same task as a pipeline would have forced an operational script into a tool designed around a completely different workflow.

That choice reflected understanding the real nature of the task rather than defaulting to whichever tool the team happened to know better.
