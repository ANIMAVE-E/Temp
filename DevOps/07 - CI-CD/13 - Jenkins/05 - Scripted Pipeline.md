# Scripted Pipeline

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-scripted-pipeline

Aditya joined a logistics startup in Gurugram as the second DevOps engineer. The company tracked about 9,000 delivery trucks across North India, and all 18 of its backend services lived in one Git monorepo. Every push to main ran a Jenkins pipeline that built and tested all 18 services, one after another. It took 52 minutes, even when someone had only changed a log message in the billing service.

Developers had started batching changes to avoid the wait, which made each release riskier. Aditya wanted something simple to say and hard to express in a fixed template: look at what changed, then build only those services, all at the same time, each on its own agent. The list of stages had to be decided at run time. That is the job **Scripted Pipeline** was made for.

![Map of this topic. A black header node says Scripted Pipeline and points to six parts in a dashed box. In yellow: node and stage, the building blocks, and dynamic parallel, build only what changed. In white: Groovy power with loops, if, try and catch, CPS and the sandbox, why the rules exist, and Declarative vs Scripted, when to pick which. In grey: interview questions, what they really ask.](../images/ci-cd-scripted-pipeline/1796023353808-543268692.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scripted Pipeline Is

> 💡 **In one line**
> 
> Scripted Pipeline is the original Jenkins pipeline syntax, where the Jenkinsfile is a Groovy program built from steps like `node`, `stage` and `sh`, so you can use variables, loops, conditions and error handling to decide at run time what the build does.

There is no `pipeline { }` block, no fixed sections and no up front validation of structure. The file is code, and Jenkins runs it top to bottom. If you can write it in Groovy and the sandbox allows it, the pipeline can do it.

Both styles run on the same Pipeline engine and use the same steps. Declarative is easier to read and review, so most teams start there. Scripted is what you reach for when the shape of the build depends on data: which folders changed, which regions to deploy to, or how many test shards to split into.

---

## 2. The Building Blocks: node and stage

A Scripted Pipeline usually starts with `node`, which asks Jenkins for an executor and a workspace, and splits the work into `stage` blocks so the stage view still shows progress.

```groovy
node('linux') {
    stage('Checkout') {
        checkout scm
    }
    stage('Build') {
        sh './gradlew build'
    }
}
```

*The smallest useful Scripted Pipeline. Unlike Declarative, nothing is checked out until you call `checkout scm` yourself.*

- **node('linux'):** allocates an executor on an agent with the label `linux` and gives you a workspace. All file and shell steps must run inside a node.
- **stage('Build'):** only names a section for the stage view. It does not allocate anything.
- **checkout scm:** clones the same repository and commit the Jenkinsfile came from. In Scripted, it never happens automatically.
- **sh, dir, withEnv:** the same steps Declarative uses. `dir('services/billing')` changes the working folder for the steps inside it.

Build settings that Declarative puts in `options` and `parameters` are set in Scripted with the `properties` step, as you will see in Aditya's file below.

---

## 3. Where Your Groovy Actually Runs

This is the most important idea in Scripted Pipeline, and the one that causes most production pain. Your Groovy logic, the `if` statements, loops and string handling, runs on the **Jenkins controller**. Only steps like `sh`, `git` and `junit` run on the agent.

![Where Scripted Pipeline code runs, top to bottom. A black node, the Jenkinsfile, Groovy code in Git. Then the controller CPS engine, which runs the Groovy logic, in yellow. Then node('linux'), which grabs an agent executor. Then steps on the agent such as sh, git, make and docker. At the bottom, back to the controller, logs and return values, in yellow.](../images/ci-cd-scripted-pipeline/1796023354681-898010964.png)

*Groovy logic runs on the controller. Heavy work belongs in sh steps on the agent.*

Jenkins runs pipeline Groovy through an interpreter called **CPS**, short for continuation passing style. CPS saves the state of your program after each step, so a pipeline can survive a controller restart and continue where it stopped. The price is that every variable alive across a step must be serialisable, and many Groovy features work differently or slower than in normal Groovy.

| Runs on the controller | Runs on the agent |
|---|---|
| if, for, try and catch, variables | sh, bat, powershell |
| String and list handling | git, checkout, make, docker |
| Building the parallel branch map | Shell and Python helper scripts |
| Groovy maps, lists and closures | Compilers, test runners, scanners |

> **Note**
> 
> Rule of thumb: if a piece of logic loops over thousands of items or parses large files, put it in a shell or Python script and call it with `sh`. A busy controller slows every pipeline in the company, not only yours.

---

## 4. Aditya's Dynamic Monorepo Pipeline

Here is the file Aditya wrote. It finds which service folders changed since the last successful build, then builds only those, in parallel, each on its own agent.

```groovy
properties([
    buildDiscarder(logRotator(numToKeepStr: '30')),
    disableConcurrentBuilds(),
    parameters([
        booleanParam(name: 'BUILD_ALL', defaultValue: false, description: 'Build every service')
    ])
])

node('linux') {
    def services = []

    stage('Checkout') {
        def scmVars = checkout scm
        env.BASE_COMMIT = scmVars.GIT_PREVIOUS_SUCCESSFUL_COMMIT ?: 'HEAD~1'
    }

    stage('Detect changes') {
        def cmd = params.BUILD_ALL ? 'ls services' : 'git diff --name-only "$BASE_COMMIT" HEAD -- services/ | cut -d/ -f2 | sort -u'
        services = sh(script: cmd, returnStdout: true).trim().tokenize('\n')
        echo "Services to build: ${services}"
    }

    stage('Build services') {
        if (services.isEmpty()) {
            echo 'No service changed, nothing to build'
            return
        }
        def branches = [:]
        for (svc in services) {
            def name = svc
            branches[name] = {
                node('linux') {
                    checkout scm
                    dir("services/${name}") {
                        sh 'make test image'
                    }
                }
            }
        }
        branches.failFast = true
        parallel branches
    }
}
```

*A Scripted Jenkinsfile that decides its parallel branches at run time from `git diff`.*

- **properties([...]):** keeps 30 builds, blocks concurrent runs and adds a `BUILD_ALL` checkbox. Jenkins applies these job settings when the pipeline runs, so a new parameter appears after the first build.
- **checkout scm returns a map:** with values like `GIT_COMMIT` and `GIT_PREVIOUS_SUCCESSFUL_COMMIT`. The Elvis operator `?:` falls back to `HEAD~1` on the very first build.
- **sh with returnStdout:** captures the command output as a string. `tokenize` splits it into a list of service names.
- **def name = svc:** copies the loop variable before the closure captures it. Groovy closures capture the variable, not its value at that moment, so without the copy every branch can end up building the last service.
- **node inside each branch:** gives every service its own executor and workspace, so parallel builds never write over each other.
- **branches.failFast = true:** aborts the other branches as soon as one fails, which saves agent time.

A push that touched billing and tracking produced this log. It is a trimmed excerpt from a recent Jenkins LTS controller; your commit IDs and agent names will differ.

```plaintext
[Pipeline] { (Detect changes)
[Pipeline] sh
+ git diff --name-only 4f2a91c8e1d07b6a2c3f9e0d5b4a1c7e8f6d2b90 HEAD -- services/
+ cut -d/ -f2
+ sort -u
[Pipeline] echo
Services to build: [billing, tracking]
[Pipeline] }
[Pipeline] stage
[Pipeline] { (Build services)
[Pipeline] parallel
[Pipeline] { (Branch: billing)
[Pipeline] { (Branch: tracking)
[Pipeline] node
Running on linux-agent-05 in /home/jenkins/workspace/fleet-monorepo_main
[Pipeline] node
Running on linux-agent-06 in /home/jenkins/workspace/fleet-monorepo_main
...
[Pipeline] End of Pipeline
Finished: SUCCESS
```

![Dynamic parallel flow from top to bottom: checkout with checkout scm, then detect changes where git diff lists folders, in yellow, then a branch map with one closure each. The map fans out into two parallel branches, billing and tracking, each with its own node and own workspace. Both lead to a black build result node that fails fast if one fails.](../images/ci-cd-scripted-pipeline/1796023355418-60428187.png)

*The number of parallel branches is decided at run time. Change one service and only one branch runs.*

---

## 5. Error Handling, Timeouts and Retries

In Scripted you handle failures with plain Groovy `try`, `catch` and `finally`, wrapped around steps like `timeout` and `retry`.

```groovy
node('linux') {
    try {
        stage('Integration tests') {
            timeout(time: 20, unit: 'MINUTES') {
                retry(2) {
                    sh './scripts/integration-test.sh'
                }
            }
        }
    } catch (err) {
        currentBuild.result = 'FAILURE'
        echo "Integration tests failed: ${err}"
        throw err
    } finally {
        junit allowEmptyResults: true, testResults: '**/build/test-results/**/*.xml'
        cleanWs()
    }
}
```

*`finally` plays the role of Declarative's `post { always { } }`.*

- **timeout:** aborts the block after 20 minutes. Without it, a hung test holds an executor until someone notices.
- **retry(2):** runs the block up to two times in total. Use it for flaky network calls, not to hide real test failures.
- **currentBuild.result:** sets the build colour. Valid values include SUCCESS, UNSTABLE, FAILURE and ABORTED.
- **throw err:** re-throws so the build really fails. Swallowing the error leaves a green build that did nothing useful.

A subtle trap: a bare `catch (err)` also catches the exception Jenkins throws when someone clicks Abort or a timeout fires. If you swallow it, aborted builds keep running. Re-throw it, or use the `catchError` step when you want a stage to fail without stopping the build.

---

## 6. CPS Errors and the Script Sandbox

Aditya's first version read a services.json file with Groovy's `JsonSlurper` and kept the result in a variable while calling `sh`. The build died with this error:

```plaintext
java.io.NotSerializableException: groovy.json.internal.LazyMap
```

CPS tried to save the program state at the `sh` step, and the map JsonSlurper returns cannot be serialised. The fix was to use `readJSON` from the Pipeline Utility Steps plugin, which returns data CPS can save.

```groovy
def config = readJSON file: 'services.json'
echo "Owners: ${config.owners}"
```

*`readJSON` runs as a pipeline step and returns serialisable data.*

For pure helper functions that do not call any steps, you can mark the method `@NonCPS`. It then runs as normal Groovy, faster, but it cannot call `sh` or other steps and its state is not saved.

Pipelines from Git also run inside the **Groovy sandbox**. Methods that are not on the safe list fail with a `RejectedAccessException`, such as *Scripts not permitted to use staticMethod jenkins.model.Jenkins getInstance*. An admin can approve a signature under Manage Jenkins, In-process Script Approval, but each approval widens what every pipeline can do on the controller. Prefer a plugin step or a shell script over approving internal Jenkins APIs.

---

## 7. Declarative vs Scripted

|  | Declarative | Scripted |
|---|---|---|
| Starts with | pipeline { } | node { } or plain Groovy |
| Structure | Fixed sections, validated before running | Free form Groovy, errors show at run time |
| Checkout | Automatic Declarative: Checkout SCM stage | Only when you call checkout scm |
| Job settings | options, parameters, triggers | properties([...]) step |
| Failure handling | post conditions | try, catch, finally, catchError |
| Dynamic stages | Possible only through a script { } block | Natural with loops and maps |
| Best for | Most application pipelines | Data driven builds, shared library internals |

Many teams mix both: a Declarative Jenkinsfile with a small `script { }` block, or a shared library written in Scripted style that exposes a simple step to Declarative users. Picking Scripted for the whole file should be a deliberate choice, not a habit.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting checkout scm | The workspace is empty and the build fails on missing files | Call checkout scm inside every new node |
| Heavy parsing in Groovy | Controller CPU spikes and every pipeline slows down | Do the work in sh steps on the agent |
| Keeping JsonSlurper results across steps | NotSerializableException at the next step | Use readJSON or keep data in plain types |
| Catching every exception silently | Aborted and timed out builds keep running or turn green | Re-throw, or use catchError |
| Approving internal APIs in Script Approval | Pipelines gain admin level power on the controller | Use plugin steps or shell scripts |
| Parallel branches without their own node | Branches share one workspace and overwrite files | Wrap each branch in its own node |

---

## 9. Common Myths

**✅ Pros**

- Reality: Scripted is still fully supported and powers most shared libraries.
- Reality: Groovy logic runs on the controller, so heavy logic hurts every team on that Jenkins.
- Reality: Declarative and Scripted use the same steps and the same engine.
- Reality: good Scripted files stay short and push real work into sh steps.

**❌ Cons**

- Myth: Scripted Pipeline is deprecated and will stop working soon.
- Myth: pipeline Groovy runs on the agent, so it cannot affect the controller.
- Myth: Scripted has a different, more powerful set of steps.
- Myth: more Groovy in the Jenkinsfile means a better pipeline.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Scripted vs Declarative? | Free Groovy vs fixed structure, same engine and steps, when dynamic logic justifies Scripted |
| How do you build stages dynamically? | A map of closures passed to parallel, each with its own node |
| Where does pipeline Groovy run? | On the controller through CPS; steps like sh run on agents |
| What is NotSerializableException in a pipeline? | CPS saves state at each step; non serialisable objects break it; fix with readJSON or @NonCPS |
| How do you handle errors and cleanup? | try, catch, finally, re-throw, timeout, retry, catchError |

#### A weak answer and a strong one

> Scripted Pipeline is the old syntax with node instead of pipeline. It is more flexible.

> Scripted Pipeline is a Groovy program built from steps like node, stage and sh. The Groovy runs on the controller under CPS, so state must be serialisable, and heavy logic belongs in shell steps. I used it for a monorepo: git diff found the changed services, I built a map of closures, each with its own node, and passed it to parallel with failFast. Average build time dropped from 52 to 14 minutes.

---

## 11. How Aditya's Story Ended, and Your Turn

Two weeks after the switch, the average main branch build took 14 minutes instead of 52, because a typical push touched only one or two services. Controller CPU, which had touched 90% while the JsonSlurper version ran, settled back to normal once parsing moved to `readJSON` and shell scripts. Developers stopped batching changes, and releases went from twice a week to several a day.

> 💡 **What changed**
> 
> Aditya did not add more agents or a faster controller. The win came from letting the pipeline decide its own shape at run time, while keeping the Groovy thin and pushing real work onto agents.

#### Try This Today

Use a free local Jenkins in Docker, as in the previous topic, and a public Git repository you own.

1. Create a repository with folders `services/a`, `services/b` and `services/c`, each holding a small Makefile with a `test` target that runs `echo testing`.
2. Add a Jenkinsfile with the monorepo pipeline above, changing `make test image` to `make test`.
3. Create a Pipeline job that uses Pipeline script from SCM and run it once with BUILD_ALL ticked.
4. Change only `services/b`, push, and confirm the log shows a single parallel branch.
5. Remove `def name = svc`, use `svc` inside the closure and run it with BUILD_ALL ticked. Check the log to see which folder each branch really built.

---

## 12. Key Takeaways

- Scripted Pipeline is a Groovy program made of steps like node, stage and sh, with no fixed structure.
- Use it when the shape of the build depends on data, such as building only the services that changed.
- Groovy logic runs on the controller under CPS, so keep it light and keep state serialisable.
- Handle failures with try, catch and finally, and always re-throw so aborts and real errors stay visible.
- Give every parallel branch its own node, and avoid approving internal Jenkins APIs in Script Approval.
- Next up is **Jenkinsfile**, which covers how the pipeline file lives in Git, how Jenkins finds it and how teams keep it clean across many repositories.
