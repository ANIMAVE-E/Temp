# Stages

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-stages

Nakul looked after CI/CD at an insurtech company in Noida with a mobile app used by about 9 lakh customers. The main service, `claims-api`, was built by a Jenkins pipeline that had exactly one stage, called *Build and Deploy*. Inside it, one shell script of about 300 lines compiled the code, ran every test, built a Docker image and pushed it to production. A full run took 34 minutes.

Every failure looked the same: one red box and a 9,000 line console log. Worse, the script deployed from any branch, and one evening a half finished feature branch sat in production for 18 minutes before anyone noticed. The team lead asked Nakul two questions: why can we not see where the pipeline breaks, and why can a feature branch deploy at all? The answer to both was stages.

![Map of this topic. A black header node reads Stages in Jenkins and points to six parts in two rows. What a stage is, a named phase of work. when conditions, skip what does not apply. Stage anatomy, agent, options, steps and post. Nakul's pipeline, 34 minutes down to 13. Parallel stages, run tests side by side. Interview questions, what they really ask.](../images/ci-cd-stages/1796025226050-401568990.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Stage Is

> 💡 **In one line**
> 
> A stage is a named block inside a Jenkins Pipeline that groups the steps for one phase of work, such as Build, Test or Deploy, so Jenkins can run it, time it, skip it and show its result as a separate box.

A pipeline is made of **stages**, and stages are made of **steps**. A step is one action, like `sh 'mvn test'`. A stage is the named boundary around a group of steps. Jenkins records each stage's duration and result, and draws it as a column in Stage View or a node in the Pipeline Graph View.

Stages are not just decoration. In Declarative Pipeline, a stage is also where you decide *where* work runs, *whether* it runs, *how long* it may take and *what happens after*.

```groovy
pipeline {
    agent any
    stages {
        stage('Build and Deploy') {
            steps {
                sh './ci/everything.sh'
            }
        }
    }
}
```

*Nakul's original Jenkinsfile. One stage hides everything, so every failure looks identical.*

---

## 2. The Anatomy of a Stage

Inside `stages { }`, each `stage('Name') { }` must contain exactly one of four things: `steps`, nested `stages`, `parallel` or `matrix`. Around that, it can carry several optional directives.

| Directive inside a stage | What it controls | Example |
|---|---|---|
| agent | Which node or container runs this stage | agent { label 'linux-maven' } |
| when | Whether the stage runs at all | when { branch 'main' } |
| options | Stage level limits: timeout, retry, timestamps, skipDefaultCheckout | options { timeout(time: 10, unit: 'MINUTES') } |
| environment | Variables visible only in this stage | environment { REGION = 'ap-south-1' } |
| input | Pause and wait for a human to approve | input { message 'Deploy?' } |
| post | Steps that run after this stage finishes | post { always { junit '...' } } |

The order in which Jenkins evaluates these matters more than the order you type them. By default Jenkins applies the stage options, then waits for any `input`, then enters the agent, and only then checks `when`, runs the steps and runs `post`. Adding `beforeOptions true`, `beforeInput true` or `beforeAgent true` inside `when` moves the check earlier, which is usually what you want.

![Lifecycle of one Declarative stage from top to bottom. A black node reads stage Deploy, Jenkins reaches the stage. Then when, in yellow, decides to run it or skip it. Then options and input apply timeout, retry and approval. Then agent provides an executor and workspace. Then steps, in yellow, run sh, junit and archiveArtifacts. Finally post runs the always, success or failure blocks.](../images/ci-cd-stages/1796025227522-310447620.png)

*What Jenkins does when it reaches a stage, with beforeOptions, beforeInput and beforeAgent set so the when check comes first.*

---

## 3. How Stage Results Are Decided

Each stage ends in one of a few states, and the colours in the UI follow them.

- **Success:** every step finished cleanly. The stage shows green.
- **Failed:** a step errored, for example `sh` got a non zero exit code. Later stages do not run, but `post` blocks do.
- **Unstable:** `junit` found failing tests. The stage shows yellow and later stages still run.
- **Skipped:** the `when` condition was false. This is not a failure.
- **Aborted:** someone clicked abort, a timeout fired or an approval was rejected.

When a `when` condition is false, the console says so in plain words. On a Jenkins 2.4xx LTS controller, a feature branch run prints lines like these:

```plaintext
[Pipeline] stage
[Pipeline] { (Docker Image)
Stage "Docker Image" skipped due to when conditional
[Pipeline] }
[Pipeline] // stage
[Pipeline] stage
[Pipeline] { (Approval)
Stage "Approval" skipped due to when conditional
[Pipeline] }
[Pipeline] // stage
```

---

## 4. Nakul's Jenkinsfile, Stage by Stage

Nakul split the script into five top level stages.

```groovy
pipeline {
    agent none

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '30'))
        parallelsAlwaysFailFast()
        preserveStashes(buildCount: 5)
    }

    stages {
        stage('Build') {
            agent { label 'linux-maven' }
            options { timeout(time: 10, unit: 'MINUTES') }
            steps {
                sh 'mvn -B -DskipTests package'
                stash name: 'jar', includes: 'target/*.jar'
            }
        }

        stage('Tests') {
            parallel {
                stage('Unit Tests') {
                    agent { label 'linux-maven' }
                    steps {
                        sh 'mvn -B test'
                    }
                    post {
                        always { junit 'target/surefire-reports/*.xml' }
                    }
                }
                stage('API Tests') {
                    agent { label 'linux-maven' }
                    steps {
                        sh 'mvn -B verify -Papi-tests'
                    }
                }
                stage('Lint') {
                    agent { label 'linux-maven' }
                    steps {
                        sh 'mvn -B checkstyle:check'
                    }
                }
            }
        }

        stage('Docker Image') {
            agent { label 'linux-docker' }
            when {
                beforeAgent true
                branch 'main'
            }
            steps {
                unstash 'jar'
                sh 'docker build -t registry.example.in/claims-api:$GIT_COMMIT .'
                sh 'docker push registry.example.in/claims-api:$GIT_COMMIT'
            }
        }

        stage('Approval') {
            when {
                beforeInput true
                branch 'main'
            }
            input {
                message 'Deploy claims-api to production?'
                ok 'Deploy'
                submitter 'release-managers'
            }
            steps {
                echo 'Approved for production'
            }
        }

        stage('Deploy') {
            agent { label 'linux-deploy' }
            when {
                beforeAgent true
                branch 'main'
            }
            options {
                timeout(time: 15, unit: 'MINUTES')
                retry(2)
            }
            steps {
                sh './ci/deploy.sh production $GIT_COMMIT'
            }
            post {
                failure { echo 'Deploy failed, check the rollout logs' }
            }
        }
    }
}
```

*The new Jenkinsfile for claims-api. Each phase is its own stage with its own agent, limits and conditions.*

![Flow of Nakul's pipeline in two rows. First row: Checkout gets code from Git, Build runs the Maven package, then Tests in parallel, in yellow, runs unit, API and lint together. Second row: Docker Image builds and pushes, Approval, in yellow, waits on input with no executor held, and Deploy, in black, runs on the main branch only.](../images/ci-cd-stages/1796025228440-384519016.png)

*The claims-api pipeline after the rewrite. Feature branches stop after the tests.*

- **agent none at the top:** no executor is held for the whole run. Each stage takes one only while it works.
- **Build:** packages the jar once and stashes it for later stages on other agents.
- **Tests:** three nested stages inside `parallel`. `junit` in `post always` publishes results even when tests fail.
- **Docker Image and Deploy:** guarded by `branch 'main'` with `beforeAgent true`, so a feature branch can never reach production and never grabs a deploy agent just to be skipped.
- **Approval:** has an `input` directive and no agent, so the run can wait a whole night without blocking any build. `beforeInput true` matters here: without it, Jenkins would ask for approval first and check the branch afterwards.
- **Deploy options:** a 15 minute timeout and `retry(2)`, so a flaky call gets one more try and a hung rollout cannot run forever.

> **Note**
> 
> `when { branch 'main' }` works in Multibranch Pipeline jobs, where Jenkins knows the branch name. In a plain Pipeline job, use an `expression` condition on a parameter or environment variable instead.

---

## 5. Parallel and Nested Stages

A stage can hold `parallel { }` with nested stages inside. Jenkins starts them together, and each one shows up as its own branch in the graph. Nakul's three test suites used to run one after another for 19 minutes. In parallel they finish in about 8, the time of the slowest suite.

By default, when one parallel branch fails, the others keep running until they finish. Two ways change that:

- **failFast true:** set inside one stage that has a `parallel` block. The first failure aborts the sibling branches in that stage.
- **parallelsAlwaysFailFast():** set in the pipeline `options`. Every parallel block in the pipeline behaves as if it had `failFast true`.

A stage can also hold nested `stages { }` that run in order and share the parent's agent. For the same work across many combinations, such as three JDK versions, the `matrix` directive generates parallel stages for you.

```plaintext
[Pipeline] stage
[Pipeline] { (Tests)
[Pipeline] parallel
[Pipeline] { (Branch: Unit Tests)
[Pipeline] { (Branch: API Tests)
[Pipeline] { (Branch: Lint)
...
Failed in branch Lint
[Pipeline] // parallel
[Pipeline] }
[Pipeline] // stage
```

*Console output of the Tests stage when lint fails. With fail fast on, Jenkins stops the other two branches early.*

---

## 6. Deciding When a Stage Runs

The `when` directive is the clean way to skip a stage. It takes built in conditions, and you can combine them with `allOf`, `anyOf` and `not`.

| Condition | Runs the stage when | Typical use |
|---|---|---|
| branch 'main' | The branch name matches (wildcards allowed) | Deploy only from main |
| changeset 'payments/**' | Files in that path changed in this build | Monorepo: test only what changed |
| tag 'v*' | The build is for a matching Git tag | Release builds |
| expression { params.RUN_E2E } | The Groovy expression returns true | Anything custom |
| changeRequest() | The build is for a pull request | PR only checks |

```groovy
stage('Payments Tests') {
    when {
        beforeAgent true
        anyOf {
            branch 'main'
            changeset 'payments/**'
        }
    }
    agent { label 'linux-maven' }
    steps {
        sh 'mvn -B -pl payments verify'
    }
}
```

*Runs payments tests only on main or when payments code changed. beforeAgent true means the condition is checked before an agent is allocated.*

Without `beforeAgent true`, Jenkins first grabs an executor and checks out code, and only then finds out the stage should be skipped. On a busy controller that wastes executors and minutes.

---

## 7. Timeouts, Retries, Approvals and Restarts

Stage level options keep one bad phase from hurting the whole run. Only a few options are allowed inside a stage: `timeout`, `retry`, `timestamps` and `skipDefaultCheckout`. Pipeline wide options like `buildDiscarder` and `disableConcurrentBuilds` belong at the top.

#### Approvals without wasting executors

The `input` directive pauses a stage until a person clicks Proceed, and `submitter` limits who can approve. Jenkins handles input *before* entering the stage's agent. With `agent any` at the top instead of `agent none`, a node would sit idle all night waiting for a manager.

#### Restarting from a stage

For a completed Declarative run, Jenkins shows **Restart from Stage** in the build's menu. You pick a top level stage and a new run starts there, skipping earlier ones. Stashes are normally deleted when a build ends, so `preserveStashes(buildCount: 5)` keeps them for the last five runs and the restarted Deploy still finds the jar.

> 💡 **Why stage boundaries matter**
> 
> Every boundary is a place where Jenkins can time, limit, skip, ask a human or restart. One stage gets none of that; twenty tiny stages become noise. Aim for one stage per question a developer asks: did it build, did tests pass, is it deployed?

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One giant stage running a big script | Every failure looks the same and nobody knows where it broke | Split by phase: build, test, package, deploy |
| agent any at the top with an input stage | An executor sits idle while waiting for approval | Use agent none at the top and agents per stage |
| Skipping stages with if inside a script block | The stage shows green even though nothing ran | Use when so the UI shows it as skipped |
| when on an input stage without beforeInput true | Feature branch runs still stop and wait for approval | Add beforeInput true so the branch check comes first |
| Parallel branches with no fail fast | A failed lint still waits 8 minutes for API tests | Use failFast true or parallelsAlwaysFailFast() |
| No timeout on deploy stages | A hung rollout blocks the pipeline for hours | Add a stage timeout that fits the real duration |

---

## 9. Common Myths

**✅ Pros**

- Reality: more stages does not mean slower builds; parallel stages often make a pipeline faster.
- Reality: a skipped stage is a normal, visible result and shows clearly in the graph.
- Reality: each stage can run on a different agent, label or container.
- Reality: Restart from Stage reruns from any top level stage of a completed Declarative build.

**❌ Cons**

- Myth: every extra stage adds overhead, so fewer stages is always better.
- Myth: a skipped stage means the pipeline is broken.
- Myth: the whole pipeline must run on one machine.
- Myth: if deploy fails you must rerun the whole pipeline from the start.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between a stage and a step? | A step is one action; a stage is a named group of steps with its own agent, conditions, options and post |
| How do you run a stage only on main? | when { branch 'main' } in a multibranch job, or an expression condition otherwise |
| How do you speed up a slow test phase? | parallel nested stages, failFast or parallelsAlwaysFailFast, separate agents |
| Why use agent none with an input stage? | Input is handled before the agent, so no executor is held while waiting |
| Deploy failed after a 30 minute build. What now? | Fix the cause, then Restart from Stage, with preserveStashes so artifacts are still there |

#### A weak answer and a strong one

> Stages are the boxes you see in Jenkins. You write stage and put steps inside it.

> A stage is a named phase in a Declarative pipeline with its own agent, when condition, timeout or retry, input approval and post block. In my last pipeline I used agent none at the top, ran three test stages in parallel with fail fast, guarded deploy with when branch main and beforeAgent true, and kept stashes so we could restart from Deploy. The run went from 34 to 13 minutes.

The strong answer explains what a stage controls, not just how it looks, and adds real numbers.

---

## 11. How Nakul's Story Ended, and Your Turn

Nakul rolled out the new Jenkinsfile in one week. These are the steps that worked:

1. Read the old 300 line script and mark where each phase starts and ends.
2. Create one stage per phase and move each part of the script into its own `steps` block.
3. Switch the top level agent to `agent none` and give each stage a label.
4. Put the three test suites inside a `parallel` stage and turn on `parallelsAlwaysFailFast()`.
5. Guard image and deploy stages with `when { branch 'main' }`.
6. Add timeouts to Build and Deploy, `retry(2)` to Deploy, and an approval stage with a submitter group.

The run time dropped from 34 minutes to about 13. Failures now show as a red box named Lint or API Tests, and feature branches show Docker Image, Approval and Deploy as skipped, so the 18 minute accident cannot repeat.

#### Try This Today

- **Start Jenkins locally for free:** `docker run -p 8080:8080 -p 50000:50000 jenkins/jenkins:lts-jdk21`, then finish setup with the suggested plugins.
- **Create a Pipeline job:** paste a pipeline with Build, a parallel Tests stage with two nested stages that just run `echo` and `sleep 5`, and a Deploy stage with `when { expression { params.DEPLOY } }` and a boolean parameter.
- **Break it on purpose:** make one parallel branch run `exit 1` and compare runs with and without `failFast true`.

---

## 12. Key Takeaways

- A stage is a named phase that groups steps and gets its own result, timing and box in the UI.
- Each stage holds exactly one of steps, stages, parallel or matrix, plus optional agent, when, options, environment, tools, input and post.
- Use `when` to skip stages so they show as skipped, and add `beforeAgent true` to avoid wasting executors.
- Parallel stages with fail fast cut test time to the slowest suite.
- Pair `agent none` with input stages, and use `preserveStashes` so Restart from Stage works.
- Next up is **Shared Libraries (Concept)**, which shows how to move repeated stage logic out of dozens of Jenkinsfiles into one versioned library.
