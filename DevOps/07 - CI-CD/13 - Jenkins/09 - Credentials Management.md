# Credentials Management

*CI/CD › Jenkins*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-credentials-management

Viraj was the DevOps engineer at a travel booking startup in Kochi that sold about 4,000 bus and hotel bookings a day. Its Jenkins server ran 60 jobs, and many Jenkinsfiles had secrets typed straight into them: an AWS access key, a database password, a Slack token. Everyone knew it was wrong, but it worked, so nobody touched it.

Then a contractor pushed a copy of the deploy repository to a public GitHub account to show a friend. Within hours, someone used the AWS key to start GPU instances in three regions. The bill reached about ₹2.6 lakh before the alarm fired at 7 AM. The same week, Viraj found the production database password printed in plain text in 214 old build logs, because it was a plain environment variable and the `sh` step echoes each command, with nothing telling Jenkins to mask it. The CTO gave Viraj two weeks to make sure no secret lived in Git or in a log again.

![Map of this topic. A black header node reads Credentials Management and points to six parts in two rows. The credentials store, encrypted and referenced by ID. Masking and leaks, the interpolation trap. Types and scopes, global, system and folder. Viraj's cleanup, from Git to vault. Using them in pipelines, credentials() and withCredentials. Interview questions, what they really ask.](../images/ci-cd-credentials-management/1796025634249-606905660.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Credentials Management Means in Jenkins

> 💡 **In one line**
> 
> Credentials management in Jenkins means storing secrets such as passwords, tokens and SSH keys in the encrypted credentials store, referring to them only by ID in pipelines, binding them into a build for as short a time as possible, and controlling who and which jobs can use them.

The Credentials plugin gives Jenkins a central store. A Jenkinsfile never contains the secret itself, only an ID like `nexus-deploy`. At run time, the Credentials Binding plugin turns that ID into environment variables or temporary files, and Jenkins masks the values in the console log.

Jenkins encrypts stored secrets on disk in files such as `$JENKINS_HOME/credentials.xml`, using keys kept under `$JENKINS_HOME/secrets/`. Encryption protects a stolen backup of the XML file alone. It does not protect against a Jenkins administrator, who can read any secret through the Script Console. That is why access control matters as much as encryption.

---

## 2. Credential Types

When you add a credential under Manage Jenkins, Credentials, you pick a kind. These are the ones you will use most.

| Kind | What it holds | Typical use | How a pipeline gets it |
|---|---|---|---|
| Username with password | A user name and a password or token | Nexus, Artifactory, Docker registry, database | usernamePassword or credentials() giving _USR and _PSW |
| Secret text | One string | API tokens such as Slack, SonarQube, GitHub PATs | string or credentials() |
| Secret file | A whole file | kubeconfig, a service account JSON key | file, which gives a temporary file path |
| SSH Username with private key | A user name and private key | Deploying to servers, Git over SSH | sshUserPrivateKey or sshagent |
| Certificate | A PKCS#12 keystore and password | Mutual TLS, code signing | certificate |
| GitHub App | App ID and private key | Checking out code and PR status | Used by GitHub Branch Source, not by your steps |

Always give a credential a clear, readable ID when you create it. If you leave the ID blank, Jenkins generates a random UUID, and Jenkinsfiles become full of meaningless strings.

---

## 3. Scopes, Domains and Folders

- **Global scope:** the credential is available to jobs and pipelines. This is what pipelines need.
- **System scope:** only Jenkins itself can use it, for example to connect to agents or an email server. Jobs cannot read it.
- **Folder stores:** with the Folders plugin, each folder has its own credentials store. A secret added to the `payments` folder is visible only to jobs inside that folder.
- **Domains:** group credentials by hostname or URL pattern so the UI only suggests a credential where it applies. Domains organise; they are not a strong security boundary.

Folder stores are the most useful control. Viraj moved the production database password into the `bookings` folder, so a job in the `marketing-site` folder could no longer ask for it even if someone typed the right ID.

---

## 4. Using Credentials in a Jenkinsfile

First, here is the kind of Jenkinsfile Viraj found. Every value in the `environment` block is now in Git history forever.

```groovy
pipeline {
    agent any
    environment {
        AWS_ACCESS_KEY_ID = 'AKIAXXXXXXXXXXXXXXXX'
        AWS_SECRET_ACCESS_KEY = 'hardcoded-secret-do-not-do-this'
        DB_PASSWORD = 'Tr1pK0chi@2024'
    }
    stages {
        stage('Migrate') {
            steps {
                sh "flyway -password=${DB_PASSWORD} migrate"
            }
        }
    }
}
```

*What not to do: secrets in plain text in Git, Groovy interpolation into sh, and nothing Jenkins knows to mask.*

And here is the rewrite. The Jenkinsfile only names credential IDs.

```groovy
pipeline {
    agent { label 'linux-deploy' }

    environment {
        NEXUS = credentials('nexus-deploy')
        FLYWAY_URL = 'jdbc:postgresql://bookings-db.internal:5432/bookings'
    }

    stages {
        stage('Publish') {
            steps {
                sh 'mvn -B deploy -s ci/settings.xml'
            }
        }

        stage('Migrate') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'bookings-db', usernameVariable: 'FLYWAY_USER', passwordVariable: 'FLYWAY_PASSWORD')]) {
                    sh 'flyway migrate'
                }
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'prod-deploy-ssh', keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh 'ssh -i "$SSH_KEY" -o StrictHostKeyChecking=yes "$SSH_USER@10.20.4.15" "sudo systemctl restart bookings"'
                }
            }
        }
    }

    post {
        failure {
            withCredentials([string(credentialsId: 'slack-bot-token', variable: 'SLACK_TOKEN')]) {
                sh 'curl -sS -X POST -H "Authorization: Bearer $SLACK_TOKEN" --data-urlencode "channel=#builds" --data-urlencode "text=bookings build failed" https://slack.com/api/chat.postMessage'
            }
        }
    }
}
```

*The bookings pipeline after the cleanup. Every secret comes from the store, inside the narrowest block possible.*

- **credentials() in environment:** for a username and password credential, `NEXUS` holds `user:password`, and Jenkins also sets `NEXUS_USR` and `NEXUS_PSW`, which `ci/settings.xml` reads as `${env.NEXUS_USR}` and `${env.NEXUS_PSW}`. These live for the whole pipeline, so use this only for values most stages need.
- **Environment variables, not arguments:** Flyway reads `FLYWAY_USER` and `FLYWAY_PASSWORD` from the environment, so the password never appears on a command line or in `ps` output on the agent.
- **withCredentials:** binds variables only inside its block, which is better for anything sensitive. Outside the block they do not exist.
- **sshUserPrivateKey:** writes the key to a temporary file, gives its path in `SSH_KEY`, and deletes it when the block ends.
- **Single quotes:** every `sh` uses single quotes, so the shell expands `$SLACK_TOKEN`, not Groovy. More on why below.

![How one secret travels through a build, from top to bottom. A black node, the credentials store, encrypted under JENKINS_HOME. withCredentials, in yellow, looks up the ID. An environment variable is bound only inside the block. The sh step's shell reads SLACK_TOKEN. The console log, in yellow, shows the value as four stars. When the block ends the variable is removed.](../images/ci-cd-credentials-management/1796025635040-367514085.png)

*A secret exists in the build only between the start and end of its withCredentials block.*

---

## 5. Masking and the String Interpolation Trap

Jenkins replaces the exact value of a bound secret with `****` in the console. But masking is a safety net, not a guarantee. Look at what happens if a step uses double quotes, as in `sh "curl -sS -X POST -H 'Authorization: Bearer ${SLACK_TOKEN}' https://slack.com/api/chat.postMessage"`. On a current Jenkins LTS, the log shows a warning like this:

```plaintext
Warning: A secret was passed to "sh" using Groovy String interpolation, which is insecure.
		Affected argument(s) used the following variable(s): [SLACK_TOKEN]
		See https://jenkins.io/redirect/groovy-string-interpolation for details.
+ curl -sS -X POST -H 'Authorization: Bearer ****' https://slack.com/api/chat.postMessage
```

With double quotes, Groovy pastes the real value into the command string before the shell runs. The secret can then appear in process listings on the agent and in places masking does not cover. With single quotes, the command contains only `$SLACK_TOKEN` and the shell reads the value from its environment.

Masking also only matches the exact string. If a script prints the secret base64 encoded, URL encoded or split across lines, it appears in the log unmasked. The `sh` step traces each command by default, so a transformed value would land in that trace. Never `echo` or encode a secret just to check it.

> 💡 **Encryption is not the whole story**
> 
> Most real credential leaks in Jenkins do not come from someone breaking the encryption. They come from secrets in Git, secrets printed in logs, pull request builds from forks that can edit the Jenkinsfile, and admins who were never removed. Fix those first.

---

## 6. Keeping Secrets Out of Jenkins Itself

The best secret is one Jenkins never stores. Mature teams move up this ladder.

![Ladder of credential maturity in two rows. First row: Hardcoded, in grey, keys in the Jenkinsfile. Global store, every job can use it. Folder store, one team's jobs only. Second row: External manager, in yellow, AWS Secrets Manager or HashiCorp Vault. Short lived, in black, an IAM role or OIDC token.](../images/ci-cd-credentials-management/1796025635889-385906774.png)

*Each step down the ladder shrinks who can see a secret and how long it stays useful.*

| Approach | Where the secret lives | Good for | Watch out for |
|---|---|---|---|
| Jenkins store, folder scoped | Encrypted in JENKINS_HOME | Small teams, simple setups | Admins can read everything |
| Configuration as Code | Injected from env vars or files at startup | Rebuilding Jenkins from Git | The YAML must reference secrets, not contain them |
| External provider plugins | AWS Secrets Manager, HashiCorp Vault, Azure Key Vault | Central rotation and audit | The plugin's own access must be scoped |
| IAM role or OIDC | No long lived secret at all | Cloud deploys | Trust policies must limit which jobs qualify |

With the Configuration as Code plugin, credentials are declared in YAML and the real values come from environment variables or mounted files when Jenkins starts. Commit the YAML; keep the values out of Git.

```yaml
credentials:
  system:
    domainCredentials:
      - credentials:
          - string:
              scope: GLOBAL
              id: "slack-bot-token"
              description: "Slack bot token for build alerts"
              secret: "${SLACK_BOT_TOKEN}"
          - usernamePassword:
              scope: GLOBAL
              id: "nexus-deploy"
              description: "Nexus user for publishing jars"
              username: "ci-deployer"
              password: "${NEXUS_PASSWORD}"
          - basicSSHUserPrivateKey:
              scope: GLOBAL
              id: "prod-deploy-ssh"
              description: "SSH key for production app servers"
              username: "deploy"
              privateKeySource:
                directEntry:
                  privateKey: "${readFile:/run/secrets/prod_deploy_key}"

```

*jenkins.yaml for Configuration as Code. The ${...} placeholders are filled at startup from environment variables and a mounted secret file.*

For AWS deploys, Viraj removed the access key entirely. The deploy agents run on EC2 with an IAM instance profile, so the AWS CLI picks up temporary credentials automatically and nothing needs to be stored in Jenkins.

> **Note**
> 
> Multibranch jobs that build pull requests from forks can be told how far to trust them. Keep the default trust setting so a stranger's pull request cannot change the Jenkinsfile to print your secrets.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secrets typed into the Jenkinsfile | They stay in Git history even after deletion | Store them as credentials and reference the ID |
| Double quotes around sh with a secret | Groovy interpolates the value into the command | Single quotes so the shell expands it |
| Echoing or encoding a secret to debug | Encoded or transformed values bypass masking | Never print secrets, even to test them |
| Everything in the global store | Any job can use the production password | Folder stores per team or environment |
| Blank credential IDs | Random UUIDs make pipelines unreadable | IDs like prod-deploy-ssh |
| Long lived cloud keys | A leak stays valid until someone notices | IAM roles or OIDC tokens |

---

## 8. Common Myths

**✅ Pros**

- Reality: masking hides only the exact value; encoded or split values still leak.
- Reality: any Jenkins admin can decrypt stored secrets, so admin rights must be rare.
- Reality: deleting a secret from a file does not remove it from Git history; rotate it.
- Reality: an IAM role or OIDC token can replace many stored cloud keys.

**❌ Cons**

- Myth: if Jenkins shows ****, the secret can never leak.
- Myth: stored credentials are encrypted, so nobody can read them.
- Myth: removing a leaked key from the Jenkinsfile fixes the leak.
- Myth: every pipeline needs a stored AWS access key to deploy.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you use a secret in a Jenkinsfile? | Store it as a credential, reference the ID with withCredentials or credentials(), single quoted sh |
| Global versus System scope? | Global is usable by jobs; System is only for Jenkins itself, such as agent connections |
| How do you stop one team using another's secrets? | Folder credential stores plus role based access |
| Is masking enough? | No: interpolation, encoded values and PR builds from forks can leak |
| A key was committed to Git. What now? | Revoke and rotate immediately, then clean history and check usage logs |

#### A weak answer and a strong one

> I put passwords in Jenkins credentials and Jenkins hides them in the logs.

> Secrets live in the credentials store, scoped to folders per team, and pipelines only reference IDs through withCredentials, with single quoted sh so Groovy never interpolates them. Masking is a backstop, so scripts never echo or transform secrets. For AWS we use instance profiles instead of keys, and our Configuration as Code YAML only holds placeholders.

The strong answer covers storage, scope, safe usage, the limits of masking and how to avoid storing secrets at all.

---

## 10. How Viraj's Story Ended, and Your Turn

Viraj finished the cleanup in nine working days:

1. Revoke the leaked AWS key and rotate the database password and Slack token the same morning.
2. Search all repositories for secrets with a scanner such as gitleaks, and list every hit.
3. Create folder credential stores for bookings, payments and marketing, with readable IDs.
4. Rewrite each Jenkinsfile to use withCredentials and single quoted sh steps.
5. Delete old build logs that contained the database password and remove debug echo lines from scripts.
6. Give deploy agents an IAM instance profile and delete the stored AWS keys.

A month later the security team repeated the scan: zero secrets in Git, zero in logs, and the only AWS credentials in use were temporary ones that expire within hours.

#### Try This Today

- **Run Jenkins locally for free:** `docker run -p 8080:8080 jenkins/jenkins:lts-jdk21` and install the suggested plugins.
- **Add a fake secret:** under Manage Jenkins, Credentials, add a Secret text with ID `demo-token` and value `hello-12345`.
- **Use it two ways:** in a Pipeline job, run `withCredentials` with a single quoted `sh 'echo token is $DEMO'`, then the same with double quotes, and compare the console output and warning.

---

## 11. Key Takeaways

- Keep secrets in the Jenkins credentials store and reference them only by readable IDs.
- Use withCredentials for the narrowest possible scope, and single quotes in sh steps.
- Masking is a safety net; interpolation, encoded values and fork PR builds can still leak.
- Folder stores separate teams; admins can decrypt everything, so keep that group small.
- Prefer Configuration as Code placeholders, external managers and IAM roles over stored keys.
- Next up is **.gitlab-ci.yml**, which leaves Jenkins behind and shows how GitLab CI defines a whole pipeline in one YAML file.
