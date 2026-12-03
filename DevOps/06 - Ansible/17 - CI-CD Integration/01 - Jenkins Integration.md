# Jenkins Integration

*Ansible › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-jenkins-integration

Vanya was the platform engineer at a diagnostics company in Chennai whose patients download lab reports from a web portal, around 4,000 of them every evening. The portal ran on 14 Ubuntu VMs, 4 for staging and 10 for production, all configured with Ansible. Deployments went through Jenkins, but only in name. A freestyle job called `deploy-prod` ran a shell command on the Jenkins controller itself, and the vault password sat in a plain file in the Jenkins home folder.

One Tuesday at 6:50 PM, two engineers pressed Build within 40 seconds of each other. One was shipping hotfix 3.8.1. The other had opened the job to check something and clicked Build with the old default of 3.7.9 still filled in. The job allowed concurrent builds, so both playbooks ran against the same 10 servers at once. Half the servers ended on one version and half on the other, and report downloads failed for 28 minutes.

The fix was not a different tool. Jenkins could do the job well, it just had to be set up properly: the pipeline in Git, Ansible on a dedicated agent, secrets in the credentials store, one build at a time and a human approval before production. This lesson builds that pipeline step by step.

![Map of this topic. At the top is Jenkins Integration. Below it are six parts: controller and agent, where builds run. The Jenkinsfile, with four stages. An Ansible agent, with pinned versions. Vanya's double deploy, two builds and one cluster. Credentials, the SSH key and vault file. And interview questions, what they really ask.](../images/ansible-jenkins-integration/1796033054030-911098458.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Jenkins Integration Means

> 💡 **In one line**
> 
> Jenkins integration means a Jenkinsfile stored in the same repository as your playbooks tells Jenkins to check out a known commit on an agent that has Ansible installed, inject the SSH key and vault password from the Jenkins credentials store, and run `ansible-playbook` with a full log of who ran what and when.

Ansible does not change at all. The same `ansible-playbook` command you run on a laptop runs inside a pipeline stage. What Jenkins adds is everything around it: a trigger, a clean checkout, secrets that never live in the repo, a lock so two runs cannot collide, an approval step and a build history you can search.

This module covers three CI systems: Jenkins, GitHub Actions and GitLab CI. Jenkins comes first because many Indian companies, especially banks, insurers and large service firms, still run it on their own servers.

---

## 2. The Moving Parts

A Jenkins setup has a **controller** that stores jobs, credentials and build history, and one or more **agents** that do the actual work. Running builds on the controller itself is a security risk and Jenkins warns against it, because a build there can read every secret Jenkins holds.

![Jenkins and Ansible architecture from top to bottom. The Git repository holds the playbooks and the Jenkinsfile. The Jenkins controller, highlighted in yellow, schedules builds and holds credentials. It sends the build to an agent labelled ansible that has pinned Ansible in a virtual environment. The credentials store also feeds the agent with the SSH key and vault password. The agent connects to the target servers over SSH on port 22.](../images/ansible-jenkins-integration/1796033055206-782651006.png)

*The controller decides; the agent runs Ansible and is the only machine that talks to your servers.*

| Plugin or feature | What it gives you | Used in this lesson for |
|---|---|---|
| Pipeline | Jenkinsfile support, declarative syntax | The whole pipeline |
| Credentials Binding | withCredentials, file and sshUserPrivateKey bindings | SSH key and vault password |
| Git | Checkout from a repository | Pipeline from SCM |
| Workspace Cleanup | cleanWs step | Removing files after every build |
| Ansible plugin | ansiblePlaybook step | An optional shorter syntax |

Place the agent where it can reach your servers on port 22, for example a small VM inside the same VPC or data centre network. Then you never need to open SSH to the internet for deployments.

---

## 3. Preparing an Ansible Agent

Pin every version in files kept in the repository. If the agent upgrades Ansible on its own, a playbook that worked yesterday can behave differently today.

```plaintext
ansible-core==2.21.6
ansible-lint==26.11.1
boto3==1.44.14
```

*`requirements.txt` for Python packages.*

```yaml
collections:
  - name: amazon.aws
    version: ">=12.0.0,<13.0.0"
  - name: community.general
```

*`requirements.yml` for Ansible collections.*

```bash
#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update
sudo apt-get install -y python3-venv openjdk-21-jre-headless git
sudo python3 -m venv /opt/ansible
sudo /opt/ansible/bin/pip install -r requirements.txt
sudo ln -sf /opt/ansible/bin/ansible /opt/ansible/bin/ansible-playbook /opt/ansible/bin/ansible-galaxy /opt/ansible/bin/ansible-lint /usr/local/bin/
sudo ansible-galaxy collection install -r requirements.yml -p /usr/share/ansible/collections
ansible --version
```

*Run once on a fresh Ubuntu 24.04 VM that will become the agent. Ansible goes into its own venv and the commands are linked into `/usr/local/bin`, so every build finds them on the PATH.*

The last line prints the versions. On the agent Vanya built, the output started like this; your paths will match if you follow the same layout.

```plaintext
ansible [core 2.21.6]
  config file = None
  configured module search path = ['/home/ubuntu/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /opt/ansible/lib/python3.12/site-packages/ansible
  executable location = /usr/local/bin/ansible
  python version = 3.12.3 (main, Jan 17 2025, 18:03:48) [GCC 13.3.0] (/opt/ansible/bin/python3)
```

Connect the VM to Jenkins as a permanent agent under **Manage Jenkins**, **Nodes**, and give it the label `ansible`. Keep an `ansible.cfg` in the repository so every build uses the same settings.

```plaintext
[defaults]
remote_user = deploy
forks = 10
host_key_checking = True

[ssh_connection]
pipelining = True
```

*`ansible.cfg` at the repository root. Host key checking stays on; the agent's `known_hosts` holds your servers' keys.*

---

## 4. Credentials the Right Way

Create two credentials per environment under **Manage Jenkins**, **Credentials**:

- **production-ssh-key:** kind *SSH Username with private key*, holding the private key of the `deploy` user.
- **production-vault-pass:** kind *Secret file*, holding the vault password file.

Inside a pipeline, `withCredentials` writes each secret to a temporary file on the agent, puts the file path in an environment variable, and deletes the file when the block ends. Jenkins also masks those values in the console log.

> **Note**
> 
> Use single quotes around `sh` commands that use secrets, as in `sh '''...$SSH_KEY...'''`. Then the shell reads the variable at run time. With double quotes, Groovy pastes the secret into the command string first, and Jenkins prints a warning about insecure interpolation of sensitive variables.

One more trap: `--diff` shows the content of templated files. If a template contains a password, mark that task with `diff: false` or `no_log: true` so the secret never reaches the build log.

---

## 5. The Jenkinsfile

Here is the pipeline Vanya committed as `Jenkinsfile` at the root of the playbook repository, set up as a Pipeline job that reads its script from Git.

```groovy
pipeline {
    agent { label 'ansible' }

    options {
        disableConcurrentBuilds()
        timeout(time: 45, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '50'))
    }

    parameters {
        choice(name: 'TARGET', choices: ['staging', 'production'], description: 'Inventory to deploy to')
        string(name: 'APP_VERSION', defaultValue: '', description: 'Release tag, for example 3.8.2')
    }

    environment {
        ANSIBLE_CONFIG = "${WORKSPACE}/ansible.cfg"
    }

    stages {
        stage('Lint') {
            steps {
                sh 'ansible-lint'
                sh 'ansible-playbook -i inventories/staging/hosts.ini site.yml --syntax-check'
            }
        }

        stage('Dry run') {
            steps {
                withCredentials([
                    sshUserPrivateKey(credentialsId: "${params.TARGET}-ssh-key", keyFileVariable: 'SSH_KEY'),
                    file(credentialsId: "${params.TARGET}-vault-pass", variable: 'VAULT_PASS_FILE')
                ]) {
                    sh '''
                        ansible-playbook -i "inventories/$TARGET/hosts.ini" site.yml \
                          --check --diff \
                          --private-key "$SSH_KEY" \
                          --vault-password-file "$VAULT_PASS_FILE" \
                          -e "app_version=$APP_VERSION"
                    '''
                }
            }
        }

        stage('Approve production') {
            when { expression { params.TARGET == 'production' } }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input message: "Deploy ${params.APP_VERSION} to production?", ok: 'Deploy', submitter: 'release-managers'
                }
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([
                    sshUserPrivateKey(credentialsId: "${params.TARGET}-ssh-key", keyFileVariable: 'SSH_KEY'),
                    file(credentialsId: "${params.TARGET}-vault-pass", variable: 'VAULT_PASS_FILE')
                ]) {
                    sh '''
                        ansible-playbook -i "inventories/$TARGET/hosts.ini" site.yml \
                          --private-key "$SSH_KEY" \
                          --vault-password-file "$VAULT_PASS_FILE" \
                          -e "app_version=$APP_VERSION"
                    '''
                }
            }
        }
    }

    post {
        always {
            cleanWs()
        }
    }
}
```

*A declarative pipeline with four stages. Parameters choose the inventory and the release; credential IDs are built from the target name.*

Walk through the important lines:

- **agent { label 'ansible' }:** the whole build runs on the Ansible agent, never on the controller.
- **disableConcurrentBuilds():** a second build waits in the queue until the first one finishes. This single line would have prevented Vanya's incident.
- **parameters:** `TARGET` and `APP_VERSION` appear on the Build with Parameters page and as environment variables inside `sh`.
- **Dry run:** runs the playbook with `--check --diff`, so the log shows exactly what will change before anyone approves.
- **input with submitter:** the build pauses until someone in the `release-managers` group clicks Deploy. The `timeout` aborts it after 30 minutes instead of waiting forever.
- **cleanWs():** removes the workspace after every build, success or failure.

![Pipeline stages in two rows. First row: Lint, running ansible-lint and a syntax check. Dry run, with --check --diff. Approve production, highlighted in yellow, an input step limited to release managers. Second row: Deploy, running ansible-playbook for real. Post, where the workspace is cleaned.](../images/ansible-jenkins-integration/1796033056059-597959485.png)

*Nothing touches production until the dry run is in the log and a release manager approves it.*

---

## 6. The Ansible Plugin Alternative

The Ansible plugin offers an `ansiblePlaybook` step that handles the credential binding for you. The Deploy stage becomes shorter:

```groovy
stage('Deploy') {
    steps {
        ansiblePlaybook(
            playbook: 'site.yml',
            inventory: "inventories/${params.TARGET}/hosts.ini",
            credentialsId: "${params.TARGET}-ssh-key",
            vaultCredentialsId: "${params.TARGET}-vault-pass",
            extraVars: [app_version: params.APP_VERSION]
        )
    }
}
```

*The plugin looks up both credentials by ID and passes them to ansible-playbook.*

|  | sh with withCredentials | ansiblePlaybook step |
|---|---|---|
| Extra plugin needed | No | Yes, the Ansible plugin |
| Same command as your laptop | Exactly the same | Built for you from parameters |
| New ansible-playbook flags | Available at once | Through the extras option |
| Debugging | Copy the command and run it | Read the generated command in the log |
| Best for | Teams that want full control | Teams that prefer less shell code |

Both are fine. Many teams pick the plain `sh` step because the command in the pipeline is the same one people run by hand, which makes a failed build easy to reproduce.

---

## 7. Vanya's Evening, Replayed Properly

Here is what a production release looks like with the new pipeline.

1. **Merge:** the hotfix is reviewed and merged to `main`.
2. **Start:** Vanya opens the job, picks `TARGET=production` and types `APP_VERSION=3.8.2`.
3. **Collision avoided:** a teammate clicks Build a few seconds later; that build waits in the queue instead of running.
4. **Review the dry run:** the log shows the version change on all 10 servers and nothing else.
5. **Approve:** a release manager clicks Deploy on the input prompt.
6. **Deploy and verify:** the play recap shows no failures, and the portal's health check returns 200.
7. **Let the duplicate expire:** the queued build runs only after the real one finishes, stops at the approval step, and times out because nobody approves it.

The console log of the Deploy stage looks like this. It is trimmed to two hosts, and your task counts will differ.

```plaintext
[Pipeline] input
Deploy 3.8.2 to production?
Deploy or Abort
Approved by Vanya
[Pipeline] stage
[Pipeline] { (Deploy)
[Pipeline] withCredentials
Masking supported pattern matches of $SSH_KEY or $VAULT_PASS_FILE
[Pipeline] {
[Pipeline] sh
+ ansible-playbook -i inventories/production/hosts.ini site.yml --private-key **** --vault-password-file **** -e app_version=3.8.2

PLAY RECAP *********************************************************************
prod-app-01                : ok=18   changed=3    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0
prod-app-02                : ok=18   changed=3    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0
```

> 💡 **What changed**
> 
> The playbooks were the same ones that caused the split version incident. What changed was the frame around them: one build at a time, secrets that only exist for the length of a stage, a dry run in the log and a named person approving production.

---

## 8. Common Myths

**✅ Pros**

- Reality: a plain sh step running ansible-playbook is a perfectly good integration.
- Reality: builds should run on an agent, and Jenkins warns when the controller runs builds.
- Reality: withCredentials keeps secrets out of the repo and masks them in logs.
- Reality: check mode is a preview; tasks using command or shell may be skipped, so it is not a full test.

**❌ Cons**

- Myth: you must install the Ansible plugin to use Ansible from Jenkins.
- Myth: it is fine to run deployments on the Jenkins controller.
- Myth: a vault password file on the Jenkins server is secure enough.
- Myth: a clean --check run guarantees the real run will succeed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Allowing concurrent builds | Two runs fight over the same servers | Add disableConcurrentBuilds() |
| Double quotes around secrets in sh | Groovy interpolates the secret into the command | Use single quoted sh strings |
| Unpinned pip install ansible on every build | Versions drift and builds slow down | Pin versions and preinstall on the agent |
| Setting host key checking to False | A spoofed server would be trusted silently | Keep it on and manage known_hosts |
| input without a timeout | Builds wait for days holding an executor | Wrap input in timeout |
| Using --diff on templates with secrets | Passwords show up in the console log | Set diff: false or no_log on those tasks |

---

## 10. Interview Questions on This Topic

Jenkins with Ansible is a very common pairing, so expect practical questions about secrets and safety.

| Question | What a strong answer includes |
|---|---|
| How do you run Ansible from Jenkins? | Jenkinsfile in Git, agent with Ansible, sh step or ansiblePlaybook |
| How do you pass the vault password? | Secret file credential with withCredentials and --vault-password-file |
| How do you stop two deploys at once? | disableConcurrentBuilds, or a lock if several jobs share servers |
| How do you gate production? | input step with submitter and timeout after a dry run |
| Why not build on the controller? | Builds there can reach Jenkins secrets and config; use agents |

#### A weak answer and a strong one

> I add an Execute shell step in a Jenkins job and run ansible-playbook with the vault password file.

> Our Jenkinsfile lives with the playbooks. It runs on an agent labelled ansible with pinned versions, binds the SSH key and a secret file vault password with withCredentials, and uses single quoted sh steps so secrets are not interpolated. It lints, runs --check --diff, waits for a release manager through input with a timeout, then deploys. disableConcurrentBuilds stopped the double deploy we had before.

The strong answer shows the whole flow and the reason behind each choice, and it ends with a real problem it solved.

---

## 11. Try This Today

You can do all of this for free on your own laptop in about an hour.

- **Start Jenkins:** run the official image with `docker run -d -p 8080:8080 jenkins/jenkins:lts-jdk21` and finish the setup wizard with the suggested plugins.
- **Add an agent:** connect a Linux VM or WSL machine as an agent labelled `ansible`, and install Ansible there in a venv.
- **Add credentials:** create a *Secret file* credential called `staging-vault-pass` with a test vault password.
- **Run a pipeline:** create a Pipeline job with a small Jenkinsfile that runs a playbook against `localhost` using `--vault-password-file "$VAULT_PASS_FILE"`, and confirm the log shows `****` instead of the path.
- **Test the lock:** add `disableConcurrentBuilds()`, start two builds quickly and watch the second one wait.

---

## 12. Key Takeaways

- Jenkins runs the same ansible-playbook command you run by hand, inside a Jenkinsfile kept in Git.
- Run builds on an agent with pinned Ansible versions, placed where it can reach your servers.
- Bind the SSH key and vault password with withCredentials and keep sh strings single quoted.
- disableConcurrentBuilds, a --check --diff stage and an input step with a timeout make production deploys safe.
- The Ansible plugin's ansiblePlaybook step is optional; a plain sh step is easier to reproduce.
- Next up is **GitHub Actions**, which builds the same lint, dry run and approval flow with workflows, environments and repository secrets.
