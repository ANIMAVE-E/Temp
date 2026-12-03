# Shared Libraries (Concept)

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-shared-libraries-concept

Pihu was a platform engineer at a lending fintech in Ahmedabad with 52 Java microservices, each with its own Jenkinsfile of about 180 lines. They had all started as copies of one file in 2022, and over three years they drifted. Some used JDK 17, some 21. Some had test reports, some did not. Nobody could say which repositories still had an old Maven flag that slowed builds by 4 minutes.

Then the security team asked for a Trivy image scan in every pipeline before the RBI audit. Pihu opened 52 pull requests. It took three weeks, five teams pushed back on review, and after the audit someone found 9 services that had never merged the change. The next request, a Slack alert on failure, would mean another 52 pull requests. Pihu decided the pipeline itself had to live in one place. That place is a Jenkins shared library.

![Map of this topic. A black header node reads Shared Libraries and points to six parts in two rows. The idea, write pipeline code once. Versions and trust, tags, sandbox and reviews. Folder layout, vars, src and resources. Pihu's 52 services, one change and one PR. Loading a library, @Library and the library step. Interview questions, what they really ask.](../images/ci-cd-shared-libraries-concept/1796025442191-553608072.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shared Library Is

> 💡 **In one line**
> 
> A Jenkins shared library is a separate Git repository of Groovy code, such as custom steps, whole pipeline templates and helper classes, that Jenkins loads into any Pipeline so many Jenkinsfiles can reuse the same logic instead of copying it.

Think of it like a normal code library. Instead of every service writing its own build, test, scan and deploy logic, the platform team writes it once as a step such as `javaService()`. Each repository's Jenkinsfile then becomes a short call with a few settings.

The library is versioned with Git tags and branches, so teams can choose when to pick up a change. It is configured once on the Jenkins controller, or on a folder, and given a name that Jenkinsfiles refer to.

---

## 2. Why Copy Paste Pipelines Break Down

| Problem | With copied Jenkinsfiles | With a shared library |
|---|---|---|
| Rolling out a new check | One pull request per repository | One change in the library, then a version bump |
| Consistency | Files drift apart over months | Every service runs the same tested steps |
| Fixing a bug in the pipeline | Find every copy, hope none is missed | Fix once, release a new tag |
| Onboarding a new service | Copy a 180 line file and edit it | Write 3 or 4 lines |
| Who owns the logic | Everyone and nobody | A platform team with code review |

The rule of thumb: once three or more repositories share the same pipeline shape, a shared library usually pays for itself.

---

## 3. The Folder Layout

A shared library repository has a fixed structure. Jenkins looks for three top level folders.

```plaintext
platform-lib/
├── vars/
│   ├── javaService.groovy
│   ├── javaService.txt
│   └── notifySlack.groovy
├── src/
│   └── com/
│       └── finpay/
│           └── ci/
│               └── Versions.groovy
├── resources/
│   └── templates/
│       └── trivy-ignore.yaml
└── test/
    └── groovy/
        └── JavaServiceTest.groovy
```

*Pihu's platform-lib repository. Only vars, src and resources are read by Jenkins; test is for the team's own unit tests.*

- **vars/:** each `.groovy` file becomes a global variable usable as a step. `vars/javaService.groovy` with a `call` method lets a Jenkinsfile write `javaService(...)`. An optional `.txt` file with the same name holds help text shown in the Pipeline Syntax pages.
- **src/:** normal Groovy classes in Java style package folders, imported with `import com.finpay.ci.Versions`.
- **resources/:** non Groovy files such as templates, shell scripts or JSON, read at run time with the `libraryResource` step.

![Shared library layout. A black node, platform-lib repository with reviewed and tagged releases, points to a dashed group of three folders: vars, in yellow, holding custom steps; src, holding Groovy classes; and resources, holding templates and JSON. The group points to a yellow node, 52 Jenkinsfiles of 3 lines each.](../images/ci-cd-shared-libraries-concept/1796025443874-289208769.png)

*One reviewed repository feeds every pipeline in the company.*

---

## 4. Pihu's Library Code

Most teams start with `vars/`, because a custom step is the easiest thing to reuse. Pihu put the whole standard pipeline inside one step. Declarative Pipeline allows this as long as the entire `pipeline { }` block sits inside the `call` method.

```groovy
def call(Map config = [:]) {
    def jdk = config.get('jdk', '21')
    def deployBranch = config.get('deployBranch', 'main')

    pipeline {
        agent { label "linux-jdk${jdk}" }

        options {
            timeout(time: 30, unit: 'MINUTES')
            buildDiscarder(logRotator(numToKeepStr: '30'))
        }

        stages {
            stage('Build') {
                steps {
                    sh 'mvn -B -DskipTests package'
                }
            }
            stage('Test') {
                steps {
                    sh 'mvn -B test'
                }
                post {
                    always { junit 'target/surefire-reports/*.xml' }
                }
            }
            stage('Image Scan') {
                steps {
                    writeFile file: '.trivyignore.yaml', text: libraryResource('templates/trivy-ignore.yaml')
                    sh 'docker build -t app:$GIT_COMMIT .'
                    sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL --ignorefile .trivyignore.yaml app:$GIT_COMMIT'
                }
            }
            stage('Deploy') {
                when { expression { env.BRANCH_NAME == deployBranch } }
                steps {
                    sh "./deploy.sh ${config.service}"
                }
            }
        }

        post {
            failure { notifySlack(channel: config.get('slackChannel', '#builds')) }
        }
    }
}
```

*vars/javaService.groovy: the full standard pipeline, with settings and sensible defaults taken from the config map.*

A second, smaller step sends the Slack alert. It uses the Slack Notification plugin's `slackSend` step, so the plugin must be installed on the controller.

```groovy
def call(Map args) {
    slackSend(
        channel: args.channel,
        color: 'danger',
        message: "${env.JOB_NAME} #${env.BUILD_NUMBER} failed: ${env.BUILD_URL}"
    )
}
```

*vars/notifySlack.groovy: a tiny reusable step that any pipeline can call.*

Helpers that need real logic go in `src/` as classes. Keep them small, because Groovy in a pipeline runs on the controller, not on agents.

```groovy
package com.finpay.ci

class Versions {
    static String imageTag(String branch, String commit) {
        def safe = branch.replaceAll('[^a-zA-Z0-9.-]', '-')
        return "${safe}-${commit.take(7)}"
    }
}
```

*src/com/finpay/ci/Versions.groovy: a helper class that builds a safe Docker tag from a branch and commit.*

---

## 5. How a Jenkinsfile Loads the Library

Here is the complete Jenkinsfile for the `loan-ledger` service after the change:

```groovy
@Library('platform-lib@v2.4.0') _

javaService(service: 'loan-ledger', jdk: '21', slackChannel: '#lending-builds')
```

*The `_` after the annotation is required when it is not attached to an import statement.*

When the build starts, Jenkins reads the annotation, looks up the library named `platform-lib`, checks out tag `v2.4.0` from Git and compiles it before the pipeline runs.

![How a library gets loaded, from top to bottom. The Jenkinsfile uses @Library to ask for platform-lib at v2.4.0. The controller config supplies the name, Git URL and default version. Jenkins does a Git checkout of tag v2.4.0. Then compile and load, in yellow, turns vars into steps and loads src classes. Finally, in black, the pipeline runs and javaService expands into stages.](../images/ci-cd-shared-libraries-concept/1796025443026-224135053.png)

*The library is fetched fresh for each build, at the version the Jenkinsfile asks for.*

On a Jenkins LTS controller the start of the console log looks like this; the revision hash will differ:

```plaintext
Loading library platform-lib@v2.4.0
Attempting to resolve v2.4.0 from remote references...
 > git --version # timeout=10
 > git ls-remote -h -t -- https://github.com/finpay/platform-lib.git # timeout=10
Found match: refs/tags/v2.4.0 revision 8c41d2e07fa93b1c5e6a2d94b0f7e31a6c58d920
...
[Pipeline] Start of Pipeline
[Pipeline] node
```

#### Other ways to load

- **Load implicitly:** a setting on the library so every Pipeline gets it without any annotation. Handy, but every job then moves with the default version.
- **library step:** `library 'platform-lib@v2.4.0'` loads at run time, so the version can come from a parameter.
- **Folder libraries:** configured on a folder, visible only to jobs inside it. Useful when one business unit owns its own library.

---

## 6. Versions and Trust

An admin registers the library under Manage Jenkins, System, in the **Global Trusted Pipeline Libraries** section, with a name, a default version and a Git source. Two settings deserve care.

| Setting | What it does | Pihu's choice |
|---|---|---|
| Name | The name used in @Library | platform-lib |
| Default version | Branch or tag used when a Jenkinsfile gives none | The latest stable tag |
| Allow default version to be overridden | Lets a Jenkinsfile ask for another version | On, so teams can pin |
| Load implicitly | Loads the library into every Pipeline | Off |
| Retrieval method | Where the code comes from, usually Modern SCM with Git | GitHub repo with a read only credential |

#### Pin a version

If Jenkinsfiles use `@Library('platform-lib') _` with a default version of `main`, every merge to the library instantly changes 52 pipelines. One bad commit can break every build at once. Release tags like `v2.4.0` let one pilot service try a new version before the rest move. The option *Allow default version to be overridden* decides whether Jenkinsfiles may ask for a version at all.

#### Know what trusted means

Global libraries are trusted. Their code runs outside the Groovy sandbox and can call any Jenkins or Java API, including reading credentials. Folder level libraries are untrusted and run in the sandbox. So anyone who can merge to a global library can effectively run code on the controller with admin power.

> 💡 **The library is production code**
> 
> A shared library touches every build in the company. Treat it like a product: branch protection, required reviews from the platform team, unit tests with a tool such as JenkinsPipelineUnit, a changelog, and semantic version tags.

---

## 7. Common Myths

**✅ Pros**

- Reality: a library can hold small helper steps; teams do not have to hand over the whole pipeline.
- Reality: pinned tags let each team upgrade when ready, so one change does not hit everyone at once.
- Reality: library code can be unit tested and reviewed like any other code.
- Reality: Groovy logic runs on the controller, so heavy loops and parsing belong in sh scripts on agents.

**❌ Cons**

- Myth: a shared library forces every team into the same rigid pipeline.
- Myth: changing the library always breaks all pipelines together.
- Myth: pipeline code cannot be tested before it runs in Jenkins.
- Myth: library code runs on the agents, so its cost does not matter.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default version set to main with implicit loading | One bad merge breaks every build in minutes | Release tags and pin versions in Jenkinsfiles |
| Anyone can push to the library | Untrusted code runs with full controller access | Branch protection and platform team reviews |
| Heavy Groovy logic in vars | Controller CPU spikes and CPS serialization errors | Keep Groovy thin, do real work in sh steps |
| Hardcoding secrets in the library | Every job and every reader of the repo can see them | Use Jenkins credentials and withCredentials |
| Forgetting the underscore after @Library | The Jenkinsfile fails to compile | Write @Library('name@ver') _ |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Jenkins shared library? | A Git repo of reusable Groovy loaded into pipelines, configured once and versioned |
| vars versus src? | vars files become global steps with call; src holds packaged Groovy classes |
| How do you roll out a library change safely? | Semantic tags, a pilot service first, then version bumps, with tests and reviews |
| Trusted versus untrusted libraries? | Global ones run outside the sandbox; folder ones run sandboxed |
| Where does library code execute? | Groovy on the controller; sh and bat commands on the agent |

#### A weak answer and a strong one

> A shared library is a place where you keep common Groovy code for Jenkins.

> It is a separate Git repository with vars, src and resources folders that Jenkins loads with @Library. We turned 52 copied Jenkinsfiles into one javaService step, pinned by tag, so adding a Trivy scan became one pull request and a version bump. Since global libraries run outside the sandbox, merges need platform team review.

The strong answer covers structure, versioning and security, and shows a real outcome.

---

## 10. How Pihu's Story Ended, and Your Turn

Pihu moved all 52 services in five weeks. These steps worked:

1. Compare the 52 Jenkinsfiles and list what they really share.
2. Create `platform-lib` with `vars/javaService.groovy` holding the common pipeline and sensible defaults.
3. Register it as a global trusted library and protect the main branch.
4. Tag `v1.0.0` and move three pilot services first.
5. Migrate the rest in batches, replacing each 180 line file with a 3 line call.
6. Ship later changes as new tags and bump versions per team.

When the Slack alert request arrived, it was one pull request to `notifySlack` and a tag `v2.4.0`. All 52 services were on it within a week, with no missed repositories.

#### Try This Today

- **Run Jenkins locally for free:** `docker run -p 8080:8080 jenkins/jenkins:lts-jdk21`, then install the suggested plugins.
- **Create a library repo:** on GitHub, add `vars/sayHello.groovy` with `def call(String name) { echo "Hello ${name}" }` and tag it `v1.0.0`.
- **Register and use it:** add it under Global Trusted Pipeline Libraries, then run a Pipeline job with `@Library('my-lib@v1.0.0') _` and `sayHello('Jenkins')`.

---

## 11. Key Takeaways

- A shared library is a Git repository of reusable pipeline code that many Jenkinsfiles load by name.
- vars holds custom steps, src holds classes, resources holds files read with libraryResource.
- Pin release tags so a library change reaches teams only when they bump the version.
- Global libraries are trusted and run outside the sandbox, so guard who can merge.
- Keep Groovy thin, because it runs on the controller.
- Next up is **Credentials Management**, which shows how Jenkins stores secrets and how pipelines and libraries use them without leaking them.
