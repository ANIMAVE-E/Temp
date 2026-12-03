# Jenkins Architecture

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jenkins-architecture

Pranav was the only DevOps engineer at a logistics startup in Pune that tracked about 40,000 parcels a day. Every one of their 11 services was built and deployed by a single Jenkins server: one EC2 machine with 8 GB of RAM, 4 executors and a 200 GB disk. It had been set up three years earlier by someone who had since left, and nobody had touched its settings since.

On a busy Tuesday afternoon, three Maven builds and an Angular build started at the same time on that one machine. Memory ran out, the Linux OOM killer picked the biggest process, and the biggest process was Jenkins itself. The web UI went blank. Sixty developers could not merge or deploy for two hours and ten minutes, and a hotfix for a broken rider app screen sat waiting the whole time. When Pranav finally logged in, the disk was also at 94%, mostly old build logs.

The real problem was not a bug. It was architecture. Jenkins was doing two very different jobs on one box: being the brain that schedules work, and being the muscle that runs heavy builds. This lesson explains how Jenkins is meant to be built, so you can avoid Pranav's Tuesday.

![Map of this topic. A black header node, Jenkins Architecture, points to six parts. In yellow: the controller, the brain with the queue and plugins, and JENKINS_HOME, where all state lives. In white: agents and executors, where builds really run, Pranav's outage, one VM doing everything, and life of a build, from trigger to result. In grey: interview questions, what they really ask.](../images/ci-cd-jenkins-architecture/1796024738814-433739349.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Jenkins Architecture Means

> 💡 **In one line**
> 
> Jenkins architecture is the split between one **controller**, a Java web application that holds configuration, schedules builds and serves the UI, and many **agents**, machines or containers that actually run the build steps on their **executors**.

Jenkins is an open source automation server written in Java. It started life in 2004 as Hudson at Sun Microsystems and was renamed Jenkins in 2011. It runs as a single Java process that serves a web UI on port `8080` by default, and almost every feature you use, from Git checkout to Slack alerts, comes from a plugin.

The old documentation called the controller the *master* and agents *slaves*. The project replaced those words with controller and agent in 2020, and in 2021 the master node itself was renamed the **Built-In Node**. You will still hear "master" in older companies and interview questions, so know both.

> The controller decides what runs and where. Agents do the running. Keep that line clear and most Jenkins problems get easier.

---

## 2. The Parts and What Each One Does

![Jenkins architecture. Top row: people and Git, meaning the UI, webhooks and API, send requests to the controller, shown in black, which holds the queue, scheduler and plugins. The controller reads and writes JENKINS_HOME in yellow, which stores config, jobs and history. Below, the controller sends work to three kinds of agents: a Linux VM agent with 4 executors, a Docker agent with 2 executors, and Kubernetes pods, one per build.](../images/ci-cd-jenkins-architecture/1796024739656-587702583.png)

*One controller, many agents. State lives only on the controller.*

| Part | What it is | What it does |
|---|---|---|
| Controller | The Jenkins Java process with its web UI | Stores config, schedules builds, serves UI and API, keeps build records |
| Node | Any machine Jenkins can run work on | The controller's own Built-In Node counts as one, every agent is another |
| Agent | A machine, VM or container connected to the controller | Runs build steps such as sh, mvn, npm and docker build |
| Executor | A slot on a node for one build at a time | 4 executors on an agent means up to 4 parallel builds there |
| Label | A tag on a node such as linux, docker, arm64 | Lets a job ask for the right kind of machine |
| Build queue | A waiting list kept by the controller | Holds builds until a matching executor is free |
| Plugins | Extensions installed from the update center | Add Git, Pipeline, credentials, Kubernetes agents and about everything else |
| JENKINS_HOME | One directory on the controller's disk | Holds every job, build log, plugin, user and encrypted secret |

Agents talk to the controller through a library called **Remoting**. The controller either opens the connection itself over SSH, or the agent dials in, either on the TCP agent port (often fixed at `50000`) or over WebSocket on the normal HTTPS port. The next lesson covers these connection styles in detail.

---

## 3. The Life of One Build

Follow one push to the `orders-api` repository and you see every part working together.

![Life of one build in two rows. Top row: a trigger, a webhook or a click, goes into the build queue in yellow, which waits for an executor, then an agent executor runs checkout, build and test. Bottom row: logs stream back over Remoting, the controller stores the log and artifacts, shown in yellow, and the final result in black is SUCCESS or FAILURE.](../images/ci-cd-jenkins-architecture/1796024740430-768801837.png)

*The controller only coordinates. The heavy work happens on the agent.*

1. **Trigger:** GitHub sends a webhook to `https://ci.example.in/github-webhook/`, or someone clicks Build Now.
2. **Queue:** the controller creates a build and puts it in the queue. If the job asks for label `linux` and every Linux executor is busy, it waits here.
3. **Assign:** when an executor frees up on a matching node, the controller hands the build to it.
4. **Run:** the agent checks out code into its workspace and runs the steps. The CPU and RAM cost is paid on the agent.
5. **Report:** console output streams back to the controller as it happens. Test reports and archived files are copied to the controller.
6. **Record:** the controller writes the result, log and artifacts into `JENKINS_HOME` and fires notifications.

> **Note**
> 
> In a Pipeline job, the Groovy logic of the Jenkinsfile itself runs inside the controller, while steps like `sh` run on the agent. That is why heavy loops and parsing belong in shell scripts on the agent, not in Groovy.

---

## 4. Inside JENKINS_HOME

Jenkins has no database. Everything is XML files and folders inside `JENKINS_HOME`. On a Linux package install it is `/var/lib/jenkins`; in the official Docker image it is `/var/jenkins_home`. Here is what Pranav found on the old server.

```bash
sudo ls -1 /var/lib/jenkins
sudo du -sh /var/lib/jenkins/* | sort -h | tail -5
```

*List the top level of JENKINS_HOME, then show the five biggest folders.*

```plaintext
config.xml
credentials.xml
fingerprints
hudson.model.UpdateCenter.xml
jobs
logs
nodes
plugins
secrets
updates
userContent
users
workspace
412M	/var/lib/jenkins/fingerprints
890M	/var/lib/jenkins/plugins
2.1G	/var/lib/jenkins/logs
38G	/var/lib/jenkins/workspace
146G	/var/lib/jenkins/jobs
```

| Path | What it holds | Back it up? |
|---|---|---|
| config.xml | Global settings, security realm, number of executors | Yes |
| jobs/NAME/config.xml | One job's definition | Yes |
| jobs/NAME/builds/42/ | Build 42's log, result and test reports | Recent ones, yes |
| secrets/ and credentials.xml | Encryption keys and encrypted credentials | Yes, always together |
| plugins/ | Installed plugin files (.jpi) | Yes, or rebuild from a plugin list |
| nodes/ | Agent definitions | Yes |
| workspace/ | Checked out code for builds on the Built-In Node | No, it can be recreated |

The 146 GB under `jobs` was years of builds that nobody ever deleted. The 38 GB of `workspace` meant builds were running on the controller itself. Both were warning signs.

---

## 5. Running the Controller as Code

A controller configured by clicking is hard to rebuild. Pranav rebuilt it as a Docker image with a fixed plugin list and the **Configuration as Code** plugin (JCasC), which reads a YAML file at startup.

```dockerfile
FROM jenkins/jenkins:lts-jdk21
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false -Xms2g -Xmx2g"
ENV CASC_JENKINS_CONFIG=/var/jenkins_conf/jenkins.yaml
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt
COPY jenkins.yaml /var/jenkins_conf/jenkins.yaml
```

*The official LTS image on Java 21, with the setup wizard turned off and a fixed 2 GB heap.*

```plaintext
configuration-as-code
git
workflow-aggregator
credentials-binding
ssh-slaves
kubernetes
timestamper
```

*plugins.txt: one plugin ID per line. ssh-slaves is still the real ID of the SSH Build Agents plugin.*

```yaml
jenkins:
  systemMessage: "Managed by Configuration as Code. Change it in Git, not in the UI."
  numExecutors: 0
  mode: EXCLUSIVE
  securityRealm:
    local:
      allowsSignup: false
      users:
        - id: "admin"
          password: "${JENKINS_ADMIN_PASSWORD}"
  authorizationStrategy:
    loggedInUsersCanDoAnything:
      allowAnonymousRead: false
unclassified:
  location:
    url: "https://ci.example.in/"
```

*jenkins.yaml: zero executors on the controller, no sign up, and the admin password read from an environment variable.*

```bash
docker build -t ci-controller:1.0 .
docker run -d --name jenkins --restart unless-stopped \
  -p 8080:8080 -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -e JENKINS_ADMIN_PASSWORD \
  ci-controller:1.0
```

*Build the image and start the controller. Port 8080 is the UI, port 50000 is for inbound agents, and the named volume keeps JENKINS_HOME across restarts.*

The line `numExecutors: 0` is the most important one. It tells Jenkins never to run builds on the controller, so a runaway Maven build can only hurt an agent, never the brain.

---

## 6. Asking Jenkins What It Is Doing

Every page in Jenkins has a JSON version: add `/api/json` to the URL. Use an API token from your user profile, never your password.

```bash
curl -s -u pranav:"$JENKINS_TOKEN" \
  'https://ci.example.in/computer/api/json?tree=computer[displayName,numExecutors,offline]'
```

*List every node with its executor count and whether it is online.*

```plaintext
{"_class":"hudson.model.ComputerSet","computer":[
 {"_class":"hudson.model.Hudson$MasterComputer","displayName":"Built-In Node","numExecutors":0,"offline":false},
 {"_class":"hudson.slaves.SlaveComputer","displayName":"linux-build-01","numExecutors":4,"offline":false},
 {"_class":"hudson.slaves.SlaveComputer","displayName":"linux-build-02","numExecutors":4,"offline":false}]}
```

```bash
curl -s -u pranav:"$JENKINS_TOKEN" \
  'https://ci.example.in/queue/api/json?tree=items[task[name],why]'
```

*Show what is waiting in the queue and why.*

```plaintext
{"_class":"hudson.model.Queue","items":[
 {"_class":"hudson.model.Queue$BuildableItem","task":{"_class":"org.jenkinsci.plugins.workflow.job.WorkflowJob","name":"orders-api"},"why":"Waiting for next available executor on ‘linux’"}]}
```

These outputs are from a controller like Pranav's after the rebuild; your node names will differ. A long queue with all agents busy means you need more executors. A long queue with idle agents usually means a label mismatch.

---

## 7. Pranav's Rebuild

Over one weekend Pranav split the brain from the muscle. The old VM stayed online until the new setup proved itself.

1. **New controller:** a 4 vCPU, 16 GB VM running the Docker image above, with zero executors.
2. **Two Linux agents:** 8 vCPU machines with 4 executors each and the labels `linux maven node`.
3. **Build retention:** every job keeps the last 30 builds using `buildDiscarder(logRotator(numToKeepStr: '30'))`, which cut `jobs/` from 146 GB to 9 GB.
4. **Backups:** a nightly snapshot of the `jenkins_home` volume, skipping `workspace/`, with `secrets/` always included.
5. **Monitoring:** an alert when the queue stays above 10 items for 15 minutes, or when free disk on the controller drops below 20%.

> 💡 **Why this works**
> 
> Builds are bursty and greedy. Scheduling is light but must never stop. When they share one machine, the greedy part eventually starves the part that must never stop. Separate them, and a crashed build costs one build, not the whole team's afternoon.

Two months later another Maven build ran out of memory. This time the OOM killer stopped one process on `linux-build-02`, the build was retried on `linux-build-01`, and nobody outside the team noticed. Deploy waits dropped from 20 minutes at peak to under 3.

---

## 8. Common Myths

**✅ Pros**

- Reality: Jenkins is still widely used in Indian banks, telecom and large product companies, often with hundreds of jobs.
- Reality: the controller should run zero builds; its job is scheduling and record keeping.
- Reality: a standard controller is a single active process; high availability means fast restore from backup or a paid distribution.
- Reality: plugins are powerful but each one adds upgrade risk, so keep the list short and pinned.

**❌ Cons**

- Myth: Jenkins is dead now that GitHub Actions and GitLab CI exist.
- Myth: running builds on the controller is fine for a small team.
- Myth: you can run two open source controllers on the same JENKINS_HOME for HA.
- Myth: more plugins means a better Jenkins.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Builds on the Built-In Node | A heavy build crashes or slows the controller, and builds can read JENKINS_HOME | Set the controller's executors to 0 and use agents |
| No build retention | jobs/ grows until the disk fills and Jenkins stops | Use buildDiscarder in every job |
| Backing up without secrets/ | Restored credentials cannot be decrypted | Back up secrets/ and credentials.xml together |
| Updating plugins in the UI on Friday evening | One incompatible plugin breaks every pipeline | Pin plugins in plugins.txt and test updates on a copy first |
| Exposing port 8080 to the internet | Anyone can probe the login page and old plugins | Put Jenkins behind a reverse proxy with HTTPS and a VPN or IP allowlist |

---

## 10. Interview Questions on This Topic

Jenkins architecture is a favourite opening question for DevOps roles in service companies and banks.

| Question | What a strong answer includes |
|---|---|
| Explain Jenkins architecture. | Controller schedules and stores, agents run builds, executors are slots, labels match jobs to agents |
| What is JENKINS_HOME? | The directory with all config, jobs, builds, plugins and secrets; no separate database |
| Why set executors to 0 on the controller? | Protects stability and security; builds should never touch JENKINS_HOME |
| A build is stuck in the queue. How do you debug it? | Read the why message, check label expressions, node status and free executors |
| How do you back up Jenkins? | Snapshot JENKINS_HOME minus workspaces, keep secrets with credentials, test restores, keep config as code |

#### A weak answer and a strong one

> Jenkins has a master and slaves. The master gives jobs to slaves and they run them.

> Jenkins has one controller, a Java app that serves the UI, keeps the queue and stores everything in JENKINS_HOME as XML files. Builds run on agents connected over SSH or inbound connections, and each agent has executors, which are slots for one build each. Labels decide which agent a job can use. In my last setup I set the controller to zero executors, added build retention and managed config with JCasC, which fixed our OOM crashes.

The strong answer uses current terms, explains where state lives and ends with a real decision and its result.

---

## 11. Try This Today

You can see the whole architecture on your laptop in about 30 minutes, for free.

- **Start a controller:** run `docker run -d -p 8080:8080 -v jenkins_home:/var/jenkins_home --name jenkins jenkins/jenkins:lts-jdk21`.
- **Unlock it:** print the first password with `docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword` and finish the wizard.
- **Explore the files:** run `docker exec jenkins ls /var/jenkins_home` and match each folder to the table above.
- **Use the API:** open `http://localhost:8080/computer/api/json?pretty=true` while logged in and find the Built-In Node and its executor count.
- **Change one thing:** set the Built-In Node's executors to 0 under Manage Jenkins, Nodes, then start a job and read the queue's why message.

---

## 12. Key Takeaways

- Jenkins has one controller that schedules and stores, and agents that run builds on executors.
- Master and slave are the old names; controller, agent and Built-In Node are the current ones.
- All state lives in JENKINS_HOME as files, so retention, backups and the secrets folder matter.
- Set the controller's executors to 0 and keep its configuration in code with JCasC.
- The REST API at /api/json shows nodes and the queue when the UI is not enough.
- Next up is **Jenkins Master/Agent**, which shows how to connect agents over SSH, inbound WebSocket and Kubernetes, and how labels send each build to the right machine.
