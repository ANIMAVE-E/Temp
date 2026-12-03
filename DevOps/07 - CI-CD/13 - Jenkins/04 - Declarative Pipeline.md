# Declarative Pipeline

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-declarative-pipeline

Jiya was the only DevOps engineer at an edtech company in Pune with 40 developers and about 2 lakh students using the app every evening. The build for the main course service lived in a Jenkins freestyle job: 14 build steps, each one a shell box somebody had typed into the Jenkins web page years ago. Nobody knew who had added step 9 or why it slept for 45 seconds. A full build took 38 minutes.

One Thursday a developer changed a field in that job to test a new Maven flag and forgot to change it back. Releases broke for the whole afternoon. It took Jiya three hours to compare screenshots and find the edit, because the job configuration had no history worth reading. That evening Jiya decided the build would live in Git, in a file anyone could review, and that file would use **Declarative Pipeline**.

![Map of this topic. A black header node says Declarative Pipeline and points to six parts in a dashed box. In yellow: the pipeline block with agent, stages and steps, and post and parallel for cleanup, alerts and speed. In white: directives such as options, environment and when, and Jiya's pipeline, from clicks to code. Then validation, catching errors before running, in white, and interview questions, what they really ask, in grey.](../images/ci-cd-declarative-pipeline/1796023157141-725374348.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Declarative Pipeline Is

> 💡 **In one line**
> 
> Declarative Pipeline is the structured syntax for writing a Jenkins pipeline as code, where a fixed `pipeline { }` block with sections like agent, stages, steps and post describes what the build should do, and Jenkins checks that structure before it runs anything.

Jenkins has two ways to write a pipeline. **Scripted Pipeline** came first and is plain Groovy code with pipeline steps mixed in. **Declarative Pipeline** came later and puts a strict, readable structure on top of the same engine. Both run on the Pipeline plugin suite, both are usually stored in a file called `Jenkinsfile`, and both use the same steps such as `sh`, `junit` and `checkout`.

The word declarative matters. You declare *what* you want: run on a Linux agent, keep 20 old builds, stop after 30 minutes, run these stages, and always clean the workspace at the end. Jenkins works out *how*. That is why most teams start new pipelines in Declarative today.

---

## 2. The Skeleton of Every Declarative Pipeline

Every Declarative Pipeline has the same shape. Learn this skeleton once and you can read almost any Jenkinsfile in the industry.

```groovy
pipeline {
    agent any
    stages {
        stage('Build') {
            steps {
                sh 'make build'
            }
        }
    }
}
```

*The smallest useful Declarative Pipeline. `pipeline`, `agent`, `stages`, `stage` and `steps` are all required.*

![Structure of a Declarative Pipeline from top to bottom. A black node, pipeline, the outer block. Then agent, where the build runs. Then directives such as options, parameters and environment. Then stages containing stage blocks, named phases that run in order, highlighted in yellow. Then steps such as sh, junit and archiveArtifacts. At the bottom, post, with always, success and failure conditions, also in yellow.](../images/ci-cd-declarative-pipeline/1796023158083-250072607.png)

*The nesting is fixed. Steps always sit inside a stage, and stages always sit inside the pipeline.*

- **pipeline:** the outer block. Everything lives inside it.
- **agent:** where the work runs. `any` means any free executor, `label 'linux'` picks agents with that label, `none` means each stage picks its own, and `docker` runs inside a container image.
- **stages and stage:** named phases like Build, Test and Deploy. Each stage shows up as a column in the stage view, which is how people see where a build failed.
- **steps:** the actual commands. Most of the time this is `sh` on Linux or `bat` and `powershell` on Windows agents.
- **post:** actions that run after the pipeline or a stage finishes, based on the result.

---

## 3. Directives You Will Use Every Week

Directives are the optional sections that sit next to `stages`. They are what turn a toy pipeline into a production one.

| Directive | What it does | Example |
|---|---|---|
| options | Build level settings | timeout, buildDiscarder, disableConcurrentBuilds, retry |
| parameters | Inputs a person picks when starting a build | choice, string, booleanParam |
| environment | Environment variables for all or one stage | APP_NAME = 'course-api', credentials('id') |
| triggers | Start builds automatically | cron('H 2 * * *'), pollSCM('H/5 * * * *') |
| tools | Put an installed tool on the PATH | maven 'maven-3.9', jdk 'jdk-21' |
| when | Run a stage only if a condition is true | branch 'main', expression { params.RUN_SCAN } |
| input | Pause a stage until a person approves | message 'Deploy to production?' |
| parallel | Run child stages at the same time | Unit tests and security scan together |

Two details trip people up. The `H` in a cron spec is a hash that spreads jobs across the hour, so 50 jobs scheduled at `H 2 * * *` do not all start at 2:00 sharp. And the `tools` names must match what an admin configured under Manage Jenkins, Tools, or the build fails at once.

---

## 4. Jiya's Real Jenkinsfile

Here is the file Jiya wrote to replace the 14 step freestyle job. It builds a Spring Boot service with the Maven wrapper, runs tests and a scan in parallel, pushes a Docker image and deploys only from the main branch.

```groovy
pipeline {
    agent { label 'linux' }

    options {
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        disableConcurrentBuilds()
        timestamps()
    }

    parameters {
        choice(name: 'DEPLOY_ENV', choices: ['staging', 'production'], description: 'Where to deploy')
        booleanParam(name: 'RUN_SCAN', defaultValue: true, description: 'Run the security scan')
    }

    environment {
        APP_NAME = 'course-api'
        REGISTRY = 'registry.example.in'
        REGISTRY_CREDS = credentials('registry-creds')
    }

    stages {
        stage('Build') {
            steps {
                sh './mvnw -B clean package -DskipTests'
            }
        }
        stage('Checks') {
            parallel {
                stage('Unit tests') {
                    steps {
                        sh './mvnw -B test'
                    }
                    post {
                        always {
                            junit 'target/surefire-reports/*.xml'
                        }
                    }
                }
                stage('Security scan') {
                    when {
                        expression { params.RUN_SCAN }
                    }
                    steps {
                        sh 'trivy fs --exit-code 1 --severity HIGH,CRITICAL src'
                    }
                }
            }
        }
        stage('Image') {
            steps {
                sh '''
                    echo "$REGISTRY_CREDS_PSW" | docker login "$REGISTRY" -u "$REGISTRY_CREDS_USR" --password-stdin
                    docker build -t "$REGISTRY/$APP_NAME:$BUILD_NUMBER" .
                    docker push "$REGISTRY/$APP_NAME:$BUILD_NUMBER"
                '''
            }
        }
        stage('Deploy') {
            when {
                branch 'main'
            }
            steps {
                sh "./deploy.sh ${params.DEPLOY_ENV} ${env.BUILD_NUMBER}"
            }
        }
    }

    post {
        success {
            archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
        }
        failure {
            echo "Build ${env.BUILD_NUMBER} failed, check the stage view"
        }
        cleanup {
            cleanWs()
        }
    }
}
```

*A complete Declarative Pipeline for a Java service. It lives in the repository root as `Jenkinsfile`.*

- **options:** kills any build stuck for more than 30 minutes, keeps the last 20 builds so the controller disk does not fill up, stops two builds of the same branch from running together and adds a timestamp to every log line. `timestamps()` needs the Timestamper plugin.
- **parameters:** show a dropdown and a checkbox on the Build with Parameters page. Inside the pipeline you read them as `params.DEPLOY_ENV`.
- **credentials():** pulls a stored Username with password credential. Jenkins sets `REGISTRY_CREDS` to `user:password` and also creates `REGISTRY_CREDS_USR` and `REGISTRY_CREDS_PSW`, and masks them in the log.
- **parallel:** runs the unit tests and the security scan at the same time on the same agent, which cut several minutes from Jiya's build.
- **when { branch 'main' }:** skips Deploy on feature branches. The branch condition works in Multibranch Pipeline jobs, where Jenkins knows the branch name.
- **post:** archives the jar on success, prints a message on failure and always wipes the workspace with `cleanWs()` from the Workspace Cleanup plugin.

> **Note**
> 
> Look at the quotes in the Image stage. The shell script uses single quotes, so the shell expands `$REGISTRY_CREDS_PSW` at run time. With double quotes, Groovy would paste the password into the command string first, and Jenkins prints a warning about insecure interpolation of sensitive variables. Use single quotes for anything secret.

---

## 5. What a Run Looks Like

When Jiya pushed a feature branch, the console log showed each stage in order. This is a trimmed excerpt from a recent Jenkins LTS controller; your agent names and paths will differ.

```plaintext
[Pipeline] Start of Pipeline
[Pipeline] node
Running on linux-agent-02 in /home/jenkins/workspace/course-api_feature-quiz-timer
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Declarative: Checkout SCM)
[Pipeline] checkout
[Pipeline] }
[Pipeline] stage
[Pipeline] { (Build)
[Pipeline] sh
+ ./mvnw -B clean package -DskipTests
[INFO] BUILD SUCCESS
[Pipeline] }
[Pipeline] stage
[Pipeline] { (Checks)
[Pipeline] parallel
[Pipeline] { (Branch: Unit tests)
[Pipeline] { (Branch: Security scan)
[Pipeline] }
[Pipeline] stage
[Pipeline] { (Deploy)
Stage "Deploy" skipped due to when conditional
[Pipeline] }
[Pipeline] stage
[Pipeline] { (Declarative: Post Actions)
[Pipeline] cleanWs
[WS-CLEANUP] Deleting project workspace...
[Pipeline] }
[Pipeline] End of Pipeline
Finished: SUCCESS
```

Notice the stages Jenkins adds by itself. *Declarative: Checkout SCM* runs because a pipeline loaded from Git checks out the same repository automatically. *Declarative: Post Actions* is the post block. You can turn off the automatic checkout with `options { skipDefaultCheckout() }` when you want to control it yourself.

![Flow of one Declarative Pipeline run in two rows. First row: Git push, Jenkinsfile changed, then validate, syntax checked first, in yellow, then agent, workspace and checkout. Second row: stages run, when may skip one, then post block, alerts and cleanup, in yellow, then a black result node, SUCCESS or FAILURE.](../images/ci-cd-declarative-pipeline/1796023158882-802146578.png)

*Jenkins validates the whole file before allocating an agent, so a typo fails in seconds instead of after a 20 minute build.*

---

## 6. Post Conditions and Build Results

The `post` block can sit at the end of the pipeline or inside any stage. Each condition runs only when the result matches.

| Condition | Runs when | Typical use |
|---|---|---|
| always | Every time, whatever the result | Publish test reports |
| success | The build or stage succeeded | Archive artifacts, tag the release |
| failure | It failed | Alert the team channel |
| unstable | Tests failed but steps finished, usually from junit | Mark the build yellow and notify |
| changed | The result differs from the previous build | Tell people a build is fixed or broken |
| fixed | This build passed after the last one failed or was unstable | Send a recovery message |
| aborted | Someone stopped it or a timeout hit | Release locks or test environments |
| cleanup | Last, after every other condition | cleanWs(), delete temp files |

The `junit` step deserves a special mention. If tests fail, it marks the build **UNSTABLE** instead of FAILURE, which is why Jiya put it under `always` in the Unit tests stage. Reports are published even when the stage is red, so developers can see which test broke.

---

## 7. Validate Before You Push

Declarative has one big gift: Jenkins can check the file without running it. The Pipeline plugin exposes a linter on the controller. Jiya added this to a small script that developers run before pushing.

```bash
curl --fail --user "$JENKINS_USER:$JENKINS_TOKEN" \
  -X POST -F "jenkinsfile=<Jenkinsfile" \
  "$JENKINS_URL/pipeline-model-converter/validate"
```

*Sends the local Jenkinsfile to the controller's Declarative linter. Use an API token from your user profile, not your password.*

```plaintext
Jenkinsfile successfully validated.
```

If a developer forgets the `steps` block inside a stage, the same command reports the line and column, with a message similar to this:

```plaintext
Errors encountered validating Jenkinsfile:
WorkflowScript: 32: Expected one of "steps", "stages", or "parallel" for stage "Security scan" @ line 32, column 17.
                   stage('Security scan') {
                   ^
```

The linter checks structure, not logic. It will not tell you that `./deploy.sh` is missing or that a credential ID is wrong. For quick experiments on a real build, use **Replay** on a past run: it lets you edit the Jenkinsfile in the browser and run it once without committing.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting sh directly inside a stage | Validation fails before anything runs | Wrap commands in a steps block |
| Double quotes around secrets | Groovy interpolates the password into the command | Use single quotes and let the shell expand it |
| No timeout option | A hung test holds an executor for hours | Add options { timeout(time: 30, unit: 'MINUTES') } |
| Using input with a top level agent | The executor sits idle while waiting for approval | Use agent none at the top and give the input stage no agent |
| Parallel stages writing to the same folder | They share one workspace on the same agent and clash | Keep parallel work read only or give each its own agent |
| Huge Groovy logic inside script blocks | The file turns into scripted code nobody can read | Move logic into shell scripts or a shared library |

---

## 9. Common Myths

**✅ Pros**

- Reality: Declarative handles most real pipelines, and a small script { } block covers the rare gaps.
- Reality: Declarative and Scripted run on the same engine and use the same steps.
- Reality: the linter and Replay let you test changes without a dozen throwaway commits.
- Reality: options, post and when give you timeouts, cleanup and conditions with no Groovy skill needed.

**❌ Cons**

- Myth: Declarative is too limited for serious production pipelines.
- Myth: Declarative is a different product from Jenkins Pipeline.
- Myth: the only way to test a Jenkinsfile is to push and wait.
- Myth: you must know Groovy well before writing any pipeline.

---

## 10. Interview Questions on This Topic

Jenkins still runs CI at many Indian service companies and banks, so expect these.

| Question | What a strong answer includes |
|---|---|
| Declarative vs Scripted? | Fixed structure and validation vs full Groovy; same engine and steps; Declarative recommended for new work |
| What are the required sections? | pipeline, agent, stages, stage, steps |
| How do you run a stage only on main? | when { branch 'main' } in a Multibranch job, or an expression |
| How do you handle secrets? | credentials() or withCredentials, single quotes, masked logs, never in Git |
| Where does cleanup go? | post { cleanup { } } or always, explained with the order of conditions |
| How do you speed up a pipeline? | parallel stages, caching, skipping stages with when, smaller agents per stage |

#### A weak answer and a strong one

> Declarative Pipeline is the new way of writing Jenkins jobs. It has stages and steps and it is easier.

> Declarative Pipeline is Jenkins pipeline as code with a fixed structure: pipeline, agent, stages and steps, plus directives like options, environment, when and post. Because the structure is fixed, Jenkins validates it before allocating an agent. I moved a 14 step freestyle job to a Declarative Jenkinsfile with a 30 minute timeout, parallel test and scan stages and credentials from the store. Build time dropped from 38 to 17 minutes and every change now goes through a pull request.

---

## 11. How Jiya's Story Ended, and Your Turn

Three weeks after the switch, the build took 17 minutes instead of 38. Parallel checks saved 9 minutes and a cached Maven repository on the agents saved most of the rest. When a developer once again wanted to test a new Maven flag, they opened a pull request against the Jenkinsfile. Jiya reviewed it in two minutes, and the broken afternoon never happened again.

> 💡 **What changed**
> 
> The commands were almost the same as in the freestyle job. What changed was where they lived and how they were shaped: in Git, reviewed like code, with a structure Jenkins could validate and humans could read.

#### Try This Today

You can do all of this for free on your laptop in about 30 minutes.

1. Start Jenkins in Docker: `docker run -d -p 8080:8080 -v jenkins_home:/var/jenkins_home --name jenkins jenkins/jenkins:lts-jdk21`.
2. Read the first admin password with `docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword` and install the suggested plugins.
3. Create a new Pipeline job and paste the smallest pipeline from section 2, changing the step to `sh 'uname -a'`.
4. Add `options { timeout(time: 5, unit: 'MINUTES') }` and a `post { always { echo 'done' } }` block, then build again.
5. Break the file on purpose by removing a `steps` block and read the error Jenkins gives you before it runs anything.

---

## 12. Key Takeaways

- Declarative Pipeline describes a build in a fixed `pipeline { }` structure with agent, stages, steps and post.
- Directives like options, parameters, environment, when and parallel give you timeouts, inputs, secrets, conditions and speed.
- Jenkins validates the structure before running, and the linter endpoint lets you check a file before pushing.
- Keep secrets in the credentials store and expand them in single quoted shell strings.
- Use post conditions for reports, alerts and cleanup, and remember junit marks failed tests as UNSTABLE.
- Next up is **Scripted Pipeline**, which shows the older, fully programmable Groovy syntax and when its extra power is worth the cost.
