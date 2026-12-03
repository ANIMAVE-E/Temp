# Principle of Least Privilege

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-principle-of-least-privilege

Laksh ran DevOps at an edtech startup in Noida with about 6 lakh students on its video platform. When the company was small, the CI pipeline needed to upload the website to S3, and the quickest way to stop permission errors was an IAM user called `ci-deploy` with the `AdministratorAccess` policy. "We will tighten it later," everyone agreed. Two years later, nobody had.

Then a contractor pushed a `.env` file containing that access key to a public GitHub fork. Automated bots scan public commits constantly, and within minutes the key was in use. By the time a billing alarm fired nine hours later, 48 GPU instances were mining cryptocurrency across four AWS regions, and the bill had crossed ₹7.6 lakh. The key could do anything in the account, so the attacker could too. The pipeline itself had only ever needed three actions on one bucket and one CloudFront distribution. Laksh was asked to make sure no identity in the company ever held that much power again.

![Map of this topic. A black header box reads Principle of Least Privilege and points to six parts. The idea, only what the job needs. Cloud IAM, scoped policies. Pipelines, OIDC with no stored keys. Kubernetes and Linux, RBAC, sudoers and grants. Security at work, Laksh's leaked key. Interview questions, what they really ask.](../images/security-devsecops-principle-of-least-privilege/1796024339994-972844671.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means

> 💡 **In one line**
> 
> The principle of least privilege says every user, service and process should get only the permissions it needs to do its job, only on the resources it needs, and only for as long as it needs them, and nothing more.

The idea is old. Jerome Saltzer and Michael Schroeder listed it among their design principles for protecting information in computer systems back in 1975. What has changed is the scale. A modern company has thousands of identities: engineers, CI pipelines, Kubernetes service accounts, Lambda functions, database users. Each one is a key that an attacker might steal.

Least privilege does not stop a key being stolen. It decides how much damage a stolen key can do. In Laksh's case, a key limited to one bucket would have let the attacker change the website, which is bad, but not launch GPU instances in four regions, which was a disaster. That is why least privilege is the partner of defense in depth: it shrinks the **blast radius** of every failure.

> Ask not "what might this service need some day?" but "what does it call today?"

---

## 2. Where Least Privilege Applies

It applies to every kind of identity, not only cloud users.

| Identity | Too much access looks like | Least privilege looks like | Tooling |
|---|---|---|---|
| Engineers | Everyone is an admin in production | Read only by default, time bound elevation when needed | IAM Identity Center permission sets, SSO groups |
| CI/CD pipelines | Long lived admin keys stored as secrets | OIDC roles limited to one repo, branch and job | GitHub Actions OIDC, GitLab ID tokens |
| Applications | Instance role with s3:* on all buckets | Role with the exact actions on the exact resources | IAM roles for EC2, EKS Pod Identity, IRSA |
| Kubernetes users | cluster-admin for the whole team | Namespaced Roles with only needed verbs | Role, RoleBinding, kubectl auth can-i |
| Linux users | Full sudo for the deploy account | sudo only for specific commands | /etc/sudoers.d, visudo |
| Databases | The app connects as the superuser | Separate users for app, migrations and reporting | PostgreSQL GRANT, MySQL GRANT |

---

## 3. How Cloud IAM Decides: Deny by Default

AWS IAM, Azure RBAC and Google Cloud IAM all start from the same rule: if nothing grants an action, it is denied. In AWS, an explicit `Deny` anywhere always wins over an `Allow`. That makes least privilege natural, because you only ever add what is needed.

![A top to bottom decision flow. A black request box holds who, which action and which resource. It goes to a white question: any explicit Deny? If yes, a grey box says denied, deny always wins. If no, it goes to a yellow question: any matching Allow? If no, a grey box says denied, implicit deny by default. If yes, a black box says allowed, only what was granted.](../images/security-devsecops-principle-of-least-privilege/1796024340905-763394865.png)

*A simplified view of AWS policy evaluation for a single account. Anything not allowed is denied.*

#### A policy scoped to the real job

Laksh listed what the pipeline actually did: sync the built site to one bucket and clear the CloudFront cache. This policy grants exactly that.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "UploadSiteFiles",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::learnhub-web-prod/*"
    },
    {
      "Sid": "ListSiteBucket",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::learnhub-web-prod"
    },
    {
      "Sid": "InvalidateCdn",
      "Effect": "Allow",
      "Action": "cloudfront:CreateInvalidation",
      "Resource": "arn:aws:cloudfront::111122223333:distribution/E2QWRUHEXAMPLE"
    }
  ]
}
```

*Object actions use the bucket/* ARN, while ListBucket uses the bucket ARN itself. Mixing these up is the most common cause of AccessDenied.*

Before attaching it, you can ask IAM how it would decide. The policy simulator command needs credentials with permission to run it, so try it only in your own account:

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::111122223333:role/learnhub-web-deploy \
  --action-names s3:PutObject ec2:RunInstances \
  --resource-arns arn:aws:s3:::learnhub-web-prod/index.html \
  --query "EvaluationResults[].[EvalActionName,EvalDecision]" \
  --output text
```

```plaintext
s3:PutObject	allowed
ec2:RunInstances	implicitDeny
```

That second line is the whole lesson in one word. With this role, the attacker who stole Laksh's key could not have started a single instance.

---

## 4. Pipelines Without Stored Keys

The second fix was removing the long lived key completely. GitHub Actions can prove its identity to AWS with an OpenID Connect token, and AWS hands back temporary credentials for a role whose trust policy only accepts that repository and branch.

![Top row, left to right: the workflow starts with the id-token write permission. GitHub issues a signed OIDC token. AWS STS, shown in yellow, checks the repository and branch in the token. Bottom row: temporary keys that expire in about an hour. The deploy runs, limited to one bucket and one CDN, shown in black.](../images/security-devsecops-principle-of-least-privilege/1796024341662-316253592.png)

*No secret is stored anywhere. Each run gets short lived keys that only this repository and branch can obtain.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:learnhub/web:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*The role's trust policy. The sub condition means only the main branch of learnhub/web can assume it. Forks and other branches are refused.*

```yaml
name: deploy-web
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::111122223333:role/learnhub-web-deploy
          aws-region: ap-south-1
      - run: aws s3 sync ./dist s3://learnhub-web-prod --delete
      - run: aws cloudfront create-invalidation --distribution-id E2QWRUHEXAMPLE --paths "/*"
```

*.github/workflows/deploy.yml. The permissions block is least privilege for the GitHub token too: read the code, request an OIDC token, nothing else.*

> **Note**
> 
> Never use a wildcard like repo:learnhub/* in the sub condition unless you really mean every branch and pull request of every matching repository. A loose trust policy undoes a tight permission policy.

---

## 5. Kubernetes RBAC: Namespaced and Narrow

Laksh's support team needed to read pod logs in the `payments` namespace during incidents. They had been given `cluster-admin`. A namespaced Role gives them exactly what they use.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: support-team-pod-reader
  namespace: payments
subjects:
  - kind: Group
    name: support-team
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
```

*Read only access to pods and their logs, in one namespace, for one group.*

```bash
kubectl auth can-i get pods --subresource=log -n payments --as=asha --as-group=support-team
kubectl auth can-i delete pods -n payments --as=asha --as-group=support-team
kubectl auth can-i get secrets -n payments --as=asha --as-group=support-team
```

*Impersonation lets an admin test what a user can do. Each line prints yes or no.*

```plaintext
yes
no
no
```

---

## 6. Linux Servers and Databases

#### sudo for one job, not every job

The `deploy` user on the API servers only ever restarted one service. Instead of full sudo, a drop in file allows exactly those commands.

```plaintext
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart learnhub-api, /usr/bin/systemctl status learnhub-api
```

*/etc/sudoers.d/deploy*

```bash
sudo visudo -cf /etc/sudoers.d/deploy
```

*Always check sudoers files with visudo. A syntax error in sudoers can lock everyone out of sudo.*

```plaintext
/etc/sudoers.d/deploy: parsed OK
```

#### Separate database users

The app connected to PostgreSQL as the owner of every table, so a SQL injection bug could have dropped them. Laksh split it into roles with only the rights each one needs.

```bash
psql -d learnhub -c "CREATE ROLE reporting LOGIN PASSWORD 'change-me';"
psql -d learnhub -c "GRANT CONNECT ON DATABASE learnhub TO reporting;"
psql -d learnhub -c "GRANT USAGE ON SCHEMA public TO reporting;"
psql -d learnhub -c "GRANT SELECT ON ALL TABLES IN SCHEMA public TO reporting;"
```

*A read only reporting user. The app user gets SELECT, INSERT, UPDATE and DELETE on its tables, and only the migration user can change the schema.*

---

## 7. Laksh's Cleanup, Step by Step

Cutting permissions on a live system can break things, so Laksh rolled it out carefully over three weeks.

1. **Contain:** deactivate the leaked key, terminate the rogue instances and contact AWS Support about the charges.
2. **Inventory:** list every IAM user, role and access key, and note when each was last used with IAM last accessed data.
3. **Measure real use:** turn on IAM Access Analyzer unused access findings and use its policy generation from CloudTrail logs to see which actions each role actually called.
4. **Replace keys:** move CI to OIDC roles and delete every long lived access key that a role can replace.
5. **Scope down:** swap broad policies for ones like the deploy policy above, test with the policy simulator and watch CloudTrail for AccessDenied errors for a week.
6. **Guard the edges:** give engineers read only access by default, with time bound admin access through IAM Identity Center when an incident needs it.

> 💡 **What changed**
> 
> Four months later a compromised npm package in the build tried to read credentials and call AWS from inside a CI run. It got temporary keys that expired within the hour and could only write to one bucket. The team rebuilt the site from a clean commit in 20 minutes, and the AWS bill did not move.

---

## 8. Common Myths

**✅ Pros**

- Reality: start broad in a sandbox, then use access logs to cut down before production.
- Reality: admins need least privilege most, because their keys open the most doors.
- Reality: permissions drift, so review unused access every quarter.
- Reality: scoped roles plus fast, time bound elevation keep teams quick and safe.

**❌ Cons**

- Myth: you must know every permission perfectly on day one.
- Myth: senior engineers and admins can be trusted with full access all the time.
- Myth: once policies are tight, the job is done.
- Myth: least privilege slows teams down too much to be worth it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Attaching AdministratorAccess to fix an error | Every leak of that identity becomes a full account takeover | Read the AccessDenied message and add the one missing action |
| Using wildcards like s3:* on Resource * | One service can read or delete every bucket | Name exact actions and exact resource ARNs |
| Long lived keys in CI secrets | Keys leak through logs, forks and laptops | Use OIDC roles with short lived credentials |
| Loose OIDC trust conditions | Any branch or fork can assume the role | Pin the sub claim to repo and branch |
| Never removing old access | Leavers and dead services keep working keys | Review last used data and delete unused access |

---

## 10. Interview Questions on This Topic

Expect this in almost every cloud and DevSecOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is the principle of least privilege? | Only the needed actions, on the needed resources, for the needed time |
| How do you find what a role really needs? | CloudTrail, IAM last accessed data, Access Analyzer policy generation |
| How should CI authenticate to AWS? | OIDC federation with a trust policy pinned to repo and branch, no stored keys |
| How do you apply it in Kubernetes? | Namespaced Roles, no cluster-admin for people, kubectl auth can-i to verify |
| Explicit deny versus implicit deny? | Nothing allowed means implicit deny; an explicit Deny overrides any Allow |

#### A weak answer and a strong one

> Least privilege means giving people fewer permissions so they cannot do bad things.

> Least privilege means each identity gets only the actions and resources it needs, for as long as it needs them, so a stolen credential has a small blast radius. After an admin CI key leaked at my company, we moved the pipeline to GitHub OIDC with a trust policy pinned to the main branch, scoped the role to one bucket and one CloudFront distribution, checked it with the IAM policy simulator, and used Access Analyzer to trim other roles.

The strong answer explains why it matters, names real mechanisms and shows how permissions were measured and tested, not guessed.

---

## 11. Try This Today

Practise on free tools in about 40 minutes. IAM itself has no charge.

- **Write a scoped policy:** in the IAM console of a free tier account, create a policy that allows only `s3:GetObject` on one bucket path and attach it to a test role.
- **Test it:** open the IAM policy simulator in the console and check that `s3:GetObject` is allowed and `s3:DeleteObject` is denied.
- **Practise RBAC:** on a local kind or minikube cluster, apply the Role and RoleBinding above and run the three `kubectl auth can-i` commands.
- **Audit yourself:** list your own access keys with `aws iam list-access-keys` and delete any you no longer use.

---

## 12. Key Takeaways

- Least privilege means only the needed actions, on the needed resources, for the needed time.
- It does not stop credentials leaking; it limits the blast radius when they do.
- Cloud IAM denies by default, and an explicit Deny always wins, so add only what the job calls.
- Replace long lived CI keys with OIDC roles pinned to a repo and branch.
- Apply it everywhere: Kubernetes Roles, sudoers rules, database users, and review unused access regularly.
- Next up is **Authentication vs Authorization**, which separates proving who you are from deciding what you are allowed to do.
