# CloudFormation

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudformation

Vanya was the only DevOps engineer at an edtech startup in Pune that ran an online quiz app for about 40,000 students. In the eighteen months before Vanya joined, the developers had built everything by clicking around the AWS console: servers, security groups, buckets, all of it. Nobody had written down a single setting. It worked, so nobody worried.

Then board exam season came close and the founders wanted a full copy of production for a load test. Vanya spent two whole days clicking through about 60 console screens to rebuild it. The copy still came out different. Production used a `t3.large` server, the copy got a `t3.small`, so the load test numbers were useless. Worse, the copy was forgotten after the test and kept running for three weeks, adding about ₹38,000 to the bill. Vanya promised the founders that the next environment would come from a file, not from memory. That file is a **CloudFormation template**.

![Map of this topic. A black header node, CloudFormation, points to a dashed group of six parts. Templates and stacks, code in and resources out. Deploying from the CLI, validate, deploy and events. How a stack is built, the dependency graph. Rollback and states, what failure looks like. Template anatomy, from parameters to outputs. And interview questions, what they really ask.](../images/aws-cloudformation/1796033487696-642504311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CloudFormation Actually Is

> 💡 **In one line**
> 
> AWS CloudFormation is the AWS service that reads a template, a JSON or YAML file describing the resources you want, and creates, updates or deletes those resources together as one unit called a stack.

You describe the *end state*: one security group that allows port 443, one EC2 server using it, one S3 bucket. You do not write the steps. CloudFormation works out the order, calls the AWS APIs for you, and remembers which real resources belong to which template. That memory is the **stack**.

- **Template:** the file you write and keep in Git. YAML is the common choice because it allows comments and is easier to read.
- **Stack:** the live set of resources created from one template, managed together. Delete the stack and CloudFormation deletes its resources, unless you told it to keep some.
- **Logical ID:** the name of a resource inside the template, such as `AppServer`. The real resource gets a physical ID, such as `i-0a1b2c3d4e5f67890`.

CloudFormation itself has no extra charge for resources in the `AWS::` namespace. You pay only for what it creates, like the EC2 server and the S3 storage.

|  | Console clicking | CloudFormation | Terraform |
|---|---|---|---|
| Repeatable | No, depends on memory | Yes, same template every time | Yes, same code every time |
| Review before change | No | Yes, with change sets | Yes, with terraform plan |
| Where state lives | Nowhere | Managed by AWS inside the stack | A state file you store, for example in S3 |
| Clouds covered | One account at a time | AWS only | AWS, Azure, GCP and many more |
| Clean delete | Hunt for every resource | One delete-stack command | One terraform destroy command |

---

## 2. How a Stack Gets Built

When you hand CloudFormation a template, it does not create resources in the order you wrote them. It builds a dependency graph first.

![How a stack gets built, in two rows. Top row from left to right: a template, a YAML file in Git. Then CloudFormation, which reads and validates it. Then the dependency graph, built from Ref and GetAtt, highlighted in yellow. An arrow goes down to the second row: AWS API calls, the security group first and then EC2. Then a black node, the stack, all resources managed as one unit.](../images/aws-cloudformation/1796033488689-914783078.png)

*Ref and GetAtt are not just values. They tell CloudFormation what must exist first.*

In Vanya's template the EC2 server uses `!GetAtt AppSecurityGroup.GroupId`, so CloudFormation knows the security group must be created first. The bucket does not depend on either, so it is created in parallel. If you need an order that no reference implies, add `DependsOn` to the resource.

> **Note**
> 
> CloudFormation creates resources in parallel wherever the graph allows. A stack with 40 independent resources does not take 40 times as long as a stack with one.

---

## 3. Anatomy of a Template

Here is the template Vanya wrote for the quiz app environment. One file builds both staging and production; only the parameters change.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Quiz app environment with one EC2 server, a security group and an S3 bucket

Parameters:
  EnvName:
    Type: String
    AllowedValues: [staging, prod]
    Default: staging
  VpcId:
    Type: AWS::EC2::VPC::Id
  SubnetId:
    Type: AWS::EC2::Subnet::Id
  LatestAmiId:
    Type: AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>
    Default: /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64

Mappings:
  EnvConfig:
    staging:
      InstanceType: t3.small
    prod:
      InstanceType: t3.large

Conditions:
  IsProd: !Equals [!Ref EnvName, prod]

Resources:
  AppSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: !Sub "${EnvName} quiz app HTTPS access"
      VpcId: !Ref VpcId
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 443
          ToPort: 443
          CidrIp: 0.0.0.0/0

  AppServer:
    Type: AWS::EC2::Instance
    Properties:
      ImageId: !Ref LatestAmiId
      InstanceType: !FindInMap [EnvConfig, !Ref EnvName, InstanceType]
      SubnetId: !Ref SubnetId
      SecurityGroupIds:
        - !GetAtt AppSecurityGroup.GroupId
      Tags:
        - Key: Name
          Value: !Sub "${EnvName}-quiz-app"

  AssetsBucket:
    Type: AWS::S3::Bucket
    DeletionPolicy: Retain
    UpdateReplacePolicy: Retain
    Properties:
      BucketName: !Sub "${EnvName}-quiz-assets-${AWS::AccountId}"
      VersioningConfiguration:
        Status: !If [IsProd, Enabled, Suspended]

Outputs:
  ServerId:
    Value: !Ref AppServer
  BucketName:
    Value: !Ref AssetsBucket
    Export:
      Name: !Sub "${EnvName}-quiz-assets-bucket"
```

*quiz-app.yaml. It passes cfn-lint, the open source linter AWS maintains for CloudFormation templates.*

| Section | Required | What it does in this template |
|---|---|---|
| AWSTemplateFormatVersion | No | The only valid value is 2010-09-09 |
| Parameters | No | Inputs at deploy time: environment name, VPC, subnet, AMI |
| Mappings | No | A lookup table: staging gets t3.small, prod gets t3.large |
| Conditions | No | IsProd is true only when EnvName is prod |
| Resources | Yes | The three real things to create |
| Outputs | No | Values to show after deploy, and an export other stacks can import |

Two details save real pain. The `LatestAmiId` parameter reads the current Amazon Linux 2023 image from a public SSM parameter, so nobody hardcodes an AMI ID that goes stale. And `DeletionPolicy: Retain` on the bucket means deleting the stack leaves the bucket and its files behind instead of trying to delete them.

---

## 4. Intrinsic Functions and Pseudo Parameters

Templates are not just static YAML. Intrinsic functions fill in values that only exist at deploy time. The short form starts with `!`.

| Function | What it returns | Example from the template |
|---|---|---|
| !Ref | A parameter value, or a resource's main ID | !Ref AppServer gives the instance ID |
| !GetAtt | A specific attribute of a resource | !GetAtt AppSecurityGroup.GroupId |
| !Sub | A string with variables filled in | ${EnvName}-quiz-app |
| !FindInMap | A value from the Mappings section | Instance type for the chosen environment |
| !If | One of two values based on a condition | Versioning Enabled only in prod |
| !ImportValue | An output exported by another stack | A shared VPC ID from a network stack |

Pseudo parameters are values AWS provides without you declaring them. `AWS::AccountId`, `AWS::Region` and `AWS::StackName` are the ones you will use most. Vanya put the account ID in the bucket name because S3 bucket names must be unique across all of AWS.

---

## 5. Deploying From the CLI

#### Check the template first

```bash
aws cloudformation validate-template --template-body file://quiz-app.yaml
cfn-lint quiz-app.yaml
```

*`validate-template` checks the syntax with AWS. `cfn-lint` runs locally and also catches wrong property names and values.*

#### Create or update the stack

```bash
aws cloudformation deploy \
  --template-file quiz-app.yaml \
  --stack-name quiz-staging \
  --parameter-overrides EnvName=staging VpcId=vpc-0c1d2e3f4a5b6c7d8 SubnetId=subnet-0a9b8c7d6e5f4a3b2 \
  --tags team=platform env=staging
```

*`deploy` creates the stack if it does not exist and updates it if it does. Behind the scenes it makes a change set and executes it.*

Vanya's first run failed. With AWS CLI v2 on a laptop the output looked like this:

```plaintext
Waiting for changeset to be created..
Waiting for stack create/update to complete

Failed to create/update the stack. Run the following command
to fetch the list of events leading up to the failure
aws cloudformation describe-stack-events --stack-name quiz-staging
```

#### Read the events, newest first

```bash
aws cloudformation describe-stack-events \
  --stack-name quiz-staging \
  --query 'StackEvents[].[LogicalResourceId,ResourceStatus,ResourceStatusReason]' \
  --output text | head -6
```

```plaintext
quiz-staging      ROLLBACK_COMPLETE     None
AppServer         DELETE_COMPLETE       None
AppSecurityGroup  DELETE_COMPLETE       None
quiz-staging      ROLLBACK_IN_PROGRESS  The following resource(s) failed to create: [AppServer, AssetsBucket]. Rollback requested by user.
AppServer         CREATE_FAILED         Resource creation cancelled
AssetsBucket      CREATE_FAILED         staging-quiz-assets-123456789012 already exists
```

The real cause is always the oldest `CREATE_FAILED` line, at the bottom. A hand made bucket with the same name was left over from an old experiment. `AppServer` only failed because CloudFormation cancelled it once the bucket failed. Vanya checked the old bucket was empty, removed it, deleted the failed stack and deployed again.

```bash
aws cloudformation delete-stack --stack-name quiz-staging
aws cloudformation wait stack-delete-complete --stack-name quiz-staging
```

#### Get the outputs

```bash
aws cloudformation describe-stacks \
  --stack-name quiz-staging \
  --query 'Stacks[0].Outputs[].[OutputKey,OutputValue]' \
  --output text
```

```plaintext
ServerId      i-0a1b2c3d4e5f67890
BucketName    staging-quiz-assets-123456789012
```

---

## 6. Stack States and Rollback

Every stack has a status, and knowing the common ones turns a scary failure into a routine fix.

![Stack states for a new stack from top to bottom. A black node, deploy, a new stack starts. It goes to CREATE_IN_PROGRESS, resources created in order. From there two paths. All succeed leads to a black node, CREATE_COMPLETE. One fails leads to a yellow node, CREATE_FAILED, then a yellow node ROLLBACK_IN_PROGRESS, which deletes what it made, and finally a grey node, ROLLBACK_COMPLETE, where you delete the stack, fix the template and deploy again.](../images/aws-cloudformation/1796033489493-120236195.png)

*A failed create cleans up after itself, but the empty stack must be deleted before you try again.*

- **ROLLBACK_COMPLETE:** a new stack failed and was cleaned up. It cannot be updated. Delete it and deploy again.
- **UPDATE_ROLLBACK_COMPLETE:** an update failed and the stack went back to its last working version. This one can be updated again.
- **UPDATE_ROLLBACK_FAILED:** the rollback itself failed, often because someone changed a resource by hand. Fix the cause, then run `continue-update-rollback`.
- **DELETE_FAILED:** something blocked deletion, such as a bucket that still holds objects. Empty it or retain it, then delete again.

> 💡 **Why rollback is a feature**
> 
> Without rollback, a half created environment sits there costing money and confusing everyone. CloudFormation treats a stack as all or nothing: either every resource reaches the state in the template, or it goes back to the last state that fully worked.

---

## 7. Vanya's Load Test Environment, Done Properly

When the founders asked for another production copy a month later, Vanya followed a short routine.

1. **Write once:** keep `quiz-app.yaml` in the infrastructure Git repo, reviewed through pull requests.
2. **Lint:** run `cfn-lint` in CI on every pull request so typos never reach AWS.
3. **Deploy the copy:** run `deploy` with `--stack-name quiz-loadtest` and `EnvName=prod`, so it gets the same `t3.large` as production.
4. **Tag everything:** `--tags` puts `env` and `team` on every taggable resource, so Cost Explorer shows exactly what the test cost.
5. **Protect production:** turn on termination protection for the real stack with `update-termination-protection --enable-termination-protection`.
6. **Clean up:** run `delete-stack` on the copy the evening the test ends.

The copy was ready in about 6 minutes instead of two days, it matched production exactly, and it was gone the same night. The load test cost under ₹900. The founders stopped asking whether infrastructure as code was worth the effort.

---

## 8. Common Myths

**✅ Pros**

- Reality: the service is free for AWS resources; you pay only for the resources it creates.
- Reality: YAML templates support comments and are far easier to read than JSON.
- Reality: a failed new stack rolls back on its own, so you are never left with half an environment.
- Reality: changes made by hand in the console are not written back to the template; that is drift.

**❌ Cons**

- Myth: CloudFormation costs extra on top of your AWS bill.
- Myth: templates must be written in long, unreadable JSON.
- Myth: if a stack fails halfway you must clean up every resource by hand.
- Myth: once a stack exists, console edits and template stay in sync automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding AMI IDs | Images go stale and differ by region | Use the SSM public parameter for the latest AMI |
| Reading the newest event only | You chase Resource creation cancelled instead of the real error | Find the oldest CREATE_FAILED event |
| Editing stack resources in the console | Template and reality drift apart and updates fail | Change the template and redeploy |
| No DeletionPolicy on data | Deleting a stack can remove databases and buckets | Use Retain or Snapshot on anything holding data |
| One giant stack for everything | Slow deploys and a big blast radius | Split into network, data and app stacks with exports |

---

## 10. Interview Questions on This Topic

CloudFormation questions appear in almost every AWS focused DevOps interview.

| Question | What a strong answer includes |
|---|---|
| What is a stack? | Resources from one template managed as one unit; created, updated and deleted together |
| How does it decide creation order? | A dependency graph from Ref, GetAtt and DependsOn; parallel where possible |
| What happens when a create fails? | Rollback deletes created resources; ROLLBACK_COMPLETE must be deleted before retrying |
| How do stacks share values? | Outputs with Export, read with ImportValue; an export in use cannot be removed |
| How do you protect data in a stack? | DeletionPolicy, UpdateReplacePolicy, termination protection, stack policies |

#### A weak answer and a strong one

> CloudFormation is an AWS tool to create resources using a template file.

> CloudFormation turns a YAML template into a stack, a set of resources managed as one unit. It builds a dependency graph from Ref and GetAtt, creates in parallel where it can and rolls back if anything fails. I use parameters and mappings so one template builds staging and prod, Retain on data, and cfn-lint in CI. Last quarter it let me spin up a production copy for a load test in six minutes and delete it the same night.

The strong answer explains how it works, how failure is handled and how data is protected, then ends with a real result that invites follow up questions.

---

## 11. Try This Today

This costs nothing on a free tier account if you delete the stack the same day.

- **Write a template:** with one `AWS::S3::Bucket` whose `BucketName` uses `!Sub` with your initials and `AWS::AccountId`, and one output that returns `!Ref` of the bucket.
- **Lint and deploy:** run `validate-template`, then `aws cloudformation deploy` with `--stack-name practice-cfn`.
- **Break it on purpose:** deploy a second stack using the same bucket name and read the events to find the real `CREATE_FAILED` reason.
- **Watch rollback:** confirm the second stack ends in `ROLLBACK_COMPLETE`, then delete it.
- **Clean up:** delete `practice-cfn` and confirm in the S3 console that the bucket is gone.

---

## 12. Key Takeaways

- CloudFormation turns a JSON or YAML template into a stack of AWS resources managed as one unit.
- Resources is the only required section; parameters, mappings and conditions let one template serve every environment.
- Ref and GetAtt build the dependency graph that decides creation order.
- When a stack fails, read the oldest CREATE_FAILED event and expect an automatic rollback.
- Protect data with DeletionPolicy, UpdateReplacePolicy and termination protection, and never edit stack resources by hand.
- Next up is **CDK**, which lets you write the same infrastructure in a real programming language and generates CloudFormation templates for you.
