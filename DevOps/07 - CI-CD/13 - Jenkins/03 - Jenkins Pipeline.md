# Jenkins Pipeline

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jenkins-pipeline

Siddhant joined an insurance tech company in Gurugram as their second DevOps engineer. The company had 9 services, and each one had 4 freestyle Jenkins jobs chained together: build, test, package and deploy. That made 36 jobs, every one of them configured by clicking through web forms. Nobody could say exactly what any job did without opening it.

One Wednesday, during a late night hotfix, someone edited the shell step of `claims-api-deploy` in the browser and removed the health check line to save a minute. The next morning's deploy pushed a broken build straight through. For 45 minutes about 1,800 policy renewals failed at checkout. There was no history of the change, no review and no way to see who had touched the job. Fixing the bug took ten minutes. Finding the cause took three hours.

Siddhant's answer was Jenkins Pipeline: the whole build, test and deploy flow written as a file, reviewed like code and stored in Git next to the service.

![Map of this topic. A black header node, Jenkins Pipeline, points to six parts. In yellow: pipeline as code, a Jenkinsfile in Git, and a real Jenkinsfile with build, test, image and deploy. In white: freestyle vs Pipeline, clicks vs code, Siddhant's 36 jobs with one silent UI edit, and how a run works across controller and agent. In grey: interview questions, what they really ask.](../images/ci-cd-jenkins-pipeline/1796025320001-740297059.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Jenkins Pipeline Is

> 💡 **In one line**
> 
> Jenkins Pipeline is a set of plugins that lets you describe your entire delivery process, from checkout to deploy, as code in a file called a **Jenkinsfile**, which Jenkins runs as a series of stages on its agents.

Before Pipeline, a Jenkins job was a freestyle job: a form with a source code section, a few build steps and some post build actions. Long flows meant chaining many jobs together. Pipeline, first released in 2014 as the Workflow plugin and renamed in 2016, turned the whole flow into one script. The plugin bundle you install is still called `workflow-aggregator`, shown in the UI as *Pipeline*.

There are two ways to write a Jenkinsfile. **Declarative** uses a fixed, structured syntax inside a `pipeline { }` block, and most teams start here. **Scripted** is plain Groovy inside a `node { }` block, for flows that need full programming control. Both run on the same engine, and the next two topics cover each one in depth.

> If a change to your build process cannot be reviewed in a pull request, it will eventually surprise you in production.

---

## 2. Freestyle Jobs vs Pipeline

|  | Freestyle job | Pipeline |
|---|---|---|
| Where the logic lives | Web forms stored as XML in JENKINS_HOME | A Jenkinsfile in the Git repository |
| Review and history | Only if someone adds a history plugin | Every change is a commit with an author |
| Multi step flows | Many jobs chained with triggers | One job with many stages |
| Survives a controller restart | Running builds are lost | Builds resume where they stopped |
| Parallel work | Separate jobs and plugins | Built in with parallel stages |
| Approvals | Extra plugins | The input step |
| Per branch builds | Copy jobs by hand | Multibranch Pipeline creates them |

Freestyle jobs still have a place for tiny tasks such as a nightly cleanup script. For anything that builds and ships software, Pipeline is the standard in 2026.

---

## 3. The Building Blocks

![Building blocks of a declarative Jenkinsfile from top to bottom. The Jenkinsfile in Git, in black, holds the pipeline block. Inside it, agent decides which node runs it. Then stages and stage, in yellow, name phases like Build, Test, Image and Deploy. Each stage has steps such as sh, junit and withCredentials. Finally post, in yellow, runs on always, success or failure.](../images/ci-cd-jenkins-pipeline/1796025321038-676780541.png)

*Every declarative pipeline follows this shape, top to bottom.*

- **pipeline:** the outer block. Everything in a declarative Jenkinsfile lives inside it.
- **agent:** which node or container runs the work. `agent { label 'linux && docker' }` picks a node by label; `agent none` lets each stage choose.
- **stages and stage:** named phases. They show up as columns in the UI, so a failure points straight at the phase that broke.
- **steps:** the actual commands: `sh` on Linux, `bat` or `powershell` on Windows, plus plugin steps like `junit` and `withCredentials`.
- **post:** actions after a stage or the whole run, under conditions such as `always`, `success`, `failure` and `unstable`.
- **options, environment, when:** timeouts and retention, shared variables, and conditions that skip a stage.

---

## 4. Siddhant's First Jenkinsfile

This replaced the four freestyle jobs of `claims-api`. It sits at the root of the repository as `Jenkinsfile`.

```groovy
pipeline {
    agent { label 'linux && docker' }

    options {
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '30'))
        disableConcurrentBuilds()
    }

    environment {
        IMAGE = "registry.example.in/claims-api:${BUILD_NUMBER}"
    }

    stages {
        stage('Build') {
            steps {
                sh './mvnw -B clean package -DskipTests'
            }
        }
        stage('Test') {
            steps {
                sh './mvnw -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }
        stage('Image') {
            steps {
                sh 'docker build -t "$IMAGE" .'
                withCredentials([usernamePassword(credentialsId: 'registry-creds',
                        usernameVariable: 'REG_USER', passwordVariable: 'REG_PASS')]) {
                    sh 'echo "$REG_PASS" | docker login registry.example.in -u "$REG_USER" --password-stdin'
                    sh 'docker push "$IMAGE"'
                }
            }
        }
        stage('Deploy to staging') {
            when {
                branch 'main'
            }
            steps {
                sh './deploy.sh staging "$IMAGE"'
            }
        }
    }

    post {
        failure {
            echo "Build failed: ${env.BUILD_URL}"
        }
        always {
            deleteDir()
        }
    }
}
```

*Build, test, push an image and deploy to staging only from main.*

- **options:** kills a run after 30 minutes, keeps the last 30 builds and stops two runs of the same branch from overlapping.
- **environment:** `IMAGE` uses the build number as the tag, so every build has a unique image.
- **post inside Test:** publishes test results even when tests fail, so the report always appears.
- **withCredentials:** puts the registry login into environment variables only inside the block, and Jenkins masks them in the log.
- **Single quotes in sh:** `'$REG_PASS'` is expanded by the shell, not by Groovy, so the secret never lands in the Groovy string.
- **when { branch 'main' }:** feature branches build and test, but only main deploys.
- **deleteDir():** cleans the workspace at the end so the next run starts fresh.

The removed health check went back too, this time inside `deploy.sh`, where any future change to it would show up in a pull request.

---

## 5. What Happens When It Runs

![How one Pipeline run works, in two rows. Top row: a Git push sends a webhook to Jenkins, the Jenkinsfile is read from that commit, shown in yellow, and the controller runs the Groovy flow. Bottom row: the agent runs each sh step, the stage view shows time and status per stage, in yellow, and the result in black is SUCCESS or FAILURE.](../images/ci-cd-jenkins-pipeline/1796025321999-906308647.png)

*The Jenkinsfile comes from the exact commit being built, so code and pipeline always match.*

The controller interprets the Groovy and keeps track of where the run is. Each `sh` step runs on the agent. This split is why Pipeline is **durable**: if the controller restarts mid build, the shell command keeps running on the agent and the pipeline picks up when the controller is back. Here is the console from one run, trimmed; your lines will differ.

```plaintext
Branch event
Obtained Jenkinsfile from git https://github.com/example-insure/claims-api.git
[Pipeline] Start of Pipeline
[Pipeline] node
Running on linux-build-01 in /home/jenkins/agent/workspace/claims-api_main
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Declarative: Checkout SCM)
[Pipeline] checkout
[Pipeline] stage
[Pipeline] { (Build)
[Pipeline] sh
+ ./mvnw -B clean package -DskipTests
[INFO] BUILD SUCCESS
[Pipeline] stage
[Pipeline] { (Test)
[Pipeline] sh
+ ./mvnw -B test
[INFO] Tests run: 412, Failures: 0, Errors: 0, Skipped: 3
[Pipeline] junit
Recording test results
[Pipeline] stage
[Pipeline] { (Image)
[Pipeline] sh
+ docker build -t registry.example.in/claims-api:58 .
[Pipeline] stage
[Pipeline] { (Deploy to staging)
[Pipeline] sh
+ ./deploy.sh staging registry.example.in/claims-api:58
[Pipeline] End of Pipeline
Finished: SUCCESS
```

*Console output of build 58 on the main branch of a Multibranch Pipeline.*

> **Note**
> 
> Because the Groovy runs on the controller, keep heavy logic out of it. Loops over thousands of files or big JSON parsing belong in a script called with sh, which runs on the agent.

---

## 6. Pipeline Job Types and Handy Tools

| Job type | What it does | When to use it |
|---|---|---|
| Pipeline | One job; script typed in the UI or read from Git | Quick experiments, or one fixed branch |
| Multibranch Pipeline | Scans a repo and creates a job for every branch and pull request with a Jenkinsfile | Most application repositories |
| Organization Folder | Scans a whole GitHub organisation or Bitbucket project | Many repos that should all get pipelines automatically |

#### Tools worth knowing

- **Snippet Generator:** at `/pipeline-syntax` on your Jenkins. Fill in a form and it writes the step syntax for you.
- **Replay:** rerun a finished build with an edited Jenkinsfile, without committing. Good for trying a fix, then commit it properly.
- **Restart from Stage:** rerun a declarative pipeline from a chosen stage, skipping the ones that already passed.
- **Pipeline Graph View:** the plugin the Jenkins project now recommends for a visual view of stages. Blue Ocean no longer gets new features.
- **Declarative linter:** checks a Jenkinsfile on the server before you push.

```bash
curl -s -u siddhant:"$JENKINS_TOKEN" -X POST \
  -F "jenkinsfile=<Jenkinsfile" \
  https://ci.example.in/pipeline-model-converter/validate
```

*Send the local Jenkinsfile to the controller's declarative validator.*

```plaintext
Jenkinsfile successfully validated.
```

*When the file is fine. A broken file prints the error with its line and column instead.*

---

## 7. How Siddhant Moved 36 Jobs to Pipeline

1. **Pick one service:** `claims-api`, the one that had just failed, so the team felt the benefit first.
2. **Write the Jenkinsfile** by reading each freestyle job's config and turning every step into a stage.
3. **Lint it** with the validator, then create a Multibranch Pipeline job pointing at the repo.
4. **Run both for a week:** old freestyle jobs disabled for deploy, new pipeline doing everything else.
5. **Protect main:** branch protection in GitHub so Jenkinsfile changes need one approval.
6. **Repeat** for the other 8 services, then delete all 36 freestyle jobs.

> 💡 **Why this works**
> 
> The pipeline stopped being a thing someone configured and became a thing someone changed. A change has an author, a reason, a review and a revert button. That alone prevents most mystery outages.

Three weeks later a developer tried to remove the health check again to speed up a hotfix. It showed up as a deleted line in a pull request, a reviewer asked why, and it never merged. The 9 services now run 9 Multibranch jobs instead of 36 freestyle ones, and a full build to staging takes 11 minutes instead of about 25 of waiting between chained jobs.

---

## 8. Common Myths

**✅ Pros**

- Reality: declarative Pipeline reads like structured config, and most teams need very little Groovy.
- Reality: Pipeline is the standard way to build in Jenkins; freestyle is for small odd jobs.
- Reality: a Jenkinsfile in Git is versioned, but the job settings around it should also be code.
- Reality: Groovy runs on the controller, but sh steps run on agents and do the heavy work.

**❌ Cons**

- Myth: you must be a Groovy developer to write a Jenkinsfile.
- Myth: Pipeline is an advanced feature and freestyle is the normal way.
- Myth: once the Jenkinsfile is in Git, nothing else about Jenkins needs to be code.
- Myth: the whole pipeline, including builds, runs on the controller.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secrets in double quoted sh strings | Groovy expands the secret into the script and it can leak | Use single quotes and withCredentials |
| Using Replay as the fix | The change disappears on the next build | Replay to test, then commit the change |
| Heavy loops in Groovy | The controller slows down for everyone | Move the logic into a script run with sh |
| No timeout option | A hung test holds an executor for hours | Add timeout in options |
| Waiting for input while holding an agent | An executor sits idle until someone clicks approve | Run approval stages with agent none |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Jenkins Pipeline? | Delivery flow as code in a Jenkinsfile, stages and steps, stored in Git |
| Freestyle vs Pipeline? | Forms vs code, review and history, durability, parallel stages, multibranch |
| Declarative vs Scripted? | Structured pipeline block vs Groovy node block, same engine, start with declarative |
| What is a Multibranch Pipeline? | Auto creates jobs per branch and pull request that has a Jenkinsfile |
| Jenkins restarted mid deploy. What happens? | Pipeline is durable, sh keeps running on the agent and the run resumes |

#### A weak answer and a strong one

> A Jenkins Pipeline is a set of jobs that run one after another to build and deploy code.

> A Jenkins Pipeline describes the whole flow as code in a Jenkinsfile that lives in the repo, so every change is reviewed. Declarative syntax gives a pipeline block with an agent, stages, steps and post conditions. The controller interprets the flow while agents run the steps, and runs survive a controller restart. I replaced 36 chained freestyle jobs with 9 Multibranch pipelines and pull request reviews on the Jenkinsfile.

The strong answer explains what Pipeline is, why code beats forms, and how it actually runs, then ends with real numbers.

---

## 11. Try This Today

Build your first pipeline in about 30 minutes, free, on your laptop.

- **Start Jenkins:** `docker run -d -p 8080:8080 --name jenkins jenkins/jenkins:lts-jdk21`, then install the suggested plugins, which include Pipeline.
- **Create a Pipeline job:** New Item, Pipeline, and paste a pipeline with an `agent any` block and two stages that each run `sh 'echo hello'` and `sh 'uname -a'`.
- **Break it:** rename `steps` to `step`, build, and read the error with its line number.
- **Use Replay:** fix it through Replay, then notice the job's own script is still broken until you edit it.
- **Explore:** open `/pipeline-syntax` and generate a `junit` step with the Snippet Generator.

---

## 12. Key Takeaways

- Jenkins Pipeline describes the whole delivery flow as code in a Jenkinsfile stored in Git.
- A declarative pipeline has a pipeline block with agent, stages, steps and post.
- The controller runs the Groovy flow; agents run the sh steps, which makes runs durable across restarts.
- Multibranch Pipeline creates jobs for every branch and pull request automatically.
- Use the linter, Snippet Generator, Replay and Restart from Stage, but always commit the real fix.
- Next up is **Declarative Pipeline**, which goes deep into options, parameters, when conditions, parallel stages and post blocks.
