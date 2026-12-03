# Security Best Practices

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-best-practices

Advik was the only DevOps engineer at an edtech startup in Pune with 40 developers and about 2 lakh students on the platform. On a Sunday morning the AWS billing alarm fired. Overnight, 30 large GPU instances had appeared in three regions the company never used. In nine hours they had burned through ₹3.8 lakh of compute, all of it mining cryptocurrency for somebody else.

The cause took Advik twenty minutes to find. A developer had pushed a small test script to a public GitHub repository on Saturday night, and the script contained an AWS access key with administrator rights. Automated bots scan public commits around the clock, and they found the key within minutes. Nothing about the attack was clever. The company had simply skipped a dozen basic practices, and one mistake was enough. This final topic is about building the habits that would have stopped it.

![Map of this topic. A black header node, Security Best Practices, points to six parts. Identity first, with MFA, SSO and least privilege. Secrets out of code, with vaults, rotation and scanning. A keyless pipeline, with OIDC, scans and signing. Hardened runtime, with non root and read only pods. Detect and respond, with CloudTrail, GuardDuty and runbooks. And interview questions, what they really ask.](../images/security-devsecops-security-best-practices/1796026553555-78106982.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Best Practices Really Means

> 💡 **In one line**
> 
> Security best practices are the small set of proven, boring habits, applied at every layer from the developer laptop to the cloud account, that make the common attacks fail and make the rare successful ones small, visible and quick to fix.

Almost every real breach in cloud companies starts with something ordinary: a leaked key, an admin account without MFA, an unpatched library, a database open to the internet. Attackers rarely need a zero day. They use automation to find the easy doors, and they find them fast.

Two ideas from the start of this course sit under everything here. **Shift left** means catching problems at commit and build time, when they are cheap to fix. **Defense in depth** means stacking layers, so one mistake does not become a breach. The practices below are those two ideas turned into concrete settings, commands and pipeline steps.

---

## 2. Identity First: Lock the Front Door

Identity is the new perimeter. If an attacker gets a valid credential, firewalls do not matter. So the first practices are about who can log in and what they can do.

- **No daily use of the root account:** lock it with hardware MFA, delete its access keys, and use it only for the few tasks that need it.
- **MFA for every human:** phishing resistant options like passkeys or security keys are better than SMS codes.
- **Single sign on:** people log in through IAM Identity Center or the company identity provider, so leaving the company removes all access in one place.
- **Least privilege:** start with narrow permissions and add more only when a real task needs them. Review unused permissions every quarter.
- **No long lived access keys for humans:** use short lived credentials from SSO, for example `aws sso login`.

A quick way to find risky identities in an AWS account is the IAM credential report. It is free and lists every user with MFA and key status.

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text \
  | base64 --decode | cut -d, -f1,8,9,10 | column -t -s,
```

*Fields 1, 8, 9 and 10 are the user name, mfa_active, access_key_1_active and access_key_1_last_rotated.*

On Advik's account the output looked like this; your users will differ.

```plaintext
user            mfa_active  access_key_1_active  access_key_1_last_rotated
<root_account>  false       true                 2023-06-02T10:11:45+00:00
advik           true        false                N/A
ci-legacy       false       true                 2024-03-11T06:42:19+00:00
rohan.dev       false       true                 2025-01-20T09:15:02+00:00
```

Three red flags in four lines: a root account with an active key and no MFA, and two users whose keys are years old. The leaked key belonged to `rohan.dev`.

---

## 3. Secrets Never Live in Code

A secret in a Git repository should be treated as public forever, even if the commit is deleted later, because forks, clones and caches keep it. The practices are simple to state:

- Store secrets in a manager such as HashiCorp Vault, AWS Secrets Manager or Azure Key Vault, and inject them at runtime.
- Rotate secrets on a schedule and immediately after any suspected leak.
- Scan every commit for secrets before it leaves the laptop, and again in the pipeline.
- Turn on GitHub secret scanning and push protection, which block pushes that contain known token formats.

Gitleaks is a free, open source scanner that checks your Git history. Run it inside the repository:

```bash
gitleaks git --redact -v
```

*Scans every commit in the current repository. `--redact` hides the secret value in the output so the report itself does not leak it.*

```plaintext
Finding:     aws_access_key_id = REDACTED
Secret:      REDACTED
RuleID:      aws-access-token
File:        scripts/test_upload.py
Line:        12
Commit:      9f2c4e1a7b3d5e60c81f24a9be7d01c3f5a6e2b8

11:42AM INF 214 commits scanned.
11:42AM WRN leaks found: 1
```

*A trimmed example of what a finding looks like. The banner at the top is left out.*

> **Note**
> 
> When a secret leaks, revoke it first and clean history second. Rewriting Git history does nothing for a key that bots already copied.

---

## 4. A Pipeline That Holds No Keys

CI systems are a favourite target because they hold powerful credentials. The best practice today is to store no cloud keys in the CI system at all. GitHub Actions, GitLab CI and most other tools support **OIDC federation**: the job gets a signed token from the CI platform, and the cloud exchanges it for temporary credentials.

![Flow of keyless deployment in two rows. First row: the job starts and asks GitHub for a token. GitHub issues an OIDC token that names the repository and branch. AWS STS checks the token against the role's trust policy, highlighted in yellow. Second row: STS returns temporary keys valid for one hour, highlighted in yellow. The deploy is done and there is nothing left to leak, shown in black.](../images/security-devsecops-security-best-practices/1796026555484-780051511.png)

*The pipeline proves who it is with a signed token, so no long lived key is stored anywhere.*

The IAM role trust policy decides which repository and branch may assume the role:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:learnkart/payments-api:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*Only the main branch of one repository can use this role. A fork or a feature branch gets nothing.*

The workflow then builds, scans and deploys without a single stored secret:

```yaml
name: build-and-deploy
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        run: docker build -t app:${{ github.sha }} .
      - name: Scan image
        run: |
          docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
            aquasec/trivy:0.58.1 image --exit-code 1 \
            --severity HIGH,CRITICAL app:${{ github.sha }}
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ap-south-1
      - name: Push to ECR
        run: ./scripts/push.sh app:${{ github.sha }}
```

*`id-token: write` lets the job request the OIDC token. `--exit-code 1` makes Trivy fail the build on HIGH or CRITICAL findings.*

Two more pipeline habits matter. Set `permissions` to the minimum, as above, so the job token cannot write to the repository. And for production, pin third party actions to a full commit SHA instead of a tag, because a tag can be moved to malicious code.

---

## 5. Hardened Images and Pods

If an attacker does get into a container, hardening decides how far they can go. Start with the image: small base, multi stage build, no root user.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER 1000
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*Build tools stay in the first stage. The final image runs as UID 1000, the built in `node` user. A numeric UID matters because Kubernetes cannot verify that a named user is non root.*

Then lock down the pod. This Deployment passes the Kubernetes *restricted* Pod Security Standard:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      serviceAccountName: payments-api
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.8.2
          ports:
            - containerPort: 3000
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          resources:
            limits:
              cpu: 500m
              memory: 512Mi
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*`runAsUser: 1000` pins the non root user even if someone changes the image later. The emptyDir gives the app a writable /tmp on a read only root.*

Enforce the standard on the namespace so bad pods are rejected, not just discouraged:

```bash
kubectl label namespace payments pod-security.kubernetes.io/enforce=restricted
```

If someone now applies an old Deployment with no security context, the output looks like this on a recent cluster:

```plaintext
Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "api" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "api" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "api" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "api" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
deployment.apps/payments-api created
```

Notice the trap: the Deployment object is created, but its ReplicaSet cannot create any pods. Run `kubectl get rs -n payments` and `kubectl describe rs` to see the *FailedCreate* events.

---

## 6. How the Layers Work Together

No single practice is enough. Each layer catches what the previous one missed.

![Layers of defense from top to bottom. Commit, with secret scanning, SAST and code reviews. Pipeline, with SCA, image scanning and OIDC. Registry, holding only signed and scanned images. Cluster, with restricted pods and network policies, highlighted in yellow. Cloud account, with least privilege IAM and encryption, highlighted in yellow. At the bottom, detection with CloudTrail, GuardDuty and alerts, shown in black.](../images/security-devsecops-security-best-practices/1796026554449-554874294.png)

*Defense in depth from commit to cloud. Detection sits at the end to catch whatever gets through.*

| Layer | Core practice | Common tools |
|---|---|---|
| Identity | SSO, MFA, least privilege, no root use | IAM Identity Center, Entra ID, Okta |
| Secrets | Central store, rotation, scanning | Vault, AWS Secrets Manager, Gitleaks |
| Code and dependencies | SAST, SCA, SBOM, branch protection | Semgrep, CodeQL, Dependabot, Syft |
| Pipeline | OIDC, minimal token permissions, pinned actions | GitHub Actions, GitLab CI |
| Images | Small base, non root, scan, sign | Trivy, Grype, Cosign |
| Kubernetes | Restricted pods, RBAC, network policies | Pod Security Admission, Kyverno |
| Infrastructure | IaC scanning, private networks, encryption | Checkov, tfsec, KMS |
| Detection | Audit logs, threat detection, alerts | CloudTrail, GuardDuty, Security Hub |

> 💡 **Assume one layer fails**
> 
> Design every layer as if the one before it has already been bypassed. If the secret scanner misses a key, OIDC means there are few keys to miss. If a key still leaks, least privilege limits what it can do. If it is used anyway, GuardDuty and a billing alarm make sure someone knows within minutes.

---

## 7. Advik's 30 Day Baseline

After the incident, Advik did not buy a big platform. Advik wrote a one page baseline and rolled it out in four weeks:

1. **Hour one:** deactivated the leaked key, terminated the 30 instances, and raised a case with AWS Support about the charges.
2. **Week one:** moved everyone to IAM Identity Center with MFA, deleted all human access keys and the root key.
3. **Week two:** switched CI to OIDC roles, enabled GitHub push protection and added a Gitleaks pre commit hook.
4. **Week three:** added Trivy and dependency scans to the pipeline, and the restricted pod label to every production namespace.
5. **Week four:** turned on CloudTrail in all regions, GuardDuty and a budget alert, and wrote a short incident runbook.
6. **Every month after:** a 30 minute review of the credential report, open vulnerabilities and patch status.

Three months later a new intern pasted a token into a commit. Push protection blocked it before it reached GitHub. Even if it had slipped through, the token would have been a short lived SSO credential that expired within hours. The attack that cost ₹3.8 lakh simply had nowhere to start.

---

## 8. Common Myths

**✅ Pros**

- Reality: most breaches use leaked credentials, misconfiguration and old vulnerabilities, so basics stop most attacks.
- Reality: security tools in the pipeline add a few minutes, while an incident costs days.
- Reality: the cloud provider secures the hardware; your IAM, network rules and data are your job.
- Reality: small teams are targeted constantly because bots scan everyone, not just big names.

**❌ Cons**

- Myth: real attackers only use advanced zero day exploits.
- Myth: security checks slow delivery too much to be worth it.
- Myth: running on AWS or Azure means the provider handles security.
- Myth: we are too small for anyone to bother attacking us.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Storing cloud keys as CI secrets | One leaked log or malicious action exposes production | Use OIDC roles with tight trust conditions |
| Giving AdministratorAccess to save time | Any leak becomes a full account takeover | Start narrow and use IAM Access Analyzer to refine |
| Deleting the leaked commit and moving on | Bots already copied the key | Revoke and rotate first, then clean history |
| Scanning images but never failing builds | Reports pile up and nobody reads them | Fail on CRITICAL and track the rest with owners |
| Turning on logs with no alerts | Evidence exists but nobody sees the attack live | Alert on root logins, new regions and billing spikes |

---

## 10. Interview Questions on This Topic

Senior DevOps and platform interviews often end with an open question about securing a whole system. They want layers and priorities, not a list of tool names.

| Question | What a strong answer includes |
|---|---|
| How would you secure a new AWS account? | Root locked with MFA, SSO, least privilege, CloudTrail everywhere, GuardDuty, budget alerts |
| How should CI deploy to the cloud? | OIDC federation, short lived credentials, trust policy scoped to repo and branch |
| What do you do when a key leaks? | Revoke first, check CloudTrail for use, rotate, then clean history and add prevention |
| How do you harden a Kubernetes workload? | Non root, read only root, drop capabilities, seccomp, restricted PSA, network policies |
| Explain defense in depth with an example | Layers from commit to detection, each assuming the previous one failed |

#### A weak answer and a strong one

> I would use strong passwords, install a firewall and run a security scanner on the code.

> I start with identity, because most breaches use stolen credentials: SSO with MFA, no root use and least privilege roles. CI deploys through OIDC, so there are no stored keys. Pipelines scan secrets, dependencies and images and fail on critical findings. Pods run non root under the restricted standard. CloudTrail and GuardDuty feed alerts to on call. At my last company a leaked key cost us a night of crypto mining, and this baseline is what stopped it happening again.

The strong answer is ordered by risk, explains why each layer exists, and ends with a real story. That is what interviewers remember.

---

## 11. Try This Today

Do a free one hour security review of your own AWS free tier account and one GitHub repository.

- **Credential report:** run the two commands from section 2 and fix any user without MFA or with keys older than 90 days.
- **Secret scan:** install Gitleaks and run `gitleaks git --redact -v` in a personal repository.
- **Push protection:** enable secret scanning and push protection in the repository's security settings.
- **Billing alarm:** create a monthly budget in AWS Budgets with an email alert at 80%.
- **Pod check:** on a local kind or minikube cluster, label a namespace as restricted and apply a plain nginx Deployment to see what fails and why.

---

## 12. Key Takeaways

- Most attacks exploit basics: leaked keys, weak identity, misconfiguration and unpatched software.
- Identity comes first: SSO, MFA, least privilege and no daily root use.
- Keep secrets out of code, scan every commit, and revoke before you clean history.
- Pipelines should hold no cloud keys; OIDC gives short lived credentials scoped to a repo and branch.
- Harden images and pods, and back every layer with logs, detection and a tested runbook.
- This completes the **Security (DevSecOps)** course. You now have the full path from shift left and least privilege to supply chain security, compliance and a practical baseline you can apply at work tomorrow.
