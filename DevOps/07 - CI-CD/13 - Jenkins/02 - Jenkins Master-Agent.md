# Jenkins Master/Agent

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jenkins-masteragent

Shanaya ran the build platform at a restaurant software company in Hyderabad with about 140 engineers. Their Jenkins controller sent work to two large Linux agents that stayed on day and night. Together they cost about ₹1.4 lakh a month on AWS, and for most of the week they sat idle more than 70% of the time.

Then came release Thursdays. Every team merged at once, the queue climbed past 30 builds, and developers waited up to 40 minutes just for a build to start. The iOS team had it worse: their Mac mini sat in the office behind a NAT router, the controller could not reach it over SSH, so the release builds of the partner app ran on one developer's laptop. When that laptop went for repair, the iOS release slipped by four days.

Shanaya did not need a new CI tool. Shanaya needed to understand how Jenkins agents connect, how labels route builds, and when an agent should live for a month or for five minutes.

![Map of this topic. A black header node, Jenkins Master/Agent, points to six parts. In yellow: controller and agents, who does what, and labels, which send builds to the right box. In white: SSH agents, where the controller dials out, Shanaya's queue with 40 minute release waits, and inbound and Kubernetes agents, which dial in. In grey: interview questions, what they really ask.](../images/ci-cd-jenkins-masteragent/1796024937504-238829722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Master/Agent Model Is

> 💡 **In one line**
> 
> The master/agent model, now called **controller and agents**, means one Jenkins controller schedules every build and keeps the records, while separate agent machines or containers connect to it and run the actual build steps on their executors.

Older blogs say master and slave. Jenkins switched to controller and agent in 2020, and the controller's own node is now the **Built-In Node**. Interviewers still ask "master/slave architecture", so answer with the new words and mention the old ones once.

| Job | Controller | Agent |
|---|---|---|
| Serve the UI and REST API | Yes | No |
| Keep the queue and pick where builds run | Yes | No |
| Store job config, logs and artifacts | Yes, in JENKINS_HOME | No, only a workspace |
| Check out code and run sh, mvn, npm, docker | Should not | Yes |
| Needs Java installed | Yes | Yes, to run the agent process |
| Can be thrown away safely | No | Usually yes |

The agent side runs a small Java program from the **Remoting** library, usually `agent.jar` or `remoting.jar`. Once connected, the controller sends commands over that channel and the agent sends logs and files back.

---

## 2. Three Ways an Agent Connects

The big question is who opens the connection. That decides which firewall ports matter.

![Three agent connection styles. The black controller, ci.example.in, opens an SSH connection on port 22 to an SSH agent, a Linux VM that is always on. An inbound agent, a Mac mini behind NAT, opens a WebSocket connection on port 443 to the controller. A Kubernetes pod created per build, shown in yellow, connects to the controller over WebSocket or TCP port 50000.](../images/ci-cd-jenkins-masteragent/1796024938623-356217734.png)

*With SSH the controller dials out. With inbound and Kubernetes agents the agent dials in.*

| Style | Who connects | Port | Best for |
|---|---|---|---|
| SSH agent | Controller to agent | 22 on the agent | Linux VMs the controller can reach |
| Inbound over TCP | Agent to controller | Agent port on the controller, often 50000 | Agents inside the same network |
| Inbound over WebSocket | Agent to controller | 443, the normal HTTPS port | Agents behind NAT or strict firewalls |
| Cloud agents | Plugin creates a VM or pod, which dials in | Same as inbound | Bursty load, clean environment per build |

Inbound agents used to be called JNLP agents, after an old Java Web Start protocol. The name survives in places like the `/jnlpJars/agent.jar` download path and the `jnlp` container in Kubernetes pods.

---

## 3. Setting Up an SSH Agent

SSH agents are the classic choice for Linux machines. First create a key pair on a safe machine with `ssh-keygen -t ed25519 -f jenkins_agent_key -N "" -C jenkins-agent`, then save the private key in Jenkins as an *SSH Username with private key* credential with ID `jenkins-agent-ssh`.

```bash
sudo useradd -m -s /bin/bash jenkins
sudo apt-get update
sudo apt-get install -y openjdk-21-jre-headless git
sudo -u jenkins mkdir -p /home/jenkins/.ssh /home/jenkins/agent
sudo chmod 700 /home/jenkins/.ssh
sudo install -m 600 -o jenkins -g jenkins jenkins_agent_key.pub /home/jenkins/.ssh/authorized_keys
java -version
```

*On the new agent: a dedicated jenkins user, Java, Git, a work folder and the public key.*

```plaintext
openjdk version "21.0.9" 2025-10-21
OpenJDK Runtime Environment (build 21.0.9+10-Ubuntu-124.04)
OpenJDK 64-Bit Server VM (build 21.0.9+10-Ubuntu-124.04, mixed mode, sharing)
```

*From an Ubuntu 24.04 agent; your patch version will differ.*

Now describe the node on the controller. Clicking through Manage Jenkins, Nodes works, but Shanaya kept it in the Configuration as Code file so the agent comes back after any rebuild.

```yaml
jenkins:
  numExecutors: 0
  nodes:
    - permanent:
        name: "linux-build-01"
        remoteFS: "/home/jenkins/agent"
        numExecutors: 4
        labelString: "linux docker maven"
        mode: EXCLUSIVE
        retentionStrategy: "always"
        launcher:
          ssh:
            host: "10.20.1.15"
            port: 22
            credentialsId: "jenkins-agent-ssh"
            launchTimeoutSeconds: 60
            maxNumRetries: 3
            retryWaitTime: 15
            sshHostKeyVerificationStrategy:
              knownHostsFileKeyVerificationStrategy: {}
```

*A permanent SSH agent with 4 executors, three labels and host key checking against known_hosts.*

- **remoteFS:** the agent's work folder; workspaces and the Remoting jar cache live here.
- **numExecutors:** parallel builds on this agent. A common start is one per 2 vCPUs for compile heavy work.
- **mode: EXCLUSIVE:** only builds that ask for one of its labels may run here. NORMAL means any build can use it.
- **retentionStrategy: always:** keep the agent online as much as possible.
- **sshHostKeyVerificationStrategy:** protects against a fake host. Never pick the non verifying option in production.

```plaintext
[SSH] Opening SSH connection to 10.20.1.15:22.
[SSH] SSH host key matches key in Known Hosts file. Connection allowed.
[SSH] Authentication successful.
[SSH] Starting agent process: cd "/home/jenkins/agent" && java -jar remoting.jar -workDir /home/jenkins/agent -jar-cache /home/jenkins/agent/remoting/jarCache
Agent successfully connected and online
```

*The agent's log page on the controller, trimmed and without timestamps.*

---

## 4. Inbound Agents Over WebSocket

The office Mac mini could reach the internet but nothing could reach it. That is exactly the inbound case. Shanaya created a permanent node called `mac-ios-01` with label `macos` and launch method *Launch agent by connecting it to the controller*, with WebSocket ticked. Jenkins then shows a secret for that node.

```bash
curl -sO https://ci.example.in/jnlpJars/agent.jar
echo "$AGENT_SECRET" > secret-file
java -jar agent.jar -url https://ci.example.in/ \
  -name mac-ios-01 -secret @secret-file \
  -webSocket -workDir /Users/jenkins/agent
```

*Run on the Mac mini as the jenkins user. The @ prefix reads the secret from a file so it stays out of the process list.*

```plaintext
INFO: Using /Users/jenkins/agent/remoting as a remoting work directory
INFO: Setting up agent: mac-ios-01
INFO: WebSocket connection open
INFO: Connected
```

*Agent output on the Mac mini, trimmed.*

Only outbound HTTPS is needed, so no router changes. On macOS, Shanaya wrapped this command in a `launchd` job so the agent restarts after a reboot. On Linux the same job is a small `systemd` service.

> **Note**
> 
> Treat the agent secret like a password. Anyone holding it can connect a machine that pretends to be mac-ios-01 and receive its builds, including any credentials those builds use.

---

## 5. Ephemeral Agents on Kubernetes

For the Thursday rush, Shanaya used the **Kubernetes plugin**. Instead of agents waiting all week, the plugin creates a pod when a build needs one and deletes it when the build ends.

![Kubernetes agent lifecycle in two rows. Top row: a build is queued with label k8s-maven, then the plugin creates a pod with a maven container plus a jnlp container, shown in yellow, then the jnlp container dials the controller. Bottom row: steps run inside the maven container, the build ends and logs are saved on the controller, shown in yellow, and finally the pod is deleted in black, with nothing left behind.](../images/ci-cd-jenkins-masteragent/1796024939624-812017400.png)

*Each build gets a fresh pod. The plugin adds the jnlp agent container for you.*

```yaml
apiVersion: v1
kind: Pod
metadata:
  labels:
    app: jenkins-agent
spec:
  containers:
    - name: maven
      image: maven:3.9.9-eclipse-temurin-21
      command: ["sleep"]
      args: ["infinity"]
      resources:
        requests:
          cpu: "1"
          memory: 2Gi
        limits:
          memory: 4Gi
```

*ci/maven-pod.yaml in the repository. The maven container just sleeps; Jenkins runs steps inside it.*

```groovy
pipeline {
    agent {
        kubernetes {
            yamlFile 'ci/maven-pod.yaml'
            defaultContainer 'maven'
        }
    }
    stages {
        stage('Build') {
            steps {
                sh 'mvn -B verify'
            }
        }
    }
}
```

*The Jenkinsfile points at the pod file and runs steps in the maven container by default.*

Every build starts clean, so there is no leftover state from someone else's branch. The cost is a cold start of about 20 to 60 seconds and no warm local cache, so teams often add a shared Maven or npm cache volume or a repository proxy.

---

## 6. Labels and Executors

A label is a tag on a node. A job asks for a **label expression**, and the controller only places the build on a node whose labels match.

```groovy
pipeline {
    agent none
    stages {
        stage('Backend') {
            agent { label 'linux && docker && !arm64' }
            steps {
                sh './mvnw -B verify'
            }
        }
        stage('iOS app') {
            agent { label 'macos' }
            steps {
                sh 'xcodebuild -scheme Partner -destination "platform=iOS Simulator,name=iPhone 16" test'
            }
        }
    }
}
```

*No agent for the whole pipeline; each stage asks for the machine it needs.*

| Expression | Matches |
|---|---|
| linux | Any node with the linux label |
| linux && docker | Nodes with both labels |
| macos \|\| linux | Nodes with either label |
| linux && !arm64 | Linux nodes that are not ARM |
| (linux \|\| macos) && java21 | Parentheses group parts as you would expect |

If no online node matches, the build waits in the queue with a message such as *There are no nodes with the label ‘macos’*. That message is the first thing to read when a build is stuck.

---

## 7. How Shanaya Fixed Release Thursdays

1. **Controller:** executors on the Built-In Node set to 0.
2. **One static SSH agent:** `linux-build-01` kept for long integration tests that gain from a warm cache.
3. **Kubernetes pods for the rush:** a pod template with label `k8s-maven` and a cap of 25 concurrent pods on a cluster that scales nodes up and down.
4. **Mac mini as an inbound agent:** WebSocket over 443, label `macos`, managed by launchd.
5. **Labels in every Jenkinsfile:** no stage left to run "anywhere".
6. **Second static agent removed** once two release Thursdays went smoothly.

> 💡 **The real lesson**
> 
> Long lived agents are fast because they are warm, and risky because they collect leftover state. Short lived agents are clean and elastic, but start cold. Most mature setups use both and let labels decide.

The next release Thursday the queue peaked at 12 builds and no build waited more than 4 minutes to start. Agent cost dropped from ₹1.4 lakh to about ₹78,000 a month, and the iOS release ran on the Mac mini without anyone's laptop.

---

## 8. Common Myths

**✅ Pros**

- Reality: agents need Java and a network path, not a full Jenkins install.
- Reality: inbound agents over WebSocket need only outbound HTTPS from the agent.
- Reality: an agent with access to production credentials is as sensitive as the controller.
- Reality: more executors than the CPU can handle make every build slower.

**❌ Cons**

- Myth: each agent is a small Jenkins server with its own UI.
- Myth: you must open port 50000 on the internet for remote agents.
- Myth: agents are just dumb workers, so their security does not matter.
- Myth: setting 16 executors on a 4 vCPU agent gives you 16 times the speed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving executors on the controller | Builds compete with the scheduler and can read JENKINS_HOME | Set the Built-In Node to 0 executors |
| Non verifying SSH host key strategy | A spoofed host can receive builds and secrets | Use known_hosts or manually trusted keys |
| Builds with no label | Jobs land on whatever node is free, often the wrong OS | Give every stage a label expression |
| Java mismatch on the agent | The agent fails to start with class version errors | Install the Java version the controller supports |
| Agent secret pasted in a shell script | The secret leaks through Git or the process list | Pass it with -secret @file and keep the file private |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain Jenkins master/slave architecture. | Current names, controller schedules and stores, agents run builds over Remoting |
| SSH agent vs inbound agent? | Who opens the connection, ports 22 vs 443 or 50000, NAT and firewall cases |
| What is a label and why use it? | Tags on nodes, label expressions route builds to the right OS and tools |
| Static or Kubernetes agents? | Warm cache vs clean and elastic, cold starts, cost on idle |
| An agent shows offline. What do you check? | Agent log page, Java version, network or port, credentials, disk space on remoteFS |

#### A weak answer and a strong one

> The master distributes jobs to slaves so that builds run faster.

> The controller schedules builds and stores results, and agents run them over a Remoting channel. Linux VMs we reach directly connect over SSH. Machines behind NAT, like our Mac mini, connect inbound over WebSocket on 443. For bursty load we use Kubernetes pod agents that are deleted after each build. Labels route each stage, and the controller has zero executors. That setup took our release day waits from 40 minutes to 4.

The strong answer explains the connection direction, gives a reason for each agent type and ends with a measured result.

---

## 11. Try This Today

You can connect a real agent on your laptop in about 30 minutes for free with Docker.

- **Start a controller:** `docker network create ci`, then `docker run -d --name jenkins --network ci -p 8080:8080 jenkins/jenkins:lts-jdk21`.
- **Create a node:** in Manage Jenkins, Nodes, add a permanent agent named `docker-agent-01` with label `linux`, launched by connecting to the controller with WebSocket ticked.
- **Connect it:** copy the secret and run `docker run -d --init --network ci -e JENKINS_URL=http://jenkins:8080 -e JENKINS_WEB_SOCKET=true -e JENKINS_AGENT_NAME=docker-agent-01 -e JENKINS_SECRET=YOUR_SECRET jenkins/inbound-agent`.
- **Route a build:** create a Pipeline with `agent { label 'linux' }` and `sh 'uname -a'`, then confirm the console says *Running on docker-agent-01*.
- **Break it on purpose:** change the label to `macos` and read the queue message.

---

## 12. Key Takeaways

- Master and slave are now controller and agent; the controller decides, agents run builds.
- SSH agents are reached by the controller; inbound agents dial in over TCP or WebSocket.
- WebSocket inbound agents need only outbound HTTPS, which suits machines behind NAT.
- Kubernetes pod agents give a clean, elastic agent per build at the cost of a cold start.
- Labels and label expressions decide which node a build or stage can use.
- Next up is **Jenkins Pipeline**, which shows how a whole build, test and deploy flow is written as code and runs across these agents.
