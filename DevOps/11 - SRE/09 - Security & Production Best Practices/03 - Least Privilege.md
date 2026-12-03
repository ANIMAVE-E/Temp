# Least Privilege

*SRE › Security & Production Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-least-privilege

Vihaan was an SRE at an e-commerce company in Gurugram with about 1.2 million monthly shoppers. The CI system was a Jenkins server that deployed 30 services to AWS. Three years earlier, someone had created an IAM user called `jenkins-deploy`, attached `AdministratorAccess` to it because the first deploy kept failing, and saved its access key in Jenkins. It worked, so nobody touched it again.

On a Saturday night a compromised Jenkins plugin sent that key to an attacker. By Monday morning there were 60 large GPU instances mining cryptocurrency in three AWS regions the company had never used. The bill for the weekend came to about ₹14 lakh. Worse, the same key could have deleted every S3 bucket, including the database backups. The attacker simply did not bother.

The plugin was the entry point, but Vihaan knew the real damage came from one decision: a deploy job that needed to push images and update a few services had permission to do everything in the account. This lesson is about fixing that decision for good.

![Map of this topic. A black header node, Least Privilege, points to six parts. The principle: only what the job needs. Short lived credentials: OIDC instead of keys. Blast radius: Vihaan's 14 lakh rupee weekend. Finding unused access: last accessed data. Right sized policies: one repo, one service. Interview questions: what they really ask.](../images/sre-least-privilege/1796025695784-306453702.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Actually Is

> 💡 **In one line**
> 
> Least privilege means every identity, whether a person, a pipeline, a pod or a script, gets only the permissions it needs for its job, on only the resources it touches, for only as long as it needs them, and nothing more.

The principle has three dimensions, and most teams only think about the first:

- **What:** which actions are allowed. Pushing an image is not the same as deleting a repository.
- **Where:** which resources. One ECR repository, not every repository in the account.
- **When:** for how long. A one hour token is safer than a key that lives for three years.

RBAC from the previous topic is a tool. Least privilege is the goal that tells you how to use it.

---

## 2. Blast Radius: Why SREs Care

Every identity will eventually be misused, by a bug, a typo or an attacker. Least privilege does not stop that from happening. It limits how much damage it can do, which SREs call the **blast radius**.

| Identity | Typical over grant | Right sized version |
|---|---|---|
| CI/CD pipeline | AdministratorAccess with a long lived key | OIDC role that can push one image and update one service |
| Application pod | Default service account plus a node role with S3 full access | Its own service account and IAM role for one bucket prefix |
| Engineer | Standing admin in production | Read only by default, time bound elevation for incidents |
| Automation script | Root SSH key on every server | A user that can restart one systemd service with sudo |
| Monitoring agent | Write access to resources it only reads | Read only metrics and describe permissions |

Notice that none of the right sized versions slows anyone down in daily work. They only remove power nobody was using.

---

## 3. Writing a Right Sized IAM Policy

Vihaan started with the checkout service. Its pipeline had to do four things: log in to ECR, push one image, register a new task definition and update one ECS service. This is the policy that replaced `AdministratorAccess`:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "EcrLogin",
      "Effect": "Allow",
      "Action": "ecr:GetAuthorizationToken",
      "Resource": "*"
    },
    {
      "Sid": "PushCheckoutImage",
      "Effect": "Allow",
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:PutImage"
      ],
      "Resource": "arn:aws:ecr:ap-south-1:123456789012:repository/checkout-api"
    },
    {
      "Sid": "DeployCheckoutService",
      "Effect": "Allow",
      "Action": [
        "ecs:RegisterTaskDefinition",
        "ecs:DescribeTaskDefinition",
        "ecs:DescribeServices",
        "ecs:UpdateService"
      ],
      "Resource": "*",
      "Condition": {
        "StringEquals": {
          "aws:RequestedRegion": "ap-south-1"
        }
      }
    },
    {
      "Sid": "PassOnlyCheckoutRoles",
      "Effect": "Allow",
      "Action": "iam:PassRole",
      "Resource": [
        "arn:aws:iam::123456789012:role/checkout-task",
        "arn:aws:iam::123456789012:role/ecsTaskExecutionRole"
      ],
      "Condition": {
        "StringEquals": {
          "iam:PassedToService": "ecs-tasks.amazonaws.com"
        }
      }
    }
  ]
}
```

*Four statements, each with a Sid that says why it exists.*

- **EcrLogin:** `GetAuthorizationToken` does not support resource level permissions, so `*` is the only option here, and it is harmless on its own.
- **PushCheckoutImage:** upload actions only, on one repository. The pipeline cannot delete images or touch other repos.
- **DeployCheckoutService:** the task definition actions do not support resource level permissions, so the statement uses `*` with a region condition. In real use, narrow `ecs:UpdateService` further to the service ARN in its own statement.
- **PassOnlyCheckoutRoles:** `iam:PassRole` is the classic escalation path. Without this limit, a pipeline could attach an admin role to a task and act as admin.

---

## 4. Short Lived Credentials Instead of Keys

A tight policy on a key that never expires is still a key that never expires. Vihaan moved the pipeline from Jenkins to GitHub Actions with **OIDC federation**. Each job gets a token from GitHub, swaps it for temporary AWS credentials and never stores a secret.

![Top to bottom flow. A GitHub Actions job runs on a push to main in the checkout repo. It gets an OIDC token signed by GitHub that names the repo and branch. AWS STS, highlighted in yellow, checks the role trust policy. It returns temporary credentials that expire in one hour. At the bottom, in black, the job has scoped access to one ECR repo and one ECS service.](../images/sre-least-privilege/1796025696662-689365037.png)

*No access key is stored anywhere. Each job proves who it is and gets credentials for one hour.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:shopkart/checkout-api:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*The trust policy. Only the main branch of one repo can assume this role.*

```yaml
name: deploy-checkout
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/checkout-deploy
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - run: |
          docker build -t "$REGISTRY/checkout-api:$GITHUB_SHA" .
          docker push "$REGISTRY/checkout-api:$GITHUB_SHA"
        env:
          REGISTRY: ${{ steps.ecr.outputs.registry }}
      - id: render
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: ecs/checkout-api-task.json
          container-name: checkout-api
          image: ${{ steps.ecr.outputs.registry }}/checkout-api:${{ github.sha }}
      - uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render.outputs.task-definition }}
          cluster: prod-cluster
          service: checkout-api
          wait-for-service-stability: true
```

*.github/workflows/deploy.yml. The permissions block itself follows least privilege: the job can request an OIDC token and read code, nothing else.*

A branch named `test` or a forked repo produces a different `sub` claim, so STS refuses it. The `sub` condition is what makes this safe; a trust policy without it would let any repository on GitHub assume the role.

---

## 5. Finding Access Nobody Uses

Guessing what a role needs is hard. Asking AWS what it actually used is easy. IAM tracks the last time each service was accessed by a role, going back up to 400 days.

```bash
aws iam generate-service-last-accessed-details \
  --arn arn:aws:iam::123456789012:user/jenkins-deploy

aws iam get-service-last-accessed-details \
  --job-id 2c4a7f3e-9b1d-4e8a-a6f2-5d3c1b7e9a40 \
  --query 'ServicesLastAccessed[?LastAuthenticated].[ServiceNamespace, LastAuthenticated]' \
  --output text
```

*The first call starts a report and returns a JobId. The second reads it and keeps only services that were actually used.*

```plaintext
ecr     2026-09-27T21:04:11+00:00
ecs     2026-09-27T21:05:39+00:00
iam     2026-09-27T21:05:38+00:00
logs    2026-09-19T10:22:07+00:00
```

That is the shape of the output from the AWS CLI v2; your dates will differ. For Vihaan, the answer was clear: a user with access to every AWS service had used four of them in more than a year. **IAM Access Analyzer** goes further and can generate a draft policy from CloudTrail activity, and its unused access findings flag roles, keys and permissions that sit idle.

![The right sizing loop in two rows. First row: start small by granting the known minimum, run the job and note any AccessDenied errors, then add one action on one resource, highlighted in yellow. Second row: watch real use with CloudTrail and last accessed data, remove unused actions and roles, highlighted in yellow, and finally, in black, review quarterly so access stays tight.](../images/sre-least-privilege/1796025697526-51242583.png)

*Least privilege is a loop, not a one time cleanup.*

---

## 6. Least Privilege Inside the Cluster and on the Host

The same idea applies to the containers themselves. A process that runs as root with every Linux capability turns one bug into a full node compromise. This is how Vihaan's team now ships every pod:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: checkout-api
  namespace: checkout
spec:
  serviceAccountName: checkout-api
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: checkout-api
      image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:3.8.1
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop: ["ALL"]
```

*In real use this goes in the Deployment pod template. The Pod Security Admission restricted profile requires most of these fields.*

- **Own service account:** never the namespace default, so RBAC and cloud roles can be scoped to this app only.
- **automountServiceAccountToken: false:** the app never calls the Kubernetes API, so it should not carry a token for it.
- **runAsNonRoot and drop ALL:** the process runs as a normal user with no extra kernel powers.
- **readOnlyRootFilesystem:** an attacker cannot drop tools into the container's file system.

On plain Linux servers, the rule is the same: automation gets a dedicated user and a sudoers entry for exactly the commands it runs, such as `/usr/bin/systemctl restart checkout`, instead of root SSH access.

---

## 7. Vihaan's Rollout, Step by Step

Vihaan did not fix all 30 services in one weekend. The team followed the same order for each one.

1. **Inventory identities.** List every IAM user, role, service account and SSH key with an owner and a purpose.
2. **Kill long lived keys first.** Move pipelines to OIDC and workloads to IRSA or EKS Pod Identity.
3. **Pull usage data.** Use last accessed details and Access Analyzer to see what each identity really does.
4. **Write the small policy** and run it in staging until the deploy passes with no AccessDenied.
5. **Switch production** and keep the old role disabled, not deleted, for one week as a rollback.
6. **Review every quarter** and remove anything unused for 90 days.

Four months later, the security team ran a red team exercise and planted a malicious step in the checkout pipeline. It got valid AWS credentials, exactly as the old plugin had. This time those credentials could push images to one repository and update one service for one hour. They could not start a single EC2 instance or read a single S3 bucket. The exercise report ended in one line: *contained, no impact.*

> 💡 **The mindset shift**
> 
> Ask "what is the worst thing this identity could do if it were stolen right now?" for every role you own. If the answer scares you, the role is too big, no matter how much you trust the people using it.

---

## 8. Common Myths

**✅ Pros**

- Reality: least privilege is about stolen credentials and bugs, not about distrusting colleagues.
- Reality: usage data and Access Analyzer make right sizing a few hours of work per role.
- Reality: tight roles reduce incidents, because fewer things can be broken by accident.
- Reality: internal tools are prime targets, since attackers move sideways from them.

**❌ Cons**

- Myth: least privilege means we do not trust our engineers.
- Myth: finding the minimum permissions takes weeks of trial and error.
- Myth: tight permissions will slow down every deploy and incident.
- Myth: internal systems do not need strict permissions.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Attaching AdministratorAccess to get unblocked | The temporary fix becomes permanent | Read the AccessDenied message and add that one action |
| Using Resource "*" everywhere | One app can touch every bucket or repo | Name exact ARNs wherever the action supports it |
| Allowing iam:PassRole on any role | A pipeline can pass an admin role and escalate | Limit PassRole to named roles and one service |
| Sharing one role across many services | One compromise reaches all of them | One role per service and per environment |
| Never removing old permissions | Access only grows over the years | Review last accessed data every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is least privilege? | Only needed actions, on needed resources, for the needed time, for every identity |
| How do you find the minimum permissions? | Start small, read AccessDenied, use last accessed data and Access Analyzer |
| Why is iam:PassRole dangerous? | It lets an identity hand a stronger role to a service and escalate |
| How should CI authenticate to AWS? | OIDC federation with a sub condition, no stored keys |
| What does least privilege look like in a pod? | Own service account, no token if unused, non root, dropped capabilities |

#### A weak answer and a strong one

> Least privilege means giving users only the access they need. We follow it by not giving admin to interns.

> Least privilege covers what, where and when for every identity, not just people. I moved a Jenkins pipeline with AdministratorAccess and a three year old key to GitHub OIDC with a role that pushes one ECR image and updates one ECS service. Last accessed data showed it used four services out of hundreds. A later red team test got those credentials and could do nothing else.

---

## 11. Try This Today

Do this in a free tier AWS account in about 30 minutes. None of these steps costs money.

- **Check a role:** in the IAM console, open any role and look at the *Last accessed* tab to see which services it really used.
- **Run the CLI:** use the two `last-accessed-details` commands from section 5 on the same role.
- **Enable Access Analyzer:** create an external access analyzer for your account and read the findings it lists for shared resources.
- **Shrink one policy:** write a policy that can read only one S3 prefix, then test it with the IAM policy simulator before attaching it.

---

## 12. Key Takeaways

- Least privilege limits what, where and when for every identity: people, pipelines, pods and scripts.
- Its real job is shrinking the blast radius of bugs, typos and stolen credentials.
- Replace long lived keys with OIDC, IRSA or EKS Pod Identity and short lived credentials.
- Use last accessed data and IAM Access Analyzer to find and remove permissions nobody uses.
- Watch iam:PassRole and wildcards, and run pods as non root with their own service account.
- Next up is **Backup & Restore**, which covers what to do when, despite every guardrail, data is lost and you need it back fast.
