# Jenkinsfile

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jenkinsfile

Charvi ran the build and release setup for a retail chain headquartered in Chennai, with 120 stores and an online storefront that did a third of its yearly sales in the festive season. There were 37 Jenkins pipelines. Every one of them had been written straight into the Pipeline script box on the job configuration page. The code lived only inside the Jenkins controller's disk.

On the Monday of the Diwali sale week, that disk failed. The last copy of the Jenkins home folder was three weeks old. For two days nobody could ship a fix, while Charvi and two developers rebuilt pipelines from memory, old screenshots and chat messages. Some steps they never did recover, such as a database migration check that someone had added and told nobody about. When things were stable again, Charvi wrote one rule on the team wiki: every pipeline lives in a **Jenkinsfile** in Git, or it does not exist.

![Map of this topic. A black header node says Jenkinsfile and points to six parts in a dashed box. In yellow: pipeline in Git, reviewed like code, and multibranch and PRs, one job per branch. In white: how Jenkins finds it, job types and Script Path, jobs as code with JCasC and Job DSL, and shared libraries for short Jenkinsfiles. In grey: interview questions, what they really ask.](../images/ci-cd-jenkinsfile/1796023511556-439305735.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Jenkinsfile Is

> 💡 **In one line**
> 
> A Jenkinsfile is a plain text file, committed to the same Git repository as the application, that holds the Jenkins pipeline definition in Declarative or Scripted syntax, so the build is versioned, reviewed and recovered exactly like the code it builds.

By convention the file is called `Jenkinsfile`, with a capital J and no extension, and sits in the root of the repository. The content is the pipeline you learned in the last two topics. The difference is where it lives. Instead of a text box inside Jenkins, it is a file next to `package.json` or `pom.xml`, changed through pull requests like everything else.

This is what people mean by **pipeline as code**. Jenkins becomes a runner that reads instructions from Git, rather than the place where instructions are stored.

---

## 2. Why the Pipeline Belongs in Git

|  | Pipeline script in the Jenkins UI | Jenkinsfile in Git |
|---|---|---|
| History | Only with extra plugins, often missing | Every change has an author, date and message |
| Review | Anyone with job access edits it live | Changes go through pull requests |
| Branches | One script for all branches | Each branch carries its own version |
| Disaster recovery | Lost if JENKINS_HOME is lost | Clone the repository and you have it back |
| Rollback | Copy old text from somewhere | git revert |
| Testing changes | Edit production job and hope | Try it on a feature branch first |

The branch row matters more than it first appears. A developer adding a new test stage changes the Jenkinsfile on their feature branch. That branch builds with the new stage, while `main` keeps building with the old one until the pull request merges. Pipeline changes get the same safety as code changes.

---

## 3. How Jenkins Finds the File

Jenkins needs a job that points at the repository. There are three common job types, and all of them read a Jenkinsfile.

| Job type | What it does | Good for |
|---|---|---|
| Pipeline, with Pipeline script from SCM | Reads the Jenkinsfile from one repository and one branch | A single long lived branch or a scheduled job |
| Multibranch Pipeline | Scans a repository and creates a job for every branch and pull request with a Jenkinsfile | Most application repositories |
| Organization Folder | Scans a whole GitHub organisation or Bitbucket project and creates a multibranch job per repository | Companies with dozens of repositories |

Every type has a **Script Path** setting, which defaults to `Jenkinsfile`. In a monorepo you can point different jobs at `services/billing/Jenkinsfile` and `services/search/Jenkinsfile`. With the *Lightweight checkout* option, Jenkins fetches only the Jenkinsfile first, then the pipeline's own `checkout scm` fetches the full repository on the agent.

![How a Jenkinsfile gets run, top to bottom. A developer pushes a branch or pull request. A webhook from the Git server notifies Jenkins. The multibranch scan looks for a Jenkinsfile, highlighted in yellow. A branch job is created or updated. At the bottom, in black, the pipeline runs from that branch's own file.](../images/ci-cd-jenkinsfile/1796023512503-726933568.png)

*Each branch runs the Jenkinsfile it contains, not a copy stored in Jenkins.*

---

## 4. A Jenkinsfile in a Real Repository

Here is the layout of Charvi's storefront repository after the move. The Jenkinsfile sits at the root, and anything longer than a couple of lines lives in a script it calls.

```plaintext
storefront-web/
├── Jenkinsfile
├── package.json
├── package-lock.json
├── scripts/
│   └── deploy.sh
└── src/
```

```groovy
pipeline {
    agent {
        docker {
            image 'node:22-alpine'
            label 'docker'
        }
    }

    options {
        timeout(time: 20, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '15'))
    }

    stages {
        stage('Install') {
            steps {
                sh 'npm ci'
            }
        }
        stage('Test') {
            steps {
                sh 'npm test'
            }
            post {
                always {
                    junit 'reports/junit.xml'
                }
            }
        }
        stage('Build') {
            steps {
                sh 'npm run build'
            }
        }
        stage('Deploy to staging') {
            when {
                branch 'main'
            }
            steps {
                withCredentials([string(credentialsId: 'staging-deploy-token', variable: 'DEPLOY_TOKEN')]) {
                    sh './scripts/deploy.sh staging'
                }
            }
        }
    }
}
```

*The storefront Jenkinsfile. It needs the Docker Pipeline plugin for the docker agent and agents labelled `docker`.*

- **agent docker:** runs every stage inside a `node:22-alpine` container on an agent with Docker, so no agent needs Node.js installed. The Node version is in the file and changes through a pull request.
- **npm ci and npm test:** the same commands developers run. The project's test script writes a JUnit XML report to `reports/junit.xml`.
- **withCredentials:** pulls a Secret text credential into `DEPLOY_TOKEN` only for that block. The token stays in the Jenkins credentials store, never in the file.
- **scripts/deploy.sh:** holds the real deploy logic. Short Jenkinsfiles that call scripts are easier to test locally and easier to move to another CI tool later.

> **Note**
> 
> Before pushing a change, check it with the Declarative linter from the previous topic, or open a pull request and let the PR build prove it. For quick experiments, Replay on an earlier build lets you edit and rerun the Jenkinsfile once without a commit.

---

## 5. Multibranch Pipelines and Pull Requests

Charvi set up every repository as a Multibranch Pipeline. When Jenkins scans the repository, it lists branches, checks each for a Jenkinsfile and schedules builds where something changed. On a recent Jenkins LTS controller the scan log looks like this; your timestamps, commits and branch names will differ.

```plaintext
Started by user charvi
[Tue Nov 24 11:02:14 IST 2026] Starting branch indexing...
 > git ls-remote --symref -- https://github.com/example-retail/storefront-web.git # timeout=10
Checking branches...
  Checking branch main
      'Jenkinsfile' found
    Met criteria
No changes detected: main (still at 9c1e4b27d0a35f6e8b2c4d1a7f90e3b5c6d8a214)
  Checking branch feature/upi-retry
      'Jenkinsfile' found
    Met criteria
Scheduled build for branch: feature/upi-retry
Processed 2 branches
[Tue Nov 24 11:02:16 IST 2026] Finished branch indexing. Indexing took 2.1 sec
Finished: SUCCESS
```

Inside a multibranch build, Jenkins sets environment variables your Jenkinsfile can use.

| Variable | Set when | Example value |
|---|---|---|
| BRANCH_NAME | Always in multibranch jobs | main, feature/upi-retry, PR-42 |
| CHANGE_ID | Only for pull request builds | 42 |
| CHANGE_TARGET | Only for pull request builds | main |
| CHANGE_BRANCH | Only for pull request builds | feature/upi-retry |
| BUILD_NUMBER | Every build, counted per branch job | 17 |

Conditions like `when { branch 'main' }` and `when { changeRequest() }` rely on these values. Pull request discovery needs a branch source plugin such as GitHub Branch Source or Bitbucket Branch Source. Add a webhook from the Git server so builds start within seconds instead of waiting for a periodic scan.

---

## 6. Defining the Jobs as Code Too

A Jenkinsfile in Git saves the pipeline, but the job that points at the repository still lives in Jenkins. Charvi closed that gap with the Configuration as Code plugin, usually called JCasC, plus the Job DSL plugin. The jobs are now a YAML file in an infrastructure repository.

```yaml
jobs:
  - script: |
      multibranchPipelineJob('storefront-web') {
        branchSources {
          git {
            id('storefront-web')
            remote('https://github.com/example-retail/storefront-web.git')
            credentialsId('github-readonly')
          }
        }
        factory {
          workflowBranchProjectFactory {
            scriptPath('Jenkinsfile')
          }
        }
        orphanedItemStrategy {
          discardOldItems {
            numToKeep(10)
          }
        }
      }
```

*A JCasC `jobs` entry that creates the storefront multibranch job with Job DSL. It needs the Configuration as Code, Job DSL and Git plugins.*

- **branchSources git:** the repository URL and a read only credential ID that already exists in Jenkins.
- **scriptPath:** where to find the Jenkinsfile in each branch.
- **orphanedItemStrategy:** keeps at most 10 old branch jobs after their branches are deleted, so Jenkins does not fill with dead jobs.

With the Jenkinsfiles in application repositories and the job definitions in YAML, the Jenkins home folder holds only build history and secrets. Rebuilding the controller becomes a known, repeatable step instead of a two day scramble.

---

## 7. Shared Libraries: Keeping 37 Jenkinsfiles Short

Once every repository had a Jenkinsfile, Charvi noticed that 22 of them were near copies of the same Node.js pipeline. Fixing a timeout meant 22 pull requests. Jenkins shared libraries solve this. A library is a Git repository with a `vars` folder, and each file there becomes a step any Jenkinsfile can call.

```groovy
def call(Map config = [:]) {
    pipeline {
        agent {
            docker {
                image "node:${config.nodeVersion ?: '22'}-alpine"
                label 'docker'
            }
        }
        options {
            timeout(time: 20, unit: 'MINUTES')
        }
        stages {
            stage('Install') {
                steps {
                    sh 'npm ci'
                }
            }
            stage('Test') {
                steps {
                    sh 'npm test'
                }
            }
            stage('Build') {
                steps {
                    sh 'npm run build'
                }
            }
        }
    }
}
```

*`vars/nodeService.groovy` in the retail-pipeline-lib repository. A whole Declarative pipeline lives inside the `call` method.*

```groovy
@Library('retail-pipeline-lib@v2.3.0') _
nodeService(nodeVersion: '22')
```

*The entire Jenkinsfile of a standard Node.js repository after the change. The trailing underscore is required when the annotation is not attached to an import.*

![Shared library flow. Two repositories at the top, storefront-web and inventory-api, each with a two line Jenkinsfile. Both point to a yellow node, @Library loads retail-pipeline-lib v2.3.0. That leads to vars/nodeService.groovy, the shared pipeline. At the bottom, in black, the same standard pipeline in every repository.](../images/ci-cd-jenkinsfile/1796023513286-168801293.png)

*Twenty two repositories, one pipeline definition, pinned to a version tag.*

An admin registers the library under Manage Jenkins, System, in the Global Trusted Pipeline Libraries section. Trusted libraries run outside the Groovy sandbox, so only a small group should be able to merge into that repository. Pinning `@v2.3.0` means a library change reaches a repository only when its Jenkinsfile asks for the new version.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming the file jenkinsfile or Jenkinsfile.groovy | The default Script Path does not match and no branch job appears | Use Jenkinsfile exactly, or set Script Path |
| Putting tokens or passwords in the file | Every clone of the repository leaks the secret | Use credentials and withCredentials |
| Hundreds of lines of shell inside sh blocks | Hard to test locally and hard to read in review | Move logic into scripts the Jenkinsfile calls |
| Loading a shared library from its default branch | One library merge changes every pipeline at once | Pin a tag such as @v2.3.0 |
| Keeping job configuration only in the UI | Jobs vanish with the controller disk | Define jobs with JCasC and Job DSL |
| No webhook on the repository | Builds wait for periodic scans | Add a webhook from the Git server |

---

## 9. Common Myths

**✅ Pros**

- Reality: a Jenkinsfile can hold Declarative or Scripted syntax; it is a location, not a syntax.
- Reality: Jenkins must back up build history and credentials, but pipelines and jobs can be rebuilt from Git.
- Reality: each branch builds with its own Jenkinsfile, so pipeline changes can be tested safely.
- Reality: shared libraries keep most Jenkinsfiles down to a few lines.

**❌ Cons**

- Myth: Jenkinsfile is a third syntax, separate from Declarative and Scripted.
- Myth: with Jenkinsfiles in Git, the Jenkins controller needs no backup at all.
- Myth: a pipeline change goes live for all branches the moment it is pushed.
- Myth: every repository needs its own long, hand written pipeline.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Jenkinsfile and why use one? | Pipeline as code in the repository; history, review, branch versions, recovery |
| How does Jenkins find it? | Pipeline from SCM, Multibranch, Organization Folder; Script Path default Jenkinsfile |
| How do you build pull requests? | Multibranch with a branch source plugin, webhooks, CHANGE_ID and changeRequest() |
| How do you avoid copy paste across 30 repos? | Shared library with vars steps, pinned versions, trusted library access control |
| How do you keep secrets out? | Credentials store, withCredentials, masked logs, no secrets in Git |

#### A weak answer and a strong one

> A Jenkinsfile is the file where we write the Jenkins pipeline. It is in Groovy.

> A Jenkinsfile keeps the pipeline in the application's Git repository, so it has history, goes through review and each branch builds with its own version. We use Multibranch jobs with webhooks for branches and pull requests, JCasC with Job DSL for the job definitions and a shared library pinned to a tag, so most Jenkinsfiles are two lines. After a controller disk failure we rebuilt 37 pipelines in under an hour from Git.

---

## 11. How Charvi's Story Ended, and Your Turn

Three months later Charvi ran a planned recovery drill. A fresh Jenkins controller came up from a container image with the JCasC file, Job DSL created all 37 multibranch jobs, and each job found its Jenkinsfile in Git. Only the credentials had to be restored from the encrypted backup. The whole drill took 40 minutes, against two days during the Diwali sale week. The lost database migration check came back too, this time as a reviewed stage in the shared library.

> 💡 **What changed**
> 
> Jenkins stopped being the only place where the build was written down. Git became the source of truth, and Jenkins became a runner that can be replaced.

#### Try This Today

This takes about 30 minutes on a free local Jenkins in Docker and a free GitHub account.

1. Create a public repository with a `Jenkinsfile` at the root holding a small Declarative pipeline that runs `sh 'echo hello from $BRANCH_NAME'`.
2. In Jenkins, create a Multibranch Pipeline item, add a Git branch source with your repository URL and keep Script Path as `Jenkinsfile`.
3. Click Scan Multibranch Pipeline Now and read the scan log for the 'Jenkinsfile' found lines.
4. Create a branch called `feature/test-stage`, add a new stage there only, push and scan again.
5. Compare the two branch jobs and confirm that only the feature branch shows the new stage.

---

## 12. Key Takeaways

- A Jenkinsfile is the pipeline definition stored in the application's Git repository, in Declarative or Scripted syntax.
- Storing it in Git gives history, review, per branch versions and fast recovery.
- Pipeline from SCM, Multibranch Pipeline and Organization Folder jobs all read it, using the Script Path setting.
- Keep secrets in the credentials store and long logic in scripts the Jenkinsfile calls.
- Define jobs with JCasC and Job DSL, and use a pinned shared library to keep many Jenkinsfiles short.
- Next up is **Stages**, which looks closely at how to split a pipeline into stages that are fast, clear and easy to debug.
