# StackSets

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-stacksets

Dev was a cloud engineer at a fintech in Mumbai that ran 14 AWS accounts: separate accounts for payments, lending, data, shared services, and a sandbox for each squad. In October the company hired an external firm for a security audit. The auditors asked for one thing to start with: a read only `SecurityAuditRole` in every account, trusted only by the central security account.

Dev did it the way the team had always done it. Sign in to an account, open CloudFormation, upload the template, fill in the parameter, wait, switch role to the next account, repeat. It took most of two days. The following week the auditors reported that two accounts had no role at all, one had a typo in the trusted account ID, and a brand new data science account created after Dev finished had nothing. One template, fourteen manual deployments, four problems. That is the exact gap StackSets were built to close.

![Map of this topic. A black header node, StackSets, points to a dashed group of six parts. What a StackSet is, one template for many accounts. Rollout controls, concurrency and tolerance. Permission models, self managed or service managed. Dev's audit fix, 14 accounts in one operation. Creating one, with the CLI, a template and targets. And interview questions, what they really ask.](../images/aws-stacksets/1796023387801-728549870.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a StackSet Actually Is

> 💡 **In one line**
> 
> A CloudFormation StackSet takes one template and deploys it as ordinary stacks into many AWS accounts and Regions in a single operation, and keeps all of those stacks in step when you update or delete it.

You already know a CloudFormation **stack**: one template deployed into one account and one Region. A StackSet adds a layer above that. You create the StackSet once in an **administrator account**, then tell it which accounts and Regions to target. For every account and Region pair, CloudFormation creates a **stack instance**, which is a reference to a real stack in that target.

| Term | What it means | In Dev's case |
|---|---|---|
| StackSet | The template, parameters and settings, stored in the admin account | baseline-audit-role |
| Stack instance | One account and Region pair the StackSet deploys to | Payments account in ap-south-1 |
| Stack | The real CloudFormation stack inside the target account | StackSet-baseline-audit-role-1f2e3d4c |
| Operation | One create, update or delete run across many instances | Create 14 instances |
| Deployment target | A list of account IDs or Organizations OU IDs | The Workloads OU |

Stacks created by a StackSet have names that start with `StackSet-` followed by the StackSet name and a unique suffix. If someone updates one of them directly inside the target account, it drifts from the StackSet, so treat them as read only and change them through the StackSet.

---

## 2. The Two Permission Models

CloudFormation needs permission to create stacks inside accounts it does not live in. There are two ways to give it that permission, and the choice is made when you create the StackSet.

|  | Self managed | Service managed |
|---|---|---|
| Who sets up the IAM roles | You do, in every account | AWS does it through Organizations |
| Roles involved | AWSCloudFormationStackSetAdministrationRole in admin, AWSCloudFormationStackSetExecutionRole in each target | Service linked roles created for you |
| How you target | A list of account IDs | Organizations OU IDs, or accounts within them |
| New accounts | You must add them by hand | Automatic deployment when an account joins the OU |
| Needs AWS Organizations | No | Yes, with trusted access turned on |
| Typical use | Accounts outside your organization, or no Organizations | Company wide baselines |

Dev's company already used AWS Organizations, so service managed was the clear choice. Two one time setup steps are needed, both run from the management account.

```bash
aws cloudformation activate-organizations-access

aws organizations register-delegated-administrator \
  --account-id 222233334444 \
  --service-principal member.org.stacksets.cloudformation.amazonaws.com
```

*The first command turns on trusted access between CloudFormation StackSets and Organizations. The second lets the shared services account manage StackSets, so day to day work never happens in the management account.*

> **Note**
> 
> A service managed StackSet never deploys stack instances into the management account itself, even if that account sits in a targeted OU. If the management account also needs the resource, deploy a normal stack there.

---

## 3. How the Pieces Connect

With service managed permissions, the StackSet points at an OU, not a fixed list of accounts. Organizations tells CloudFormation which accounts are in that OU at any moment.

![Architecture of a service managed StackSet, top to bottom. A black node, the delegated admin account, holds the StackSet. It points to a yellow StackSet node, the template plus parameters. That points to an Organizations OU node, the Workloads OU. The OU fans out to three accounts side by side: the payments account with a stack instance, the lending account with a stack instance, and a yellow new account that was auto deployed.](../images/aws-stacksets/1796023388577-993596309.png)

*Target the OU once, and every account in it, including future ones, gets the stack.*

With **automatic deployment** enabled, moving an account into the OU triggers a deployment to it, and moving it out removes the stack, unless you chose to retain stacks on removal. That one setting would have covered the data science account the auditors flagged.

---

## 4. Creating a StackSet From the CLI

Here is the template Dev used. It is a normal CloudFormation template; nothing in it is specific to StackSets.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Read only audit role for the central security account

Parameters:
  SecurityAccountId:
    Type: String
    AllowedPattern: "^[0-9]{12}$"

Resources:
  SecurityAuditRole:
    Type: AWS::IAM::Role
    Properties:
      RoleName: SecurityAuditRole
      MaxSessionDuration: 3600
      AssumeRolePolicyDocument:
        Version: "2012-10-17"
        Statement:
          - Effect: Allow
            Principal:
              AWS: !Sub "arn:aws:iam::${SecurityAccountId}:root"
            Action: sts:AssumeRole
      ManagedPolicyArns:
        - arn:aws:iam::aws:policy/SecurityAudit
        - arn:aws:iam::aws:policy/ReadOnlyAccess

Outputs:
  RoleArn:
    Value: !GetAtt SecurityAuditRole.Arn
```

*audit-role.yaml. IAM is a global service, so this template should be deployed to one Region per account, or the second Region fails because the role name already exists.*

#### Step 1: create the StackSet

```bash
aws cloudformation create-stack-set \
  --stack-set-name baseline-audit-role \
  --template-body file://audit-role.yaml \
  --parameters ParameterKey=SecurityAccountId,ParameterValue=111122223333 \
  --capabilities CAPABILITY_NAMED_IAM \
  --permission-model SERVICE_MANAGED \
  --auto-deployment Enabled=true,RetainStacksOnAccountRemoval=false \
  --managed-execution Active=true \
  --call-as DELEGATED_ADMIN
```

*`CAPABILITY_NAMED_IAM` is required because the role has a fixed name. `--call-as DELEGATED_ADMIN` tells CloudFormation you are acting from the delegated admin account. Managed execution lets non conflicting operations run in parallel and queues the rest.*

```plaintext
{
    "StackSetId": "baseline-audit-role:5b1e0c7a-3d42-4f8e-9a61-0c2b7d9e4f13"
}
```

Creating the StackSet does not deploy anything yet. It only stores the template and settings.

#### Step 2: add stack instances

```bash
aws cloudformation create-stack-instances \
  --stack-set-name baseline-audit-role \
  --deployment-targets OrganizationalUnitIds=ou-x1y2-7k3m9pqa \
  --regions ap-south-1 \
  --operation-preferences FailureToleranceCount=2,MaxConcurrentCount=3 \
  --call-as DELEGATED_ADMIN
```

*Deploy to every account in the Workloads OU, in ap-south-1 only, three accounts at a time.*

```plaintext
{
    "OperationId": "9c7f2a1e-6b3d-4e58-a0f4-2d81c5b7e690"
}
```

#### Step 3: watch the operation

```bash
aws cloudformation describe-stack-set-operation \
  --stack-set-name baseline-audit-role \
  --operation-id 9c7f2a1e-6b3d-4e58-a0f4-2d81c5b7e690 \
  --call-as DELEGATED_ADMIN \
  --query 'StackSetOperation.[Action,Status]' --output text

aws cloudformation list-stack-instances \
  --stack-set-name baseline-audit-role \
  --call-as DELEGATED_ADMIN \
  --query 'Summaries[].[Account,Region,Status,StackInstanceStatus.DetailedStatus]' \
  --output table
```

A few minutes later the output looks like this; only the first rows are shown and your account IDs will differ.

```plaintext
CREATE	SUCCEEDED
------------------------------------------------------------
|                    ListStackInstances                    |
+---------------+-------------+-----------+----------------+
|  310987654321 |  ap-south-1 |  CURRENT  |  SUCCEEDED     |
|  420876543210 |  ap-south-1 |  CURRENT  |  SUCCEEDED     |
|  530765432109 |  ap-south-1 |  CURRENT  |  SUCCEEDED     |
|  640654321098 |  ap-south-1 |  CURRENT  |  SUCCEEDED     |
+---------------+-------------+-----------+----------------+
```

`CURRENT` means the instance matches the latest StackSet version. `OUTDATED` means the last operation did not reach it or failed there. `INOPERABLE` means a delete left it in a state that needs manual cleanup.

---

## 5. Controlling the Rollout

A bad template pushed to 14 accounts at once is 14 broken accounts. Operation preferences decide how fast a StackSet moves and when it gives up.

![How a StackSet operation rolls out, in two rows. Top row: update the StackSet with a new template. Then the first Region, taken from RegionOrder. Then account batches, sized by MaxConcurrentCount, highlighted in yellow. Bottom row: failures are counted against the tolerance, highlighted in yellow. Then the next Region, or stop. Finally, in black, all instances are CURRENT.](../images/aws-stacksets/1796023389257-179341603.png)

*Region by Region, batch by batch, with a failure budget that can stop the whole rollout.*

| Preference | What it controls | Sensible start |
|---|---|---|
| MaxConcurrentCount or MaxConcurrentPercentage | How many accounts are worked on at once in a Region | 3, or 25 percent |
| FailureToleranceCount or FailureTolerancePercentage | How many failures per Region before the operation stops | 0 for risky changes, 1 or 2 for baselines |
| RegionConcurrencyType | SEQUENTIAL, one Region after another, or PARALLEL | SEQUENTIAL for anything new |
| RegionOrder | Which Region goes first in sequential mode | Your least critical Region first |

In the default strict mode, MaxConcurrentCount can be at most one more than FailureToleranceCount. That is why Dev used a tolerance of 2 with 3 accounts at a time. Here is a second, regional StackSet that sends GuardDuty findings to an SNS topic. After creating `baseline-security-alerts` from this template the same way as above, Dev rolled it out to three Regions one at a time.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Regional topic that receives GuardDuty findings

Resources:
  SecurityAlertsTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: security-alerts

  SecurityAlertsTopicPolicy:
    Type: AWS::SNS::TopicPolicy
    Properties:
      Topics:
        - !Ref SecurityAlertsTopic
      PolicyDocument:
        Version: "2012-10-17"
        Statement:
          - Effect: Allow
            Principal:
              Service: events.amazonaws.com
            Action: sns:Publish
            Resource: !Ref SecurityAlertsTopic

  GuardDutyFindingsRule:
    Type: AWS::Events::Rule
    Properties:
      EventPattern:
        source:
          - aws.guardduty
        detail-type:
          - GuardDuty Finding
      Targets:
        - Arn: !Ref SecurityAlertsTopic
          Id: security-alerts-sns
```

*alerts.yaml. SNS topics and EventBridge rules are regional, so this one belongs in every Region you use.*

```bash
aws cloudformation create-stack-instances \
  --stack-set-name baseline-security-alerts \
  --deployment-targets OrganizationalUnitIds=ou-x1y2-7k3m9pqa \
  --regions ap-south-1 ap-southeast-1 us-east-1 \
  --operation-preferences '{"RegionConcurrencyType":"SEQUENTIAL","RegionOrder":["us-east-1","ap-southeast-1","ap-south-1"],"FailureToleranceCount":0,"MaxConcurrentCount":1}' \
  --call-as DELEGATED_ADMIN
```

*Zero tolerance and one account at a time: slow, but the first failure stops everything. Production heavy ap-south-1 goes last.*

> 💡 **Think of it like a canary**
> 
> Operation preferences are a canary release for infrastructure. A low concurrency and a zero failure tolerance mean a broken template fails in one account of one Region and stops there, instead of breaking every account at once. Once a template is proven, you can raise the concurrency for speed.

---

## 6. Updating and Deleting

To change every account, update the StackSet, not the individual stacks. A new parameter value, for example after the security account changes, goes like this.

```bash
aws cloudformation update-stack-set \
  --stack-set-name baseline-audit-role \
  --use-previous-template \
  --parameters ParameterKey=SecurityAccountId,ParameterValue=999988887777 \
  --capabilities CAPABILITY_NAMED_IAM \
  --operation-preferences FailureToleranceCount=0,MaxConcurrentCount=1 \
  --call-as DELEGATED_ADMIN
```

Deleting is two steps, because a StackSet with live instances cannot be deleted.

```bash
aws cloudformation delete-stack-instances \
  --stack-set-name baseline-audit-role \
  --deployment-targets OrganizationalUnitIds=ou-x1y2-7k3m9pqa \
  --regions ap-south-1 \
  --no-retain-stacks \
  --call-as DELEGATED_ADMIN

aws cloudformation delete-stack-set \
  --stack-set-name baseline-audit-role \
  --call-as DELEGATED_ADMIN
```

*`--no-retain-stacks` deletes the real stacks. `--retain-stacks` would leave them in place as ordinary stacks no longer managed by the StackSet. Run the second command only after the first operation succeeds.*

---

## 7. Dev's Audit, Fixed Properly

After the audit report, Dev rebuilt the baseline the right way. The whole change took one afternoon.

1. **Turn on trusted access** and register the shared services account as delegated administrator.
2. **Fix the template once:** the trusted account ID became a parameter with an `AllowedPattern`, typed once and checked once, instead of fourteen times by hand.
3. **Create the StackSet** with service managed permissions and automatic deployment.
4. **Target the Workloads OU** in ap-south-1 with a tolerance of 2 and 3 accounts at a time.
5. **Check the result:** `list-stack-instances` showed 14 instances, all `CURRENT` and `SUCCEEDED`, about six minutes after starting.
6. **Delete the old hand made stacks** in each account so there was a single source of truth.

A month later a new analytics account was created and moved into the OU. The audit role appeared there within minutes without anyone touching it. On the follow up review, the auditors checked all 15 accounts and found the same role with the same trust policy everywhere. Two days of clicking had become one command, and the missing account problem could not happen again.

---

## 8. Common Myths

**✅ Pros**

- Reality: stack instances are normal stacks, and you can see their events in each target account.
- Reality: with service managed permissions and automatic deployment, new accounts in the OU are covered.
- Reality: failure tolerance and concurrency let you stop a bad rollout after one account.
- Reality: StackSets work without Organizations if you use the self managed model with your own roles.

**❌ Cons**

- Myth: StackSets are a separate engine with their own template language.
- Myth: every new account has to be added to every StackSet by hand.
- Myth: an update always hits every account at the same moment.
- Myth: you cannot use StackSets unless your company uses AWS Organizations.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying a named IAM role to several Regions | The second Region fails because IAM names are global | Put global resources in a one Region StackSet |
| Editing the created stacks inside target accounts | Instances drift and the next StackSet update overwrites the fix | Change the template or parameters on the StackSet |
| High concurrency with zero thought on tolerance | A broken template lands in every account at once | Start with low concurrency and a small failure tolerance |
| Running StackSets from the management account | Day to day work happens in the most powerful account | Register a delegated administrator and use --call-as DELEGATED_ADMIN |
| Deleting the StackSet first | The call fails because stack instances still exist | Delete instances, wait for success, then delete the StackSet |

---

## 10. Interview Questions on This Topic

StackSets come up in interviews for cloud and platform roles, especially at companies that run many AWS accounts.

| Question | What a strong answer includes |
|---|---|
| What is a StackSet? | One template, many accounts and Regions, stack instances, single operation |
| Self managed vs service managed? | Your own admin and execution roles versus Organizations integration with OU targeting and auto deployment |
| How do you roll out safely? | MaxConcurrent, FailureTolerance, sequential Regions, a less critical Region first |
| What does OUTDATED mean? | The instance did not get the latest version, often because the operation failed or stopped there |
| Why use a delegated administrator? | Keeps daily work out of the management account, least privilege |

#### A weak answer and a strong one

> StackSets let you deploy CloudFormation to many accounts at once.

> A StackSet stores one CloudFormation template in an admin account and creates stack instances, which are real stacks, in each target account and Region. With service managed permissions I target an Organizations OU, so new accounts get the stack automatically. I roll out with low concurrency and a small failure tolerance so a bad change stops early, and I run it from a delegated admin account. We used this to put a security audit role in all 15 of our accounts and stopped missing new ones.

The strong answer explains the moving parts, the permission model, how rollouts stay safe and a real result, which is what interviewers listen for.

---

## 11. Try This Today

You can practise StackSets in a single free AWS account using the self managed model, targeting your own account in two Regions. Use a template with only an SNS topic, which costs nothing when idle.

- **Create the roles:** in the CloudFormation console, follow the self managed permissions guide to create `AWSCloudFormationStackSetAdministrationRole` and `AWSCloudFormationStackSetExecutionRole` in your account.
- **Create the StackSet:** use a template with just an `AWS::SNS::Topic` and choose **Self service permissions**.
- **Add instances:** target your own account ID in ap-south-1 and ap-southeast-1, with Region concurrency set to sequential.
- **Observe:** open the CloudFormation console in each Region and find the `StackSet-` stacks, then run `list-stack-instances`.
- **Clean up:** delete the stack instances, then the StackSet, then the two roles.

---

## 12. Key Takeaways

- A StackSet deploys one CloudFormation template to many accounts and Regions as stack instances.
- Service managed permissions with Organizations allow OU targeting and automatic deployment to new accounts.
- Self managed permissions use your own admin and execution roles and work without Organizations.
- Operation preferences control speed and safety: concurrency, failure tolerance and Region order.
- Put global resources like IAM roles in a one Region StackSet, and always change stacks through the StackSet.
- Next up is **Change Sets**, which shows exactly what a CloudFormation update will add, modify or replace before you run it.
