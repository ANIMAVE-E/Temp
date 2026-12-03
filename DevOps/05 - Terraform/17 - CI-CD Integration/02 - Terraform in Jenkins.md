# Terraform in Jenkins

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-in-jenkins

Charvi joined the cloud team of a general insurance company in Hyderabad. The company had run Jenkins for eight years. Every application build, test run and release went through it, with 40 agents and hundreds of jobs. Terraform was the odd one out. One senior engineer ran it by hand from a jump box, with AWS access keys exported in a shell profile.

In March that engineer went on leave for ten days. By the time they came back, 14 infrastructure change requests were waiting, including a scaling change for the claims portal before the financial year end rush. The claims team escalated twice. Charvi's manager asked a simple question: why does an application release take ten minutes through Jenkins, but an infrastructure change takes ten days through one person? Charvi took the task of putting Terraform into Jenkins, the tool everyone already trusted.

![Map of this topic. A black header node, Terraform in Jenkins, points to six parts. Jenkinsfile stages, init, plan and apply. Approval with input, named approvers only. Agents and Terraform, a label or a Docker image. AWS credentials, instance profile first. Guard rails, locks and timeouts. Interview questions, what they really ask.](../images/terraform-terraform-in-jenkins/1796031123420-292143217.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform in Jenkins Means

> 💡 **In one line**
> 
> Terraform in Jenkins means a Jenkinsfile in your infrastructure repository runs init, validate and plan on every branch, and runs apply only on the main branch after a named person approves the saved plan inside the pipeline.

Jenkins is a self hosted automation server. A **Jenkinsfile** describes the pipeline as code, usually in the *declarative* syntax, and lives in the same repository as the Terraform code. A **multibranch pipeline** job scans the repository and creates one job per branch, so each branch and pull request gets its own build.

Terraform itself does not change. Jenkins just becomes the only place that runs it, on agents you control, with credentials Jenkins hands out.

---

## 2. Why Jenkins Is Still a Sensible Home

Many teams would pick GitHub Actions for a new project. But plenty of banks, insurers and large IT services companies in India already run Jenkins, often on private networks that cloud runners cannot reach. Reusing it has real benefits.

| Need | What Jenkins already gives you |
|---|---|
| Private network access | Agents run inside your VPC or data centre |
| Credentials | Credentials store with masking in build logs |
| Approvals | The input step with a submitter list |
| Audit | Build history with who triggered and who approved |
| One at a time | disableConcurrentBuilds and the Lockable Resources plugin |
| Single sign on | The same LDAP or SSO login as other jobs |

The trade off is maintenance. Someone must patch Jenkins, its plugins and its agents. With a managed CI service that work belongs to the vendor.

---

## 3. The Pipeline Shape

![Pipeline in two rows. Top row: checkout in a multibranch job, then init and validate with a fmt check and validate, then plan saved as tfplan, highlighted in yellow. An arrow goes down to the second row: approve, only on main, using the input step, highlighted in yellow, then apply inside the lock named terraform-prod, shown in black as the final outcome.](../images/terraform-terraform-in-jenkins/1796031124613-858413604.png)

*Every branch gets a plan. Only main can reach approve and apply.*

- **Init:** downloads providers and connects to the remote backend.
- **Validate:** `terraform fmt -check` and `terraform validate` fail fast on style and syntax problems.
- **Plan:** writes the plan to a file called `tfplan` and archives a readable copy.
- **Approve:** pauses the build until someone in the allowed group clicks Apply.
- **Apply:** applies exactly the saved plan, so what was approved is what runs.

---

## 4. The Complete Jenkinsfile

This is the Jenkinsfile Charvi committed at the root of the `platform-infra` repository, with Terraform code under `infra/`. It needs two common plugins beyond the defaults: Pipeline, which most installations have, and Lockable Resources for the `lock` step.

```groovy
pipeline {
    agent { label 'terraform' }

    options {
        disableConcurrentBuilds()
        timeout(time: 60, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '30'))
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_INPUT         = '0'
        AWS_REGION       = 'ap-south-1'
    }

    stages {
        stage('Init') {
            steps {
                dir('infra') {
                    sh 'terraform version'
                    sh 'terraform init -no-color'
                }
            }
        }

        stage('Validate') {
            steps {
                dir('infra') {
                    sh 'terraform fmt -check -recursive'
                    sh 'terraform validate -no-color'
                }
            }
        }

        stage('Plan') {
            steps {
                dir('infra') {
                    script {
                        def rc = sh(script: 'terraform plan -no-color -detailed-exitcode -out=tfplan > plan.txt', returnStatus: true)
                        sh 'cat plan.txt'
                        if (rc == 1) {
                            error('terraform plan failed')
                        }
                        env.HAS_CHANGES = (rc == 2) ? 'true' : 'false'
                    }
                    archiveArtifacts artifacts: 'plan.txt'
                }
            }
        }

        stage('Approve') {
            when {
                allOf {
                    branch 'main'
                    expression { env.HAS_CHANGES == 'true' }
                }
            }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input message: 'Apply this plan to production?', ok: 'Apply', submitter: 'platform-leads'
                }
            }
        }

        stage('Apply') {
            when {
                allOf {
                    branch 'main'
                    expression { env.HAS_CHANGES == 'true' }
                }
            }
            steps {
                lock('terraform-prod') {
                    dir('infra') {
                        sh 'terraform apply -no-color tfplan'
                    }
                }
            }
        }
    }

    post {
        always {
            deleteDir()
        }
    }
}
```

*Jenkinsfile: plan on every branch, approve and apply only on main.*

#### The lines that matter

- **agent { label 'terraform' }:** runs on agents tagged `terraform`, which have a pinned Terraform version installed and an IAM role attached.
- **disableConcurrentBuilds():** stops two builds of the same branch running together. The `lock('terraform-prod')` step goes further and allows only one apply across all branches and jobs.
- **returnStatus: true:** by default a non zero exit code fails the `sh` step. Plan with `-detailed-exitcode` exits 2 when there are changes, so we capture the code ourselves instead.
- **env.HAS_CHANGES:** set inside the script block and read later by the `when` conditions, so builds with nothing to change skip approval entirely.
- **input with submitter:** only users or groups named in `submitter` can click Apply. Everyone else sees the prompt but cannot approve.
- **timeout around input:** if nobody approves within 30 minutes the build aborts. Without it, a waiting build holds its agent executor for hours.
- **deleteDir():** cleans the workspace at the end, because `tfplan` and `.terraform` can contain sensitive values.

---

## 5. Agents, Versions and AWS Credentials

#### Getting Terraform onto the agent

Charvi's agents are EC2 instances with Terraform installed by the same Ansible role that builds every agent, so the version is pinned in one place. If your Jenkins can run Docker agents, the official image works too. Its entrypoint is `terraform`, so it must be cleared for Jenkins to run shell steps:

```groovy
agent {
    docker {
        image 'hashicorp/terraform:1.17.2'
        args '--entrypoint='
        label 'docker'
    }
}
```

*Clearing the entrypoint lets Jenkins run its own commands inside the Terraform image.*

#### Credentials, best option first

Because the agents run on EC2, each has an **instance profile**, an IAM role attached to the machine. Terraform's AWS provider picks it up automatically, so no key exists anywhere. You can confirm which identity a build uses with one command in a stage:

```bash
aws sts get-caller-identity
```

*Prints the AWS identity the agent is currently using.*

```plaintext
{
    "UserId": "AROAZ3EXAMPLE7QK2M4TB:i-0c2f4b8e91d7a3561",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/jenkins-terraform-agent/i-0c2f4b8e91d7a3561"
}
```

When the agent runs outside AWS, store an access key in the Jenkins credentials store and bind it only around the steps that need it. This uses the CloudBees AWS Credentials plugin:

```groovy
withCredentials([[
    $class: 'AmazonWebServicesCredentialsBinding',
    credentialsId: 'aws-terraform-prod',
    accessKeyVariable: 'AWS_ACCESS_KEY_ID',
    secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
]]) {
    sh 'terraform apply -no-color tfplan'
}
```

*Jenkins masks these values if they ever appear in the console log.*

> **Note**
> 
> Never put keys in the Jenkinsfile, in the environment block as plain text, or in a job parameter. Anything in Git is readable by everyone who can clone the repository.

---

## 6. Reading the Console Output

This is a trimmed console log from a build on `main` that raises the claims portal's Auto Scaling group from 6 to 10 instances. IDs are from Charvi's account; yours will differ.

```plaintext
[Pipeline] { (Plan)
[Pipeline] dir
Running in /home/jenkins/workspace/platform-infra_main/infra
[Pipeline] sh
+ terraform plan -no-color -detailed-exitcode -out=tfplan
[Pipeline] sh
+ cat plan.txt
aws_lb.claims: Refreshing state... [id=arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/claims-prod/5d1e2f7a9c3b4e60]

Terraform will perform the following actions:

  # aws_autoscaling_group.claims will be updated in-place
  ~ resource "aws_autoscaling_group" "claims" {
        id               = "claims-prod-asg"
      ~ max_size         = 6 -> 10
        name             = "claims-prod-asg"
        # (24 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.

Saved the plan to: tfplan
[Pipeline] archiveArtifacts
Archiving artifacts
[Pipeline] { (Approve)
[Pipeline] input
Apply this plan to production?
Apply or Abort
```

The build now waits at the input step. The same Jenkinsfile on a feature branch ends differently, because the `when` conditions skip the last two stages:

```plaintext
[Pipeline] { (Approve)
Stage "Approve" skipped due to when conditional
[Pipeline] { (Apply)
Stage "Apply" skipped due to when conditional
[Pipeline] End of Pipeline
Finished: SUCCESS
```

![Decision on the plan exit code with -detailed-exitcode, highlighted in yellow. Exit code 0 means no changes, so approve and apply are skipped. Exit code 1 means an error, so the build fails and you read the log, shown in grey. Exit code 2 means changes, so a build on main goes to approval, shown in black.](../images/terraform-terraform-in-jenkins/1796031125636-993792585.png)

*One exit code decides whether the build stops, fails or asks for approval.*

---

## 7. Charvi's Backlog, Cleared Properly

1. **Agents:** two EC2 agents labelled `terraform`, each with the `jenkins-terraform-agent` instance profile.
2. **Job:** a multibranch pipeline on `platform-infra`, with a webhook so new branches build within a minute.
3. **Branches:** each of the 14 change requests became a branch. Every one got an archived `plan.txt` to attach to its change ticket.
4. **Review:** the change advisory board read the plans instead of a description in a ticket.
5. **Merge and approve:** after merge, a member of `platform-leads` clicked Apply. The claims scaling change went live in 12 minutes.
6. **Audit:** each build page shows the commit, the plan, who approved and when.

> 💡 **What changed**
> 
> Terraform did not change at all. What changed was the path: the code moved from one person's jump box into the same Jenkins the whole company already used, so any trained engineer could ship a change and any lead could approve it.

All 14 requests were done in two days. When the senior engineer returned, the jump box keys were deleted.

---

## 8. Common Myths

**✅ Pros**

- Reality: Jenkins with a Jenkinsfile, approvals and locks is a perfectly good Terraform pipeline.
- Reality: an EC2 instance profile gives Terraform credentials with no stored key at all.
- Reality: the input step with a submitter list is a real, audited approval gate.
- Reality: applying the saved plan file means the approved plan is exactly what runs.

**❌ Cons**

- Myth: Terraform only works properly with Terraform Cloud or GitHub Actions.
- Myth: Jenkins always needs AWS keys saved as credentials.
- Myth: approvals in Jenkins are just a comment in a ticket.
- Myth: running plan again right before apply is the same as applying the reviewed plan.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain sh for plan with -detailed-exitcode | Exit code 2 fails every build that has changes | Use returnStatus: true and check the code |
| No when condition on apply | Feature branches apply to production | Gate approve and apply on branch 'main' |
| input without a timeout | Builds wait for days and hold executors | Wrap input in a 30 minute timeout |
| input without submitter | Anyone with build access can approve | Name a group in submitter |
| apply -auto-approve after approval | A fresh plan runs that nobody reviewed | Apply the saved tfplan file |
| Keeping the workspace | Plan files and state data stay on disk | deleteDir() in post always |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you run Terraform from Jenkins? | Multibranch Jenkinsfile, init, validate, plan on all branches, approve and apply on main |
| How does the pipeline get AWS credentials? | Instance profile on EC2 agents, or withCredentials binding from the store |
| How do you add a manual approval? | input step with submitter, wrapped in timeout |
| How do you stop two applies at once? | lock step plus disableConcurrentBuilds plus backend state locking |
| Why apply a saved plan file? | What was reviewed is exactly what runs, with no new surprises |

#### A weak answer and a strong one

> We create a Jenkins job that runs terraform apply -auto-approve with the AWS keys in the environment block.

> A multibranch Jenkinsfile runs init, fmt check, validate and plan on every branch, saving the plan to a file and archiving a readable copy. On main, an input step limited to the platform leads group, wrapped in a timeout, approves that exact plan, and apply runs inside a lock so only one apply happens at a time. Credentials come from the EC2 agent's instance profile, so no key is stored. That setup cleared a 14 request backlog in two days at my last company.

The strong answer covers stages, approval, locking and credentials, and gives a number the interviewer can ask about.

---

## 11. Try This Today

Run the whole flow on your laptop for free, without any cloud account, in under an hour.

- **Start Jenkins:** with `docker run -d -p 8080:8080 --name jenkins jenkins/jenkins:lts-jdk21` and finish the setup wizard with the suggested plugins, then add Lockable Resources.
- **Install Terraform:** inside the container, or use a Docker agent with the official image as shown above.
- **Create a repository:** with an `infra/main.tf` using only the `random` provider, and the Jenkinsfile from this lesson. Remove the AWS region line.
- **Create a multibranch pipeline:** pointing at it, then push a feature branch and confirm Approve and Apply are skipped.
- **Merge to main:** and approve the input. Then rerun and confirm exit code 0 skips approval.

---

## 12. Key Takeaways

- A multibranch Jenkinsfile gives every branch a plan, and only main can approve and apply.
- Use returnStatus: true with -detailed-exitcode, because exit code 2 means changes, not failure.
- The input step needs a submitter list and a timeout to be a real approval gate.
- Prefer an instance profile on EC2 agents; otherwise bind credentials from the Jenkins store only where needed.
- Apply the saved plan file inside a lock, and clean the workspace afterwards.
- Next up is **Plan Stage**, which looks closely at what a good plan stage checks, saves and shows reviewers in any CI tool.
