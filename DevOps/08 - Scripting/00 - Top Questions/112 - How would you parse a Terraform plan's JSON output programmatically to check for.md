# How would you parse a Terraform plan's JSON output programmatically to check for resource deletions

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-parse-a-terraform-plans-json-output-programmatically-to-check-for-resource-deletions

#### **Interviewer:**

How would you parse a Terraform plan's JSON output programmatically to check for resource deletions?

#### **Himanshu:**

Generating plan output in JSON format then iterating through resource changes checking each action array for delete.

Collecting every resource matching that delete action into a clear list for review before proceeding.

#### **Interviewer:**

Why would you check each resource's action array rather than a single top level action field?

#### **Himanshu:**

- A replace operation contains both a delete and a create action together
- Checking only a single field could miss a delete hiding inside a replace operation
- The full action array gives complete visibility into exactly what Terraform will do

#### **Interviewer:**

Why would that distinction between a plain delete and a replace's hidden delete matter for your check?

#### **Himanshu:**

A replace still destroys and recreates the resource which could mean real downtime or data loss depending on the resource.

Missing that hidden delete inside a replace could let an risky change slip past the check undetected.

#### **Interviewer:**

Would you treat every resource type equally or flag some resource types as more critical than others?

#### **Himanshu:**

Flagging critical resource types like databases more prominently makes sense since their actual deletion risk is far higher.

A stateless resource being replaced carries much lower real risk than a stateful one like a database being destroyed.

#### **Interviewer:**

Have you built this kind of JSON plan parsing check and did it catch a hidden replace based deletion?

#### **Himanshu:**

Yes a check parsing plan JSON caught a replace operation on a database resource that a plain text scan had missed.

That replace would have destroyed and recreated the database losing all its actual data in the process.

Catching it through structured JSON parsing rather than simple text matching prevented that real potential data loss.
