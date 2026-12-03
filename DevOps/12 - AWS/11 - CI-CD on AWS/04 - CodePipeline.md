# CodePipeline

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-codepipeline

Tvisha joined a direct to consumer fashion brand in Bengaluru as its second DevOps engineer. The orders service already used CodeBuild and CodeDeploy, but nothing connected them. A release meant one person starting a CodeBuild project in the console, waiting about 12 minutes, copying the artifact path, and then starting a CodeDeploy deployment by hand. Every release took about 40 minutes and needed someone who remembered all the steps.

During a weekend sale, a developer in a hurry deployed the artifact from an older build whose tests had actually failed. Checkout broke for 35 minutes at peak hour and roughly ₹3.2 lakh of orders did not go through. The post incident review had one line in bold: a human should never be the glue between build and deploy. Tvisha was asked to fix that, and the tool for the job was already in the same AWS account: AWS CodePipeline.

![Map of this topic. A black header node reads CodePipeline and points to six parts. Stages and actions, the shape of a pipeline. V2 features: triggers, variables and execution modes. Connecting GitHub with CodeConnections. Running it: approve, watch and roll back. The pipeline file, JSON plus buildspec. And interview questions, what they really ask.](../images/aws-codepipeline/1796023494006-226047434.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CodePipeline Actually Is

> 💡 **In one line**
> 
> AWS CodePipeline is a managed continuous delivery service that runs your release as an ordered set of stages, such as source, build, approval and deploy, and starts automatically whenever your code changes.

CodePipeline is an orchestrator. It does very little work itself. It pulls code through a source action, hands it to CodeBuild for building, waits for a person to approve, and asks CodeDeploy, ECS, CloudFormation, S3 or Elastic Beanstalk to deploy. What it adds is order, history and guarantees: a stage only runs if the previous one succeeded, and each run carries the exact same artifact from start to finish.

There are two pipeline types. **V1** is the original model, billed per active pipeline per month. **V2** is the default for new pipelines and is billed per action execution minute. V2 also adds git triggers with branch and file path filters, pipeline level variables, more execution modes and stage rollback. Check the CodePipeline pricing page for current rates, since they change from time to time.

> If a release needs a person to copy an artifact path from one console tab to another, the release process has a hole in it.

---

## 2. Stages, Actions and Artifacts

Every pipeline is built from the same few pieces.

- **Stage:** a named step such as Source, Build or Deploy. Stages run one after another, and in the SUPERSEDED and QUEUED modes a stage handles one execution at a time.
- **Action:** the actual task inside a stage, like a CodeBuild build or a CodeDeploy deployment. Actions in a stage with the same `runOrder` run in parallel.
- **Artifact:** a zip passed between actions, such as SourceOutput or BuildOutput. CodePipeline stores it in an S3 artifact bucket in the same Region as the pipeline.
- **Execution:** one run of the pipeline for one source change, with its own ID and history.
- **Service role:** an IAM role CodePipeline assumes to read the artifact bucket and call CodeBuild, CodeDeploy and the other services.

![Tvisha's pipeline in two rows. Row one: a GitHub push to main under services/orders, then the Source stage through CodeConnections, then the artifact bucket holding the SourceOutput zip, shown in grey. Row two: the Build stage with CodeBuild running tests and making the jar, highlighted in yellow, then the Approve stage with a manual approval and an SNS email, then the Deploy stage with CodeDeploy to prod, shown in black.](../images/aws-codepipeline/1796023494655-295570612.png)

*Each stage reads an artifact from S3 and writes the next one. Nothing is copied by hand.*

The artifact flow is what fixed Tvisha's real problem. The Deploy stage can only use the BuildOutput produced by the Build stage in the same execution. If tests fail, there is no BuildOutput, and the pipeline stops before Approve.

---

## 3. Connecting GitHub with CodeConnections

For GitHub, GitLab and Bitbucket, the source action talks to your repository through a **connection** from AWS CodeConnections, which was earlier called CodeStar Connections. The action provider name in the pipeline is still `CodeStarSourceConnection`.

```bash
aws codeconnections create-connection \
  --provider-type GitHub \
  --connection-name shopkart-github
```

*Creates the connection on the AWS side.*

```plaintext
{
    "ConnectionArn": "arn:aws:codeconnections:ap-south-1:123456789012:connection/7f3c2a91-5d4e-4b8a-9c61-2e8f0d4a1b77"
}
```

> **Note**
> 
> A connection created from the CLI starts in the PENDING state. Someone with access to the GitHub organisation must open it once in the AWS console and finish the handshake, which installs the AWS Connector for GitHub app. Until then every source action using it fails.

---

## 4. The Pipeline Definition

You can click a pipeline together in the console, but teams that care about repeatability keep the definition in Git. This is the file Tvisha wrote for the orders service, created with `aws codepipeline create-pipeline --cli-input-json file://pipeline.json`. The account ID and ARNs are examples.

```json
{
  "pipeline": {
    "name": "orders-api",
    "pipelineType": "V2",
    "executionMode": "QUEUED",
    "roleArn": "arn:aws:iam::123456789012:role/orders-api-pipeline-role",
    "artifactStore": {
      "type": "S3",
      "location": "shopkart-pipeline-artifacts-ap-south-1"
    },
    "triggers": [
      {
        "providerType": "CodeStarSourceConnection",
        "gitConfiguration": {
          "sourceActionName": "Source",
          "push": [
            {
              "branches": { "includes": ["main"] },
              "filePaths": { "includes": ["services/orders/**"] }
            }
          ]
        }
      }
    ],
    "stages": [
      {
        "name": "Source",
        "actions": [
          {
            "name": "Source",
            "namespace": "SourceVariables",
            "actionTypeId": { "category": "Source", "owner": "AWS", "provider": "CodeStarSourceConnection", "version": "1" },
            "configuration": {
              "ConnectionArn": "arn:aws:codeconnections:ap-south-1:123456789012:connection/7f3c2a91-5d4e-4b8a-9c61-2e8f0d4a1b77",
              "FullRepositoryId": "shopkart/orders-api",
              "BranchName": "main",
              "OutputArtifactFormat": "CODE_ZIP"
            },
            "outputArtifacts": [{ "name": "SourceOutput" }]
          }
        ]
      },
      {
        "name": "Build",
        "actions": [
          {
            "name": "BuildAndTest",
            "actionTypeId": { "category": "Build", "owner": "AWS", "provider": "CodeBuild", "version": "1" },
            "configuration": {
              "ProjectName": "orders-api-build",
              "EnvironmentVariables": "[{\"name\":\"COMMIT_ID\",\"value\":\"#{SourceVariables.CommitId}\",\"type\":\"PLAINTEXT\"}]"
            },
            "inputArtifacts": [{ "name": "SourceOutput" }],
            "outputArtifacts": [{ "name": "BuildOutput" }]
          }
        ]
      },
      {
        "name": "Approve",
        "actions": [
          {
            "name": "ProdApproval",
            "actionTypeId": { "category": "Approval", "owner": "AWS", "provider": "Manual", "version": "1" },
            "configuration": {
              "NotificationArn": "arn:aws:sns:ap-south-1:123456789012:release-approvals",
              "CustomData": "Check staging orders dashboard before approving"
            }
          }
        ]
      },
      {
        "name": "Deploy",
        "onFailure": { "result": "ROLLBACK" },
        "actions": [
          {
            "name": "DeployToProd",
            "actionTypeId": { "category": "Deploy", "owner": "AWS", "provider": "CodeDeploy", "version": "1" },
            "configuration": {
              "ApplicationName": "orders-api",
              "DeploymentGroupName": "prod"
            },
            "inputArtifacts": [{ "name": "BuildOutput" }]
          }
        ]
      }
    ]
  }
}
```

*Four stages. The trigger only fires for pushes to main that touch services/orders, and the Deploy stage rolls back on failure.*

A few lines deserve a closer look. `namespace` on the source action publishes output variables, so `#{SourceVariables.CommitId}` passes the exact commit to CodeBuild. `NotificationArn` sends the approval request to an SNS topic that emails the release owners. `onFailure` with `ROLLBACK` tells the Deploy stage to redeploy the artifacts of the last successful execution if it fails.

#### The buildspec that feeds the Deploy stage

```yaml
version: 0.2
phases:
  install:
    runtime-versions:
      java: corretto21
  build:
    commands:
      - echo "Building commit ${COMMIT_ID}"
      - mvn -B clean verify
      - cp target/orders-api.jar deploy/
artifacts:
  base-directory: deploy
  files:
    - appspec.yml
    - orders-api.jar
    - scripts/**/*
```

*buildspec.yml for CodeBuild. The artifact contains exactly what CodeDeploy needs: appspec.yml, the jar and the hook scripts.*

---

## 5. V1 versus V2, and Execution Modes

| Feature | V1 pipeline | V2 pipeline |
|---|---|---|
| Billing | Per active pipeline per month | Per action execution minute |
| Git triggers | Start on any push to the configured branch | Filters on branches, tags, file paths and pull requests |
| Variables | Action output variables | Also pipeline level variables set at start time |
| Execution modes | SUPERSEDED only | SUPERSEDED, QUEUED or PARALLEL |
| Stage rollback | Not available | Automatic on failure or manual with rollback-stage |

- **SUPERSEDED:** the default. A newer execution can overtake an older one waiting between stages, so only the latest change reaches the end.
- **QUEUED:** executions wait their turn and run in order. Tvisha picked this so every merged change gets its own audited release.
- **PARALLEL:** executions run independently. Useful for branch or feature pipelines, not for one shared production environment.

> 💡 **Why QUEUED for production**
> 
> In SUPERSEDED mode, a commit that was approved for release can be replaced by a newer commit nobody has looked at yet. QUEUED keeps the rule simple: what was approved is what ships, one change at a time.

---

## 6. Running, Approving and Rolling Back

![Decision flow after the build. Build passes and BuildOutput is saved to S3. Then a yellow decision: the approver clicks. If rejected, the execution stops and production is untouched, shown in grey. If approved, the Deploy stage runs CodeDeploy in batches. Then a second yellow decision: did the deploy fail? If no, the release is live and the execution Succeeded, shown in black. If yes, the stage rolls back to the last good execution.](../images/aws-codepipeline/1796023495388-498052007.png)

*An approval gate before production and an automatic rollback after it.*

Most days the pipeline starts itself on a push. You can also start it and watch it from the CLI.

```bash
aws codepipeline start-pipeline-execution --name orders-api

aws codepipeline get-pipeline-state --name orders-api \
  --query "stageStates[].[stageName,latestExecution.status]" \
  --output table
```

On the pipeline's very first run, while the release waits for approval, the table looks like this. Deploy shows None because it has never run yet.

```plaintext
---------------------------
|    GetPipelineState     |
+-----------+-------------+
|  Source   |  Succeeded  |
|  Build    |  Succeeded  |
|  Approve  |  InProgress |
|  Deploy   |  None       |
+-----------+-------------+
```

Approvals usually happen from the console link in the email, but the CLI works too. The token comes from the pipeline state.

```bash
aws codepipeline get-pipeline-state --name orders-api \
  --query "stageStates[?stageName=='Approve'].actionStates[0].latestExecution.token" \
  --output text

aws codepipeline put-approval-result \
  --pipeline-name orders-api \
  --stage-name Approve \
  --action-name ProdApproval \
  --result summary="Staging orders look normal",status=Approved \
  --token 3f1c9a2e-8b4d-4e7a-a1c5-6d2f9e0b7c48
```

Tvisha's team now releases with these steps:

1. **Merge:** a pull request lands on main and touches services/orders.
2. **Trigger:** the V2 trigger starts a queued execution with the commit ID.
3. **Build:** CodeBuild runs `mvn verify`. A failing test ends the execution right here.
4. **Approve:** the release owner checks staging and approves from the SNS email.
5. **Deploy:** CodeDeploy rolls the jar out two servers at a time.
6. **Recover:** if Deploy fails, the stage rolls back to the last good execution on its own.

---

## 7. Common Myths

**✅ Pros**

- Reality: CodePipeline orchestrates. CodeBuild builds and CodeDeploy, ECS or CloudFormation deploy.
- Reality: GitHub, GitLab and Bitbucket all work as sources through CodeConnections.
- Reality: V2 triggers can filter on branches, tags and file paths, so a monorepo does not rebuild everything.
- Reality: a manual approval waits up to 7 days, then the action fails if nobody responds.

**❌ Cons**

- Myth: CodePipeline compiles and tests your code itself.
- Myth: CodePipeline only works with repositories hosted on AWS.
- Myth: every push to the repository always starts every pipeline.
- Myth: an approval can wait forever without affecting the pipeline.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the connection in PENDING | The Source stage fails with a connection error | Finish the handshake in the console once |
| Artifact bucket in another Region | Pipeline creation or actions fail | Keep the artifact store in the pipeline's Region |
| buildspec artifacts missing appspec.yml | CodeDeploy fails to find the AppSpec file | List appspec.yml and scripts in the artifact files |
| SUPERSEDED mode for production | An approved change is replaced by an unreviewed one | Use QUEUED for shared production pipelines |
| Approving without checking staging | The gate becomes a rubber stamp | Put the dashboard link in CustomData and check it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CodePipeline? | Managed orchestrator of stages and actions, triggered by source changes, carrying artifacts through S3 |
| How do artifacts move between stages? | Output artifacts are zipped into the regional S3 artifact store and read as input by later actions |
| V1 versus V2? | Billing model, git trigger filters, pipeline variables, execution modes, stage rollback |
| How do you add a human gate? | Manual approval action with SNS notification and a 7 day timeout |
| A bad release reached prod. How does the pipeline help? | Stage rollback to the last successful execution, plus CodeDeploy alarms underneath |

#### A weak answer and a strong one

> CodePipeline is the AWS CI/CD tool. It builds and deploys your code automatically when you push.

> CodePipeline orchestrates the release. A V2 pipeline triggers on pushes to main under one path, passes SourceOutput through S3 to CodeBuild, waits for a manual approval, then calls CodeDeploy. We run it in QUEUED mode so the approved change is the one that ships, and the Deploy stage rolls back on failure.

The strong answer separates orchestration from building, shows how artifacts flow and explains a real choice the candidate made and why.

---

## 10. Try This Today

This fits within the free tier allowances if you keep it small and delete it afterwards. Allow about an hour.

- **Connect:** create a GitHub connection in the CodePipeline console and finish the handshake on a personal repository.
- **Build:** add a CodeBuild project with a buildspec that runs one test and outputs a static site folder.
- **Deploy:** use the S3 deploy action to publish that folder to a bucket with static website hosting turned on.
- **Gate it:** add a manual approval stage between Build and Deploy, push a change and approve it from the console.
- **Clean up:** delete the pipeline, the CodeBuild project, both buckets and the connection.

At the next sale, a developer merged a change with a failing test at 11:40 AM. The Build stage went red, nothing reached Approve, and production kept taking orders. Releases now take about 18 minutes and nobody copies an artifact path by hand. Tvisha spent the sale watching dashboards instead of fixing them.

---

## 11. Key Takeaways

- CodePipeline orchestrates stages and actions. Other services do the building and deploying.
- Artifacts move between actions through an S3 bucket in the pipeline's Region, so every stage uses the same build.
- V2 pipelines add git trigger filters, variables, QUEUED and PARALLEL modes and stage rollback.
- A manual approval with SNS is the simplest production gate, and it times out after 7 days.
- Keep the pipeline definition in Git so it can be reviewed and recreated.
- Next up is **Blue-Green Deployment**, which shows how to release with a full second environment and switch traffic in seconds.
