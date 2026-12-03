# CodeCommit

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-codecommit

Aarav was the only DevOps engineer at a health insurance startup in Pune with 38 developers. The code lived on a Git hosting site that sat completely outside AWS, with its own logins, its own teams and its own idea of who could see what. Every time someone left the company, Aarav had to remember to remove them in two places. One afternoon an internal check found that a contractor who had left 23 days earlier could still clone the claims service, which held the logic for paying out lakhs of rupees every day.

A week later the insurance regulator's audit team asked a simple question: give us a list of everyone who pushed code to the claims service in the last 90 days, with timestamps. The AWS side was easy because CloudTrail had everything. The Git side took Aarav three days of exporting logs and matching usernames to real people by hand. The company was already paying for AWS, already used IAM Identity Center for every console login, and already had CloudTrail turned on. Aarav started to wonder why source code was the one thing living outside all of that.

![Map of this topic. A black header node reads CodeCommit and points to a dashed box with six parts in two columns. Managed Git on AWS, private repos with IAM access. Branch protection, approval rules and deny policies. Three ways to connect, HTTPS, SSH and git-remote-codecommit. Audit and pipelines, CloudTrail and EventBridge. Hands on commands, create, clone and migrate. Interview questions, what they really ask.](../images/aws-codecommit/1796033636298-561640290.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CodeCommit Actually Is

> 💡 **In one line**
> 
> AWS CodeCommit is a fully managed, private Git hosting service inside your AWS account, where every clone, push and merge is allowed or denied by IAM and recorded by CloudTrail.

CodeCommit speaks normal Git. Developers still run `git clone`, `git commit` and `git push`. The difference is the remote: instead of a third party server with its own user database, the repository is an AWS resource with an ARN, living in one Region, encrypted at rest with AWS KMS, and controlled by the same IAM policies you write for S3 buckets or EC2 instances.

There are no servers to patch and no storage to size. You also get pull requests, comments, approval rules and triggers. What you do not get is the huge ecosystem of a platform like GitHub or GitLab: no built in issue tracker, no marketplace of apps, no hosted CI runners. That trade off is the heart of every decision about CodeCommit.

> **Note**
> 
> A little history matters here. In July 2024 AWS stopped onboarding new customers to CodeCommit, and many teams migrated away. In November 2025 AWS reversed that decision and opened CodeCommit to new customers again. If you read an older blog post saying it is closed, check the current AWS documentation before you decide.

---

## 2. Where CodeCommit Fits in AWS CI/CD

This module builds a full pipeline out of AWS services. CodeCommit is the source stage, the place every change starts.

| Service | Job in the pipeline | Covered in |
|---|---|---|
| CodeCommit | Stores the Git repository and starts the pipeline on a push | This topic |
| CodeBuild | Runs tests, builds artifacts and container images | Next topic |
| CodeDeploy | Rolls the new version onto EC2, ECS or Lambda | Later in this module |
| CodePipeline | Connects the stages and moves artifacts between them | Later in this module |

CodePipeline can also pull source from GitHub, GitLab or Bitbucket through a CodeConnections connection, so CodeCommit is a choice, not a requirement. Teams pick it when keeping everything inside one AWS account and one identity system matters more than ecosystem features.

---

## 3. Three Ways to Connect

Because the remote is an AWS resource, Git needs some way to prove who you are. CodeCommit supports three, and picking the right one saves a lot of pain.

![How a push is authorised, top to bottom. A developer runs git push from a laptop or CI runner. Three arrows go to three connection methods side by side: HTTPS Git credentials, a per IAM user password. SSH key, a public key uploaded to the IAM user. And git-remote-codecommit, temporary role credentials, highlighted in yellow. All three arrows join at IAM checks the policy, asking whether codecommit:GitPush is allowed, also yellow. Then the repository, encrypted with KMS. At the bottom a black box says CloudTrail records it: who, what and when.](../images/aws-codecommit/1796033637371-308985928.png)

*Every method ends at the same IAM check. Only the way you prove your identity changes.*

| Method | How it authenticates | Best for | Watch out for |
|---|---|---|---|
| HTTPS Git credentials | Username and password generated for an IAM user | Simple setups, IDEs that only know passwords | Needs long lived IAM users, which many companies ban |
| SSH | Your public key uploaded to an IAM user; the SSH key ID is the username | Developers used to SSH remotes | Also tied to IAM users, and keys get forgotten |
| git-remote-codecommit | Uses your AWS CLI profile, including SSO and assumed roles | Teams on IAM Identity Center, CI runners with roles | Needs Python and pip on each machine |

Aarav's company had no IAM users at all, only Identity Center logins, so the answer was **git-remote-codecommit**. It adds a `codecommit::` URL scheme to Git that signs every request with the same short lived credentials the AWS CLI already has.

---

## 4. Creating and Cloning a Repository

Create the repository with the AWS CLI. The outputs below are from the AWS CLI v2 against the Mumbai Region, ap-south-1; your account ID and names will differ.

```bash
aws codecommit create-repository \
  --repository-name claims-api \
  --repository-description "Claims service for the mobile app" \
  --tags team=claims,env=prod \
  --region ap-south-1 \
  --query "repositoryMetadata.[cloneUrlHttp,cloneUrlSsh]" \
  --output text
```

*Creates a private repository and prints only its two clone URLs.*

```plaintext
https://git-codecommit.ap-south-1.amazonaws.com/v1/repos/claims-api	ssh://git-codecommit.ap-south-1.amazonaws.com/v1/repos/claims-api
```

Now clone it with git-remote-codecommit. The URL format is `codecommit::REGION://PROFILE@REPOSITORY`. The profile part is optional if your default profile already points at the right account.

```bash
pip install git-remote-codecommit
aws sso login --profile claims-dev
git clone codecommit::ap-south-1://claims-dev@claims-api
cd claims-api
git remote -v
```

*Install the helper once, log in with your SSO profile, then clone like any other remote.*

```plaintext
Cloning into 'claims-api'...
warning: You appear to have cloned an empty repository.
origin	codecommit::ap-south-1://claims-dev@claims-api (fetch)
origin	codecommit::ap-south-1://claims-dev@claims-api (push)
```

If you must use the plain HTTPS URL with IAM roles instead, the AWS CLI ships a credential helper. You set it once with `git config --global credential.helper '!aws codecommit credential-helper $@'` and `git config --global credential.UseHttpPath true`.

---

## 5. Protecting the Main Branch

CodeCommit protects branches with two separate tools. Beginners usually know only one of them.

#### Tool one: an IAM deny policy

To stop anyone pushing straight to `main`, attach a deny policy to the developer role. The `codecommit:References` condition key matches the branch, and the `Null` check makes sure the deny still applies when a request carries no reference.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Action": [
        "codecommit:GitPush",
        "codecommit:DeleteBranch",
        "codecommit:PutFile",
        "codecommit:MergeBranchesByFastForward",
        "codecommit:MergeBranchesBySquash",
        "codecommit:MergeBranchesByThreeWay"
      ],
      "Resource": "arn:aws:codecommit:ap-south-1:123456789012:claims-api",
      "Condition": {
        "StringEqualsIfExists": {
          "codecommit:References": ["refs/heads/main"]
        },
        "Null": {
          "codecommit:References": "false"
        }
      }
    }
  ]
}
```

*deny-direct-main.json, attached to the ClaimsDevelopers permission set. Merging an approved pull request uses the separate MergePullRequest actions, which this policy leaves allowed.*

#### Tool two: approval rules

An approval rule template says how many approvals a pull request into a branch needs, and from whom. You create the template once and attach it to many repositories.

```json
{
  "Version": "2018-11-08",
  "DestinationReferences": ["refs/heads/main"],
  "Statements": [
    {
      "Type": "Approvers",
      "NumberOfApprovalsNeeded": 1,
      "ApprovalPoolMembers": [
        "arn:aws:sts::123456789012:assumed-role/ClaimsReviewers/*"
      ]
    }
  ]
}
```

*rule.json. The pool member pattern allows anyone who assumed the ClaimsReviewers role.*

```bash
aws codecommit create-approval-rule-template \
  --approval-rule-template-name main-needs-one-review \
  --approval-rule-template-content file://rule.json

aws codecommit associate-approval-rule-template-with-repository \
  --approval-rule-template-name main-needs-one-review \
  --repository-name claims-api

aws codecommit create-pull-request \
  --title "Add OTP check to claim submit" \
  --targets repositoryName=claims-api,sourceReference=feature/claim-otp,destinationReference=main \
  --query "pullRequest.[pullRequestId,pullRequestStatus]" \
  --output text
```

*Create the template, attach it to the repository, then open a pull request.*

```plaintext
17	OPEN
```

Pull request 17 now shows a rule that is not yet satisfied. Until one reviewer approves it, the merge button in the console stays disabled and the merge APIs refuse it.

![Flow of a change into main, in two rows. Top row: push feature branch feature/claim-otp, then a pull request from feature into main, then an approval rule where one reviewer must approve, in yellow. Bottom row: merge into main, where direct pushes are denied, then an EventBridge event for a repository state change, in yellow, then a black box where CodePipeline starts the build and deploy.](../images/aws-codecommit/1796033638461-905298251.png)

*A deny policy blocks shortcuts, the approval rule forces review, and the merge itself starts the pipeline.*

---

## 6. Events, Triggers and the Audit Trail

Every change to a repository emits an Amazon EventBridge event of type *CodeCommit Repository State Change*. CodePipeline uses exactly this event to start when `main` moves, so there is no polling. You can also write your own EventBridge rules, for example to post a Slack message through AWS Chatbot when someone deletes a branch.

Older repositories may use **triggers** instead, configured with `aws codecommit put-repository-triggers`, which send push events to an SNS topic or a Lambda function. They still work, but EventBridge is the more flexible choice for new setups.

The audit part is what won Aarav the argument. CodeCommit Git operations such as `GitPush` and `GitPull` show up in CloudTrail like any other API call.

```bash
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=EventName,AttributeValue=GitPush \
  --start-time 2026-11-01T00:00:00Z \
  --max-results 3 \
  --query "Events[].[EventTime,Username,EventName]" \
  --output text
```

*Lists recent pushes in the current Region with the time and the identity that did it.*

```plaintext
2026-11-28T16:42:09+05:30	sneha.k	GitPush
2026-11-28T11:05:51+05:30	rohit.m	GitPush
2026-11-27T19:23:37+05:30	aarav.d	GitPush
```

Event history keeps 90 days. For longer retention, send a trail to S3 or use CloudTrail Lake and query it with SQL.

---

## 7. Aarav's Migration, Done Properly

Here is how Aarav moved the claims service and 11 other repositories in one weekend without losing a single branch or tag.

1. **Freeze pushes:** announce a two hour window and make the old repositories read only.
2. **Create the repositories:** one `aws codecommit create-repository` per service, all tagged by team.
3. **Mirror the history:** clone each repository with `--mirror` and push all branches and tags to CodeCommit.
4. **Lock down main:** attach the deny policy to the developer permission set and the approval rule template to every repository.
5. **Rewire the pipelines:** point each CodePipeline source stage at the new repository and branch `main`.
6. **Remove old access:** once the team confirms clones work, archive the old repositories and close the outside accounts.

```bash
git clone --mirror https://github.com/acme-health/claims-api.git
cd claims-api.git
git push codecommit::ap-south-1://claims-dev@claims-api --all
git push codecommit::ap-south-1://claims-dev@claims-api --tags
```

*A bare mirror clone keeps every branch and tag. Pushing --all and then --tags copies them to CodeCommit.*

```plaintext
Enumerating objects: 18734, done.
Counting objects: 100% (18734/18734), done.
Delta compression using up to 8 threads
Compressing objects: 100% (6120/6120), done.
Writing objects: 100% (18734/18734), 41.82 MiB | 6.95 MiB/s, done.
Total 18734 (delta 11906), reused 18734 (delta 11906), pack-reused 0
To codecommit::ap-south-1://claims-dev@claims-api
 * [new branch]      main -> main
 * [new branch]      release/2026.11 -> release/2026.11
```

Offboarding became one step. When a developer leaves, HR disables the Identity Center user and every repository is closed to them at the same moment. The next audit request took Aarav 20 minutes: one CloudTrail Lake query and a CSV export. The contractor problem simply cannot happen again, because there is no second user list to forget.

> 💡 **What changed**
> 
> Git itself did not change at all. What changed was that source code joined the same identity, permission and audit system as everything else in the AWS account, so one place controls who can touch it.

---

## 8. Common Myths

**✅ Pros**

- Reality: CodeCommit is plain Git, so any Git client, IDE or script works with it.
- Reality: AWS opened CodeCommit to new customers again in November 2025, so check today's docs, not old blog posts.
- Reality: approval rules plus an IAM deny on refs/heads/main give real branch protection.
- Reality: CodePipeline works with GitHub, GitLab and Bitbucket too, so CodeCommit is optional.

**❌ Cons**

- Myth: CodeCommit needs a special AWS Git client.
- Myth: CodeCommit is shut down and nobody can use it.
- Myth: CodeCommit has no way to protect a branch.
- Myth: you must use CodeCommit to use AWS CI/CD services.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating IAM users just for Git access | Long lived keys and passwords leak and never expire | Use git-remote-codecommit with SSO or roles |
| Deny policy without the Null condition | Some requests with no reference slip past the deny | Add the Null check on codecommit:References |
| Cloning from the wrong Region | Repository not found, even though it exists | Match the Region in the URL to where you created it |
| Mac keychain caching HTTPS passwords | 403 errors an hour after a clone works | Switch to git-remote-codecommit or remove the cached entry |
| Storing large binaries in Git | Clones get slow and pushes hit size limits | Keep build outputs and media in S3 |

---

## 10. Interview Questions on This Topic

It comes up whenever an interviewer asks you to design a pipeline on AWS.

| Question | What a strong answer includes |
|---|---|
| Why choose CodeCommit over GitHub? | IAM based access, CloudTrail audit, KMS encryption, one identity system; trade off is a smaller ecosystem |
| How do developers authenticate? | HTTPS Git credentials, SSH keys on IAM users, or git-remote-codecommit with roles and SSO |
| How do you stop direct pushes to main? | IAM deny with the codecommit:References condition plus an approval rule template |
| How does a push start a pipeline? | EventBridge repository state change event that CodePipeline listens for |
| How do you migrate from another Git host? | Mirror clone, push all branches and tags, then rewire pipelines and access |

#### A weak answer and a strong one

> CodeCommit is AWS's version of GitHub. It stores code and is secure because it is on AWS.

> CodeCommit is managed Git inside the AWS account, so repository access is just IAM. We used git-remote-codecommit with Identity Center so nobody had Git passwords, blocked direct pushes to main with an IAM deny on codecommit:References, and required one approval through a rule template. Every push landed in CloudTrail, which turned a three day audit into a 20 minute query. The trade off is fewer integrations than GitHub, so we kept issue tracking in Jira.

The strong answer shows the real mechanism, names the trade off honestly and gives one measurable result.

---

## 11. Try This Today

This costs nothing. CodeCommit's free tier covers 5 active users a month, which is plenty for a personal lab.

- **Create:** run `aws codecommit create-repository --repository-name lab-repo` in your own account.
- **Connect:** `pip install git-remote-codecommit`, then `git clone codecommit::ap-south-1://lab-repo` using your usual CLI profile.
- **Push:** add a README, commit it and push it to `main`.
- **Protect:** create a one approval rule template for `refs/heads/main`, attach it, and open a pull request from a feature branch.
- **Audit:** run the `cloudtrail lookup-events` command from section 6 and find your own push.
- **Clean up:** delete the repository with `aws codecommit delete-repository --repository-name lab-repo`.

---

## 12. Key Takeaways

- CodeCommit is managed, private Git where IAM decides access and CloudTrail records every push.
- git-remote-codecommit is the cleanest way to connect when your team uses SSO or roles.
- Protect main with both an IAM deny on codecommit:References and an approval rule template.
- Repository events go to EventBridge, which is how CodePipeline starts without polling.
- The trade off against GitHub or GitLab is a smaller ecosystem in exchange for one identity and audit system.
- Next up is **CodeBuild**, which takes the code you just pushed and turns it into tested, packaged artifacts without a build server to look after.
