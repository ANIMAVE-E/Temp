# Drift Detection

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-drift-detection

Charvi was an SRE at a lending startup in Chennai. The whole platform ran from 38 CloudFormation stacks, and every template sat in Git with reviews on each pull request. The team was proud of it. If anyone asked how the database was configured, the answer was always the same: read the template.

Then a data cleanup job with a bad filter ran on a Monday night and quietly wrote wrong repayment schedules for about 2,300 loans. Nobody noticed until Thursday. The fix looked easy: restore the database to Monday evening. The template clearly said `BackupRetentionPeriod: 7`. But the restore window in the RDS console only went back one day. Months earlier someone had lowered retention to 1 day by hand to save about ₹4,000 a month on backup storage, and never touched the template. The team spent four days rebuilding records from application logs. The template had been telling a comforting story that was no longer true. That gap between template and reality is **drift**, and CloudFormation can find it for you.

![Map of this topic. A black header node, Drift Detection, points to a dashed group of six parts. What drift is, template versus reality. Fixing drift, revert, accept or re add. How detection works, property by property. Blind spots, what it cannot see. Running it, the CLI and reading results. And interview questions, what they really ask.](../images/aws-drift-detection/1796033936059-150261486.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Drift Actually Is

> 💡 **In one line**
> 
> Drift is any difference between the configuration CloudFormation expects from your stack template and the actual configuration of the live resources, and drift detection is the CloudFormation feature that finds and reports those differences.

CloudFormation records what it created and with which properties. It does not watch the resources afterwards. If someone changes a resource through the console, the CLI, an SDK script or another tool, CloudFormation does not know until you ask it to check.

- **Incident fixes:** an on call engineer raises a Lambda timeout or opens a port at 2 AM and forgets to update the template.
- **Cost cutting:** someone lowers backup retention or shrinks an instance directly in the console, like the change that hurt Charvi's team.
- **Other tools:** a script or a second infrastructure as code tool edits the same resource.
- **Deletion:** a resource is deleted by hand, so the stack still lists it but it no longer exists.

Drift is dangerous in two ways. The template stops being a reliable record, as Charvi found out. And a later stack update can behave unexpectedly, or fail, because CloudFormation starts from values that are no longer true.

---

## 2. How Drift Detection Works

![How drift detection works, in two rows. Top row from left to right: the stack template, holding the expected values. Then detect-stack-drift, which reads the live configuration. Then a yellow node, compare property by property. An arrow goes down to the second row: each resource gets a status of IN_SYNC, MODIFIED or DELETED. Then a black node, the whole stack, IN_SYNC or DRIFTED.](../images/aws-drift-detection/1796033937355-621805937.png)

*CloudFormation compares the expected properties with what the AWS APIs return right now.*

When you start detection, CloudFormation calls the describe APIs for each supported resource in the stack and compares the result with the properties it expects from the template and parameters. Each resource gets a status, and the stack gets an overall status.

| Status | Applies to | Meaning |
|---|---|---|
| IN_SYNC | Resource or stack | Live configuration matches the template |
| MODIFIED | Resource | At least one property differs from the expected value |
| DELETED | Resource | The resource no longer exists |
| NOT_CHECKED | Resource or stack | The resource type does not support drift detection, or it was never checked |
| DRIFTED | Stack | At least one resource is MODIFIED or DELETED |

Drift detection itself has no extra charge. It only reads configuration and never changes a resource.

---

## 3. Running Detection From the CLI

This is the template for Charvi's `lending-db` stack. It passes `cfn-lint`.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Lending database and its CPU alarm

Resources:
  LendingDb:
    Type: AWS::RDS::DBInstance
    DeletionPolicy: Snapshot
    UpdateReplacePolicy: Snapshot
    Properties:
      DBInstanceIdentifier: lending-db
      Engine: postgres
      DBInstanceClass: db.r6g.large
      AllocatedStorage: "200"
      StorageType: gp3
      MasterUsername: lending_admin
      ManageMasterUserPassword: true
      MultiAZ: true
      BackupRetentionPeriod: 7

  DbHighCpuAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: lending-db-high-cpu
      Namespace: AWS/RDS
      MetricName: CPUUtilization
      Dimensions:
        - Name: DBInstanceIdentifier
          Value: !Ref LendingDb
      Statistic: Average
      Period: 300
      EvaluationPeriods: 3
      Threshold: 80
      ComparisonOperator: GreaterThanThreshold
```

*lending-db.yaml*

Detection runs asynchronously. You start it, get an ID back, then check that ID.

```bash
aws cloudformation detect-stack-drift --stack-name lending-db
```

```plaintext
{
    "StackDriftDetectionId": "6f0c2b9e-4a1d-4e3b-9c8f-2d7a5b1e0c34"
}
```

```bash
aws cloudformation describe-stack-drift-detection-status \
  --stack-drift-detection-id 6f0c2b9e-4a1d-4e3b-9c8f-2d7a5b1e0c34
```

*Run it again until `DetectionStatus` is no longer DETECTION_IN_PROGRESS. A stack of a few resources usually finishes in under a minute.*

In Charvi's account in `ap-south-1` the finished result looked like this:

```plaintext
{
    "StackId": "arn:aws:cloudformation:ap-south-1:123456789012:stack/lending-db/0a7e4c10-2b3d-11f0-8c9a-06f1e2d3c4b5",
    "StackDriftDetectionId": "6f0c2b9e-4a1d-4e3b-9c8f-2d7a5b1e0c34",
    "StackDriftStatus": "DRIFTED",
    "DetectionStatus": "DETECTION_COMPLETE",
    "DriftedStackResourceCount": 2,
    "Timestamp": "2026-11-19T04:12:09.512000+00:00"
}
```

`DetectionStatus` tells you whether the check finished. `DETECTION_FAILED` means some resources could not be checked, but the results for the others are still useful. In the console the same thing is under **Stack actions**, then **Detect drift**.

---

## 4. Reading the Results

The stack status only says something is wrong. To see what, list the resource drifts, filtered to the interesting ones.

```bash
aws cloudformation describe-stack-resource-drifts \
  --stack-name lending-db \
  --stack-resource-drift-status-filters MODIFIED DELETED \
  --query 'StackResourceDrifts[].{Id:LogicalResourceId,Status:StackResourceDriftStatus,Diff:PropertyDifferences}'
```

```plaintext
[
    {
        "Id": "LendingDb",
        "Status": "MODIFIED",
        "Diff": [
            {
                "PropertyPath": "/BackupRetentionPeriod",
                "ExpectedValue": "7",
                "ActualValue": "1",
                "DifferenceType": "NOT_EQUAL"
            }
        ]
    },
    {
        "Id": "DbHighCpuAlarm",
        "Status": "DELETED",
        "Diff": null
    }
]
```

- **PropertyPath:** which property changed, written as a path so nested properties are clear.
- **ExpectedValue and ActualValue:** what the template says and what AWS reports right now.
- **DifferenceType:** `NOT_EQUAL` for a changed value, `ADD` for something added that the template never had, `REMOVE` for something taken away.

There was the cause of the four lost days: expected 7, actual 1. There was also a surprise. The CPU alarm for the database had been deleted, so nobody would have been paged if the database ran hot. To check just one resource quickly, use `detect-stack-resource-drift` with `--logical-resource-id`.

---

## 5. What Drift Detection Cannot See

Drift detection is powerful but narrow. Knowing its blind spots keeps you from trusting an IN_SYNC result too much.

- **Only properties you set:** CloudFormation checks property values set in the template or through parameters. A property left at its default is not checked, even if someone changes it later.
- **Only supported types:** most common resource types support drift detection, but not all. Unsupported ones show NOT_CHECKED.
- **Only resources in the stack:** a security group rule or an extra bucket created outside the stack is invisible, because the stack does not know it exists.
- **Only when you ask:** detection is a point in time check, not a live watch.

| Tool | How it finds drift | Fixes it for you |
|---|---|---|
| CloudFormation drift detection | Compares stack templates with live resources | No, it only reports |
| AWS Config rule cloudformation-stack-drift-detection-check | Runs drift detection and marks drifted stacks noncompliant | No, but it can trigger remediation |
| terraform plan -refresh-only | Compares Terraform state with live resources | Only if you then apply |
| StackSets drift detection | Checks every stack instance across accounts and regions | No, it only reports |

> **Note**
> 
> Because defaults are not checked, setting important properties explicitly in the template, such as backup retention, deletion protection and encryption, also makes them visible to drift detection.

---

## 6. Fixing Drift

Drift detection never changes anything. You decide, for each drifted resource, which side is right: the template or reality.

![How to fix drift. A black node at the top, drift found, decide which side wins, leads to three options side by side. Revert reality, match the template, in white. Accept the change, update the template, in yellow. Resource deleted, remove it from the template and then re add it, in white. All three lead down to a black node: detect again and expect IN_SYNC.](../images/aws-drift-detection/1796033939038-455813861.png)

*Every fix ends the same way: run detection again and confirm IN_SYNC.*

#### Revert reality to match the template

If the template is right, change the resource back. Running `update-stack` with the same template does not do it, because CloudFormation sees no template change and reports that there are no updates to perform.

```bash
aws rds modify-db-instance \
  --db-instance-identifier lending-db \
  --backup-retention-period 7 \
  --apply-immediately
```

*Charvi's fix: put backup retention back to 7 days, matching the template.*

#### Accept the change into the template

If the manual change was correct, for example a bigger timeout that fixed a real problem, edit the template to the new value, review it, and deploy. CloudFormation sees a template change and the stack is back in step.

#### Deal with deleted resources

For a resource deleted by hand, the simplest path is usually to remove it from the template and deploy, then add it back and deploy again so CloudFormation creates a fresh one. For data stores that still exist but left the stack, resource import is the safer route.

> 💡 **Drift is a process problem**
> 
> Every drifted resource is a change that skipped review. Fixing the value is the easy part. The lasting fix is making the template the only path for changes, and making emergency console changes come back into Git within a day.

---

## 7. Charvi's Weekly Drift Check, Done Properly

Checking 38 stacks by hand was not going to happen every week, so Charvi wrote a small script. It needs bash 4 or later, so it runs in AWS CloudShell or on a Linux runner, not on the default macOS bash.

```bash
#!/usr/bin/env bash
set -euo pipefail

region="ap-south-1"
mapfile -t stacks < <(aws cloudformation list-stacks \
  --region "$region" \
  --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE UPDATE_ROLLBACK_COMPLETE \
  --query 'StackSummaries[].StackName' --output text | tr '\t' '\n')

for stack in "${stacks[@]}"; do
  id=$(aws cloudformation detect-stack-drift --region "$region" \
    --stack-name "$stack" --query StackDriftDetectionId --output text)
  status="DETECTION_IN_PROGRESS"
  while [ "$status" = "DETECTION_IN_PROGRESS" ]; do
    sleep 5
    status=$(aws cloudformation describe-stack-drift-detection-status \
      --region "$region" --stack-drift-detection-id "$id" \
      --query DetectionStatus --output text)
  done
  drift=$(aws cloudformation describe-stack-drift-detection-status \
    --region "$region" --stack-drift-detection-id "$id" \
    --query StackDriftStatus --output text)
  printf '%-24s %-20s %s\n' "$stack" "$status" "$drift"
done
```

*drift-check.sh. It passes shellcheck. It starts detection on every stack that can be checked and prints one line per stack.*

The first run in CloudShell took about 12 minutes. Trimmed output:

```plaintext
lending-network          DETECTION_COMPLETE   IN_SYNC
lending-db               DETECTION_COMPLETE   DRIFTED
lending-api              DETECTION_COMPLETE   DRIFTED
lending-queues           DETECTION_COMPLETE   IN_SYNC
lending-monitoring       DETECTION_COMPLETE   DRIFTED
```

1. **Baseline:** run the script once; it found 11 drifted resources across 5 stacks.
2. **Triage each one:** decide revert, accept or re add, and record the decision in the pull request.
3. **Make defaults explicit:** set backup retention, deletion protection and encryption in every template so drift detection can see them.
4. **Automate:** enable the AWS Config managed rule `cloudformation-stack-drift-detection-check` so drifted stacks show up as noncompliant without anyone running a script.
5. **Alert:** send noncompliant results to the team channel through EventBridge and SNS.
6. **Lock it down:** remove console write access to production for everyday roles, leaving a break glass role for emergencies.

Two months later the same kind of bad cleanup job hit a test table. The point in time restore went back the full seven days, and the fix took 40 minutes instead of four days.

---

## 8. Common Myths

**✅ Pros**

- Reality: drift detection only reports; you choose how to fix each difference.
- Reality: IN_SYNC covers only properties set in the template, for supported resource types.
- Reality: an update with an unchanged template does not overwrite manual changes.
- Reality: detection is a point in time check, so schedule it or use AWS Config.

**❌ Cons**

- Myth: drift detection automatically puts resources back the way the template says.
- Myth: IN_SYNC proves nobody changed anything at all.
- Myth: redeploying the same template wipes out any manual changes.
- Myth: CloudFormation watches resources all the time and alerts on changes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the template as the truth | Restores and audits rely on values that changed long ago | Run drift detection on a schedule |
| Leaving key properties at defaults | Changes to them are never reported | Set important properties explicitly |
| Redeploying to fix drift | No updates to perform; reality stays wrong | Revert the resource or change the template |
| Reading only the stack status | You miss which property changed | List resource drifts with MODIFIED and DELETED filters |
| Fixing drift without asking why | The same manual change happens again | Find who changed it and close that path |

---

## 10. Interview Questions on This Topic

Drift questions are popular because they reveal whether a candidate has run infrastructure as code in real production.

| Question | What a strong answer includes |
|---|---|
| What is drift in CloudFormation? | A difference between template expectations and live resources, caused by changes outside CloudFormation |
| How do you detect it? | detect-stack-drift, then the detection status, then resource drifts with property differences |
| Does detection fix drift? | No; revert the resource, accept it into the template, or remove and re add |
| What can drift detection miss? | Default valued properties, unsupported types, resources outside the stack |
| How do you prevent drift? | Least privilege console access, all changes through pipelines, AWS Config rule and alerts |

#### A weak answer and a strong one

> Drift is when resources change, and you can detect it in the CloudFormation console.

> Drift is when live resources no longer match what the stack template expects, usually from console fixes. I run detect-stack-drift and read the property differences, for example BackupRetentionPeriod expected 7 and actual 1. Detection only reports, so I either revert the resource or update the template, since redeploying the same template changes nothing. It only checks explicitly set properties, so we set key ones in every template, and the AWS Config drift rule flags stacks automatically.

The strong answer shows the full loop: detect, read, fix, prevent, plus the blind spot that catches most people out.

---

## 11. Try This Today

This is free on a free tier account, because an idle SQS queue costs nothing.

- **Create a stack:** with one `AWS::SQS::Queue` and set `VisibilityTimeout: 30` explicitly.
- **Cause drift:** in the SQS console, edit the queue and change the visibility timeout to 90 seconds.
- **Detect it:** run `detect-stack-drift`, wait for completion, then `describe-stack-resource-drifts` and find `/VisibilityTimeout` with expected 30 and actual 90.
- **Prove a blind spot:** change `MessageRetentionPeriod`, which the template does not set, and confirm detection does not report it.
- **Fix and clean up:** set the timeout back to 30, detect again to see IN_SYNC, then delete the stack.

---

## 12. Key Takeaways

- Drift is the gap between what a stack template expects and how the live resources are really configured.
- detect-stack-drift runs asynchronously; read the status, then the resource drifts and their property differences.
- Drift detection only reports. Revert the resource, accept the change into the template, or remove and re add deleted resources.
- It checks only explicitly set properties on supported types inside the stack, so set important properties explicitly.
- Schedule checks or use the AWS Config drift rule, and close the paths that let changes skip review.
- Next up is **CodeCommit**, which covers AWS's managed Git repositories, a home for templates like these and the reviews around them.
