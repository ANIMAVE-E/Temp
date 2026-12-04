# Jenkins Integration

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/jenkins-integration

Jenkins predates the hosted CI systems and is still everywhere, particularly where builds need to run on hardware you control.

---

## 1. Triggered by a Webhook

![A webhook from Git starting a Jenkins job](../images/jenkins-integration/1785586506893-682649241.png)

```bash
# repository settings > webhooks
# https://jenkins.example.com/github-webhook/
```

The host sends an HTTP request on every push. Jenkins matches it to a job and starts a build.

---

## 2. The Jenkinsfile

```groovy
pipeline {
    agent any
    stages {
        stage('Build') {
            steps { sh 'npm ci && npm run build' }
        }
        stage('Test') {
            steps { sh 'npm test' }
        }
        stage('Deploy') {
            when { branch 'main' }
            steps { sh './deploy.sh' }
        }
    }
}
```

Keeping the pipeline in the repository rather than in the Jenkins interface means it is reviewed and versioned like everything else.

---

## 3. A Real-Life Analogy

An intercom to the workshop.

Something arrives, the bell rings, and the workshop starts the job. The workshop is yours, in your building, with whatever equipment you have put in it.

---

## 4. Multibranch Pipelines

```groovy
// a Multibranch Pipeline job scans the repository
// and creates a build for every branch with a Jenkinsfile
```

This is how you get a build per pull request without configuring each one. Branches that disappear have their jobs removed automatically.

---

## 5. Reporting Back

```groovy
post {
    success { githubNotify status: 'SUCCESS', context: 'ci/jenkins' }
    failure { githubNotify status: 'FAILURE', context: 'ci/jenkins' }
}
```

Without this the build result never appears on the commit, so branch protection has nothing to gate on. The GitHub and GitLab plugins usually handle it.

---

## 6. Credentials

```groovy
withCredentials([string(credentialsId: 'api-key', variable: 'API_KEY')]) {
    sh './deploy.sh'
}
```

Jenkins masks these in the console output. Putting a secret directly in a `sh` step puts it in the build log, which is world readable on many installations.

---

## 7. Where It Still Wins

- Builds that need specific hardware or an operating system the hosted runners do not offer
- Networks where the build cannot reach the internet
- Long running jobs that would be expensive on hosted minutes

For an ordinary web application on GitHub, Actions is less to maintain. Jenkins is a server that someone has to look after.

---

