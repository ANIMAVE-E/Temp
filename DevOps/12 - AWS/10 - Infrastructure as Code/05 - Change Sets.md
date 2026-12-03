# Change Sets

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-change-sets

Aanya was a DevOps engineer at a food delivery company in Hyderabad. Peak dinner time brought about 1,800 orders a minute, and every one of them was written to a PostgreSQL database on Amazon RDS, created by a CloudFormation stack called `orders`. One Tuesday afternoon a new naming standard arrived: every production resource had to start with `prod-`. It looked like a ten minute job.

Aanya changed `DBInstanceIdentifier` from `orders-db` to `prod-orders-db`, ran `update-stack`, and went for tea. CloudFormation did exactly what the template asked. Renaming an RDS instance through CloudFormation means replacement, so it created a brand new, empty database, pointed the stack at it, and removed the old one. The app started failing at 6:40 PM. The team spent 47 minutes restoring from a snapshot while roughly 3,200 orders failed. A single preview step would have shown one word: `Replacement: True`. That preview is a **change set**.

![Map of this topic. A black header node, Change Sets, points to a dashed group of six parts. What a change set is, a preview before an update. Replacement, the column that matters. The lifecycle, create, review and execute. Pipelines and guards, approvals and stack policies. Reading the output, Action, Details and Scope. And interview questions, what they really ask.](../images/aws-change-sets/1796023585495-487706706.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Change Set Actually Is

> 💡 **In one line**
> 
> A change set is a saved preview of what CloudFormation will add, modify, replace or remove in a stack if you apply a new template or new parameters, and nothing changes until you choose to execute it.

When you run `update-stack`, CloudFormation works out the differences and applies them immediately. A change set splits that into two separate steps. First CloudFormation computes the differences and stores them as a named object attached to the stack. You read it. Then you either execute it, which performs exactly those changes, or delete it, which leaves the stack untouched.

|  | update-stack | Change set | terraform plan |
|---|---|---|---|
| Shows changes before applying | No | Yes | Yes |
| Separate approve step | No | Yes, execute-change-set | Yes, apply a saved plan |
| Can be reviewed by another person | No | Yes, it is stored on the stack | Yes, if the plan file is shared |
| Tells you if a resource is replaced | Only after it happens | Yes, the Replacement field | Yes, the -/+ symbol |
| Promises the update will succeed | No | No | No |

That last row matters. A change set tells you what CloudFormation *intends* to do. It does not check whether the RDS quota, IAM permissions or a name clash will make the update fail.

---

## 2. The Change Set Lifecycle

![The change set lifecycle in two rows. Top row from left to right: edit the template or parameters. Then create-change-set, where CloudFormation compares. Then review, looking at Action and Replacement, highlighted in yellow. From review, two paths go down. One goes to execute-change-set if safe, which leads to a black node, stack updated, UPDATE_COMPLETE. The other goes to a grey node, delete-change-set, where nothing is touched.](../images/aws-change-sets/1796023586656-622242001.png)

*Creating a change set is always safe. Only execute changes the stack.*

A change set moves through two status fields. `Status` describes the change set itself: `CREATE_PENDING`, `CREATE_IN_PROGRESS`, `CREATE_COMPLETE` or `FAILED`. `ExecutionStatus` says whether it can be run: `AVAILABLE` means ready, `EXECUTE_COMPLETE` means done, and `OBSOLETE` means the stack changed in some other way after the change set was made, so it can no longer be executed.

> **Note**
> 
> You can create several change sets for the same stack, for example one for a class upgrade and one for a rename, and compare them. Executing one makes the others obsolete.

---

## 3. Creating a Change Set From the CLI

Here is the `orders` stack template. Aanya added the two policies at the top of `OrdersDb` right after the outage; they come back in section 6.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Orders service database and event queue

Parameters:
  DbInstanceClass:
    Type: String
    Default: db.t4g.medium

Resources:
  OrdersDb:
    Type: AWS::RDS::DBInstance
    DeletionPolicy: Snapshot
    UpdateReplacePolicy: Snapshot
    Properties:
      DBInstanceIdentifier: orders-db
      Engine: postgres
      DBInstanceClass: !Ref DbInstanceClass
      AllocatedStorage: "100"
      StorageType: gp3
      MasterUsername: orders_admin
      ManageMasterUserPassword: true
      MultiAZ: true
      BackupRetentionPeriod: 7

  OrdersQueue:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: orders-events
      VisibilityTimeout: 60
```

*orders.yaml*

Aanya's new version raises the instance class through the parameter and renames the database. To preview it:

```bash
aws cloudformation create-change-set \
  --stack-name orders \
  --change-set-name rename-db-1 \
  --template-body file://orders.yaml \
  --parameters ParameterKey=DbInstanceClass,ParameterValue=db.t4g.large \
  --description "Rename DB to prod-orders-db and move to t4g.large"

aws cloudformation wait change-set-create-complete \
  --stack-name orders \
  --change-set-name rename-db-1
```

*The default `--change-set-type` is UPDATE. Use CREATE for a stack that does not exist yet and IMPORT to bring existing resources under a stack. The wait command returns once the change set is ready.*

```plaintext
{
    "Id": "arn:aws:cloudformation:ap-south-1:123456789012:changeSet/rename-db-1/7d2e4b1a-9c3f-4e8d-b5a6-1f0c2e3d4a5b",
    "StackId": "arn:aws:cloudformation:ap-south-1:123456789012:stack/orders/2a9b8c7d-6e5f-11ef-8a1b-0a1b2c3d4e5f"
}
```

If the new template is identical to what is deployed, the change set ends in `FAILED` with the reason *The submitted information didn't contain changes*. That is not an error in your stack; it just means there is nothing to do. Delete it and move on.

---

## 4. Reading a Change Set

Start with a short summary, one row per resource.

```bash
aws cloudformation describe-change-set \
  --stack-name orders \
  --change-set-name rename-db-1 \
  --query 'Changes[].ResourceChange.[Action,LogicalResourceId,ResourceType,Replacement]' \
  --output table
```

```plaintext
--------------------------------------------------------
|                  DescribeChangeSet                   |
+---------+-----------+------------------------+-------+
|  Modify |  OrdersDb |  AWS::RDS::DBInstance  |  True |
+---------+-----------+------------------------+-------+
```

One row, and the last column says `True`. That is the line Aanya never saw. To learn why, look at the full details for that resource.

```bash
aws cloudformation describe-change-set \
  --stack-name orders \
  --change-set-name rename-db-1 \
  --query 'Changes[0].ResourceChange'
```

```plaintext
{
    "PolicyAction": "ReplaceAndSnapshot",
    "Action": "Modify",
    "LogicalResourceId": "OrdersDb",
    "PhysicalResourceId": "orders-db",
    "ResourceType": "AWS::RDS::DBInstance",
    "Replacement": "True",
    "Scope": [
        "Properties"
    ],
    "Details": [
        {
            "Target": {
                "Attribute": "Properties",
                "Name": "DBInstanceIdentifier",
                "RequiresRecreation": "Always"
            },
            "Evaluation": "Static",
            "ChangeSource": "DirectModification"
        },
        {
            "Target": {
                "Attribute": "Properties",
                "Name": "DBInstanceClass",
                "RequiresRecreation": "Never"
            },
            "Evaluation": "Static",
            "ChangeSource": "ParameterReference"
        }
    ]
}
```

- **Action:** Add, Modify, Remove, Import or Dynamic. Modify does not mean safe; check Replacement.
- **Replacement:** True means a new physical resource is created and the old one removed. False means an in place update. Conditional means it depends on values only known at execution time.
- **Details:** one entry per changed property. `RequiresRecreation: Always` on `DBInstanceIdentifier` is the cause here; the class change alone would be `Never`.
- **ChangeSource:** why it changed: a direct edit, a parameter, another resource's attribute, or an automatic change.
- **PolicyAction:** what happens to the old resource. `ReplaceAndSnapshot` comes from the `UpdateReplacePolicy: Snapshot` in the template.

![How to read the Replacement field. A black node at the top, a Modify row in the change set, leads to three outcomes side by side. Replacement False, updated in place, in white. Conditional, depends on other values, in yellow. Replacement True, new physical resource, in yellow. All three lead down to a black node, before executing, check data and policies.](../images/aws-change-sets/1796023587676-613436161.png)

*Action tells you a resource changes. Replacement tells you whether it survives.*

| Example property change | Replacement | What it means in practice |
|---|---|---|
| RDS DBInstanceClass | False | Same database, short interruption while it resizes |
| RDS DBInstanceIdentifier | True | New empty database unless restored from a snapshot |
| SQS VisibilityTimeout | False | Same queue, new setting |
| SQS QueueName | True | New queue; messages in the old one are lost |
| Renaming a logical ID in the template | Remove plus Add | CloudFormation sees two different resources |

---

## 5. Change Sets in a Team and a Pipeline

The real power of change sets is that the person who creates one does not have to be the person who executes it. You can split the permissions in IAM. This policy lets developers create and read change sets on the `orders` stack, but not execute them.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "cloudformation:CreateChangeSet",
        "cloudformation:DescribeChangeSet",
        "cloudformation:ListChangeSets",
        "cloudformation:DeleteChangeSet",
        "cloudformation:DescribeStacks"
      ],
      "Resource": "arn:aws:cloudformation:ap-south-1:123456789012:stack/orders/*"
    }
  ]
}
```

*Execution stays with the pipeline role or a senior engineer, so every production change has a second pair of eyes.*

The `aws cloudformation deploy` command creates and executes a change set in one go. With `--no-execute-changeset` it stops after creating it, which is handy in CI.

```bash
aws cloudformation deploy \
  --template-file orders.yaml \
  --stack-name orders \
  --parameter-overrides DbInstanceClass=db.t4g.large \
  --no-execute-changeset
```

```plaintext
Waiting for changeset to be created..
Changeset created successfully. Run the following command to review changes:
aws cloudformation describe-change-set --change-set-name arn:aws:cloudformation:ap-south-1:123456789012:changeSet/awscli-cloudformation-package-deploy-1764483211/0b6e1f2a-4c3d-4a9b-8e7f-6d5c4b3a2f10
```

In AWS CodePipeline the same idea is built in. A CloudFormation action in `CHANGE_SET_REPLACE` mode creates the change set, a manual approval action pauses the pipeline, and a second CloudFormation action in `CHANGE_SET_EXECUTE` mode runs it once someone approves.

---

## 6. Guards That Work Even When Nobody Reads the Change Set

Change sets depend on a human reading them. For resources that hold data, add protections that work automatically.

- **DeletionPolicy:** what happens when the resource is removed from the stack or the stack is deleted: `Delete`, `Retain` or `Snapshot`.
- **UpdateReplacePolicy:** what happens to the old resource when an update replaces it. With `Snapshot`, the old RDS instance is snapshotted before it is removed.
- **Stack policy:** a JSON document on the stack that denies chosen update actions on chosen resources for everyone, unless someone deliberately passes an override policy during that update.

```json
{
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "Update:*",
      "Principal": "*",
      "Resource": "*"
    },
    {
      "Effect": "Deny",
      "Action": ["Update:Replace", "Update:Delete"],
      "Principal": "*",
      "Resource": "LogicalResourceId/OrdersDb"
    }
  ]
}
```

*stack-policy.json. Every resource can be updated, but OrdersDb can never be replaced or deleted by a stack update.*

```bash
aws cloudformation set-stack-policy \
  --stack-name orders \
  --stack-policy-body file://stack-policy.json
```

> 💡 **Preview plus guardrail**
> 
> A change set is a preview; a stack policy is a lock. With both in place, a rename that would replace the database shows Replacement True in the change set, and even if someone executes it anyway, the stack policy makes the update fail and roll back instead of creating an empty database.

---

## 7. Aanya's Rename, Done Properly

A week after the outage the naming standard still had to be applied. This time Aanya followed a fixed routine.

1. **Protect first:** confirm `OrdersDb` has `DeletionPolicy` and `UpdateReplacePolicy` set to `Snapshot`, and set the stack policy that denies replacing it.
2. **Preview:** create change set `rename-db-1` and run the table query.
3. **Read the Replacement column:** `True` for `OrdersDb`, with `DBInstanceIdentifier` as the cause.
4. **Decide:** the team agreed that a new database name was not worth a migration, so the identifier stayed `orders-db` and the `prod-` standard was applied to new resources only.
5. **Preview again:** the second change set showed only the instance class change with `Replacement: False`.
6. **Execute after approval:** a senior engineer ran `execute-change-set` at 3 AM, the quietest hour, and the resize finished with about a minute of failover.

No orders were lost. The change set took two minutes to create and read, against 47 minutes of outage the first time. The team made it a rule: no `update-stack` on production, only change sets.

---

## 8. Common Myths

**✅ Pros**

- Reality: a change set shows intent, not success; quotas, permissions and name clashes can still fail.
- Reality: Modify with Replacement True removes the old resource, which can mean losing data.
- Reality: creating a change set never changes a resource; only executing does.
- Reality: change sets also work for new stacks with the CREATE type, and for imports.

**❌ Cons**

- Myth: if the change set was created successfully, the update cannot fail.
- Myth: Modify always means a safe in place update.
- Myth: creating a change set on production is risky.
- Myth: change sets are only for updating existing stacks.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the Action column | A Modify that is really a replacement slips through | Always read Replacement and the Details for each row |
| Renaming logical IDs to tidy the template | CloudFormation removes the old resource and adds a new one | Keep logical IDs stable once deployed |
| Leaving old change sets around | They become OBSOLETE and confuse reviewers | Delete change sets you do not execute |
| No UpdateReplacePolicy on databases | A replacement removes the old database with no copy | Set UpdateReplacePolicy and DeletionPolicy to Snapshot or Retain |
| Using update-stack in production | Changes apply with no review | Create a change set and execute it after approval |

---

## 10. Interview Questions on This Topic

Change sets come up in most CloudFormation interviews, often as an incident question.

| Question | What a strong answer includes |
|---|---|
| What is a change set? | A preview of stack changes; create, review, then execute or delete |
| What does Replacement True mean? | A new physical resource is created and the old one removed, so data can be lost |
| Does a successful change set mean the update will work? | No, it shows intent only; the update can still fail |
| How do you stop a database being replaced? | Read change sets, UpdateReplacePolicy Snapshot or Retain, a stack policy denying Update:Replace |
| How do you add approval to CloudFormation deploys? | Split create and execute permissions, or CodePipeline with CHANGE_SET_REPLACE, approval, CHANGE_SET_EXECUTE |

#### A weak answer and a strong one

> A change set shows the changes before you update a stack, so it is safer.

> A change set is a stored preview of a stack update. I create it, read the Action and Replacement columns and the Details to see which property forces a replacement, then execute or delete it. It does not promise success, so for databases I also set UpdateReplacePolicy to Snapshot and a stack policy that denies Update:Replace. In our pipeline developers can create change sets but only the pipeline executes them after approval.

The strong answer shows how to read a change set, admits its limits and backs it with guards that work without a human, which is what an on call team needs.

---

## 11. Try This Today

This costs nothing on a free tier account, because an idle SQS queue has no charge.

- **Create a stack:** with a template that has one `AWS::SQS::Queue` with `QueueName: practice-queue` and `VisibilityTimeout: 30`.
- **Preview a safe change:** change `VisibilityTimeout` to 60, create a change set and confirm `Replacement` is `False`.
- **Preview a dangerous change:** change `QueueName` instead, create a second change set and confirm `Replacement` is `True` with `RequiresRecreation: Always`.
- **Execute and observe:** execute the first change set, then check the status of the second one. It should now be `OBSOLETE`.
- **Clean up:** delete the leftover change set and then the stack.

---

## 12. Key Takeaways

- A change set previews a stack update; nothing changes until you execute it.
- Read Replacement, not just Action. True means a new physical resource and possibly lost data.
- The Details show which property forces the change and whether it comes from a parameter or a direct edit.
- A change set shows intent, not success, so protect data with UpdateReplacePolicy, DeletionPolicy and stack policies.
- Split create and execute permissions, or use CodePipeline approvals, so production changes get a second review.
- Next up is **Drift Detection**, which finds resources that were changed outside CloudFormation so your templates and reality stay in step.
