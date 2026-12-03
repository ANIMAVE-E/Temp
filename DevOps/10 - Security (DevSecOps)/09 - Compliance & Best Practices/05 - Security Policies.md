# Security Policies

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-policies

Shaurya ran platform engineering at a payroll SaaS company in Hyderabad: 45 engineers, three AWS accounts and two EKS clusters. The company had a security policy. It was a 38 page PDF in Google Drive, signed by the founders in 2022, and as far as anyone could tell, read by nobody since.

Then a large manufacturing client, worth about ₹1.8 crore a year, ran a security review before renewal. Their scanner found an S3 bucket called `payslip-demo-2025` that anyone on the internet could list. Inside were 12,000 real payslip PDFs that a developer had copied for a sales demo eight months earlier. The PDF policy clearly said customer data must never be public. It just had no way to stop anyone. The client gave the company 30 days to show real controls, and Shaurya got the job.

![Map of this topic. At the top is a black header node, Security Policies. It points to six parts in two rows of three. Top row: what a policy is, rules the company keeps, in yellow. Four layers, policy to guideline. Policy as code, self running checks, in yellow. Bottom row: guardrails in AWS, SCPs and public access block. In Kubernetes, Pod Security and Kyverno. Interview questions, what they really ask, in grey.](../images/security-devsecops-security-policies/1796024720780-817762314.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Policy Actually Is

> 💡 **In one line**
> 
> A security policy is a short, approved statement of the security rules a company commits to, with an owner, a scope and a review date, which is then backed by detailed standards and automated checks that make the rules real.

A policy answers *what* and *why*: "customer data is never publicly accessible". It does not say which AWS setting to click. That detail belongs in lower layers, which change far more often than the policy itself.

For a DevOps engineer, the important shift is this: a policy that only exists as a document is a promise. A policy that is also written as code in your pipelines, cloud accounts and clusters is a **guardrail**. Auditors increasingly ask to see both.

> If a rule matters, a machine should check it. If it does not matter, remove it from the policy.

---

## 2. Why Policies Matter to DevOps Teams

Security policies used to be the compliance team's problem. Now most of the rules land on infrastructure that DevOps teams build and run.

| Driver | What it expects | Where DevOps feels it |
|---|---|---|
| ISO/IEC 27001:2022 | Approved policies plus Annex A controls, starting with control 5.1 | Access, logging, change and backup controls on your infra |
| SOC 2 (AICPA) | Controls that work over a period, with evidence | Auditors sample PRs, access reviews and alerts |
| CERT-In directions (2022) | Report incidents within 6 hours, keep logs for 180 days | Log retention, time sync and incident runbooks |
| DPDP Act 2023 | Reasonable security safeguards for personal data | Encryption, access control and breach handling |
| Enterprise customer contracts | Security questionnaires and right to audit | Exactly what Shaurya faced |

Notice the pattern: every one of these asks for *evidence that rules are followed*, not just a document saying they exist.

---

## 3. Policy, Standard, Procedure and Guideline

Most companies organise security rules in four layers. Mixing them up is why policies turn into 38 page PDFs.

| Layer | Answers | Example | Changes |
|---|---|---|---|
| Policy | What and why, approved by leadership | Customer data is never publicly accessible | Rarely, reviewed yearly |
| Standard | Measurable rules that apply everywhere | All S3 buckets block public access; TLS 1.2 or higher | When technology changes |
| Procedure | Step by step how to do something | How to request a temporary exception | Often |
| Guideline | Recommended practice, not mandatory | Prefer short lived IAM roles over access keys | Often |

Shaurya threw away the PDF and wrote a two page policy set, each part in the same short shape:

```plaintext
Policy:  Data Protection Policy  (v2.0)
Owner:   Head of Platform
Scope:   All production AWS accounts, EKS clusters and SaaS tools
Review:  Every 12 months, next due 2027-11

Rules
1. Customer data is never publicly accessible.
2. Customer data is encrypted at rest and in transit.
3. Production access uses SSO and MFA, no shared users.
4. Access is reviewed every quarter by the data owner.

Exceptions
Raised as a ticket, approved by the Head of Platform,
valid for at most 30 days, listed in the exceptions register.

Enforcement
Standard STD-07 and the guardrails in the platform repo.
```

*Short rules, a named owner, a review date and a real exception process. The technical detail lives in standards and code.*

> **Note**
> 
> Every DevOps facing company needs at least these policies: information security, access control, data protection and classification, change management, logging and monitoring, incident response, backup and recovery, and vendor or third party risk.

---

## 4. Policy as Code: Making Rules Check Themselves

**Policy as code** means writing a standard in a language a tool can evaluate, keeping it in Git, reviewing it in pull requests and running it automatically. One rule is usually enforced at several points, because each point catches different mistakes.

![One rule enforced in layers, top to bottom. A black node: written policy, no public customer data. Below it, in yellow, the standard: every bucket blocks public access. It points to four enforcement points in a dashed box, in two rows. Top row: pull request, where Checkov fails the Terraform plan, and cluster, with a Kyverno admission check. Bottom row: AWS account, with an SCP and account level block, and detect drift, with AWS Config and Security Hub.](../images/security-devsecops-security-policies/1796024721606-981414572.png)

*Prevent in the pull request, block in the account and cluster, and detect anything that slips through.*

| Tool | Where it runs | Typical rule |
|---|---|---|
| Checkov, tfsec in Trivy | CI on Terraform and Kubernetes files | No public S3 bucket, encryption turned on |
| AWS Organizations SCPs | Every API call in member accounts | Only Indian regions, CloudTrail cannot be stopped |
| Kyverno, OPA Gatekeeper | Kubernetes admission | No privileged pods, no latest tag |
| Pod Security Admission | Built into Kubernetes | Namespace must meet the restricted profile |
| AWS Config, Security Hub | After resources exist | Flag drift and score against benchmarks |

#### Shift left: fail the pull request

```bash
checkov -d infra/ --framework terraform --compact
```

*Checkov scans Terraform files for hundreds of built in checks. Run it in CI so a bad change never reaches terraform apply.*

Run against the demo bucket's Terraform, the output looks similar to this:

```plaintext
terraform scan results:

Passed checks: 41, Failed checks: 2, Skipped checks: 0

Check: CKV_AWS_53: "Ensure S3 bucket has block public ACLS enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.payslip_demo
	File: /s3.tf:14-20
Check: CKV_AWS_54: "Ensure S3 bucket has block public policy enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.payslip_demo
	File: /s3.tf:14-20
```

---

## 5. Guardrails in AWS

CI checks only see changes made through Terraform. Someone with console access can still click a bucket public. So Shaurya added guardrails at the account level that no pull request can skip.

#### Block public access for the whole account

```bash
aws s3control put-public-access-block \
  --account-id 111122223333 \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

*One call per account. After this, no bucket in the account can be made public, whatever its own settings say.*

#### A service control policy for the whole organisation

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyOutsideIndianRegions",
      "Effect": "Deny",
      "NotAction": ["iam:*", "organizations:*", "sts:*", "support:*", "cloudfront:*", "route53:*", "budgets:*"],
      "Resource": "*",
      "Condition": {
        "StringNotEquals": { "aws:RequestedRegion": ["ap-south-1", "ap-south-2"] }
      }
    },
    {
      "Sid": "ProtectAuditTrail",
      "Effect": "Deny",
      "Action": ["cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail"],
      "Resource": "*"
    },
    {
      "Sid": "KeepPublicAccessBlockOn",
      "Effect": "Deny",
      "Action": "s3:PutAccountPublicAccessBlock",
      "Resource": "*"
    }
  ]
}
```

*Workloads stay in Mumbai (ap-south-1) and Hyderabad (ap-south-2), the audit trail cannot be switched off, and nobody can undo the account level public access block.*

SCPs never grant permissions; they only set the maximum anyone in a member account can do, even an administrator. They do not apply to the management account, which is one more reason to run no workloads there.

---

## 6. Guardrails in Kubernetes

Inside the clusters, rules are enforced at **admission**: the moment the API server receives a request, before anything is stored or scheduled.

![Kubernetes admission flow in two rows. Top row from left to right: kubectl apply sends a pod with nginx:latest. The API server checks authentication and RBAC, which pass. The admission webhook, highlighted in yellow, is where Kyverno evaluates its rules. From the webhook two outcomes on the second row: rules pass and the object is saved to etcd, or, in black, a rule fails and the request is denied with a message.](../images/security-devsecops-security-policies/1796024722280-133179430.png)

*Admission control is the last gate before an object exists in the cluster.*

#### Start with built in Pod Security Admission

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: payroll
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
    pod-security.kubernetes.io/warn: restricted
```

*The restricted profile blocks privileged pods, host namespaces and root containers in this namespace. No extra tool is needed.*

#### Add company rules with Kyverno

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-pinned-images
spec:
  background: true
  rules:
    - name: no-latest-tag
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        failureAction: Enforce
        message: "Use a pinned image tag or digest, not latest."
        pattern:
          spec:
            containers:
              - image: "!*:latest"
    - name: require-team-label
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        failureAction: Enforce
        message: "Every pod needs a team label for ownership."
        pattern:
          metadata:
            labels:
              team: "?*"
```

*failureAction: Enforce blocks the request. Set it to Audit first to see what would break without stopping anyone.*

When a developer applies a pod that uses `nginx:latest`, kubectl prints a denial similar to this:

```plaintext
Error from server: error when creating "pod.yaml": admission webhook "validate.kyverno.svc-fail" denied the request:

resource Pod/payroll/web was blocked due to the following policies

require-pinned-images:
  no-latest-tag: 'validation error: Use a pinned image tag or digest, not latest.
    rule no-latest-tag failed at path /spec/containers/0/image/'
```

> **Note**
> 
> Roll out new rules in Audit mode for a week, read the policy reports, fix existing workloads, then switch to Enforce. Flipping straight to Enforce on a busy cluster is how platform teams lose trust.

---

## 7. Shaurya's 30 Days, Done Properly

1. **Contain:** made the demo bucket private, deleted the copied payslips and checked CloudTrail and any available access logs for downloads.
2. **Rewrite:** replaced the 38 page PDF with eight short policies and standards like STD-07, each with an owner and a review date.
3. **Block at the account:** turned on account level public access block in all three accounts and attached the SCP.
4. **Shift left:** added Checkov to every Terraform pull request, failing on high severity checks.
5. **Guard the clusters:** labelled namespaces restricted and rolled out Kyverno rules in Audit, then Enforce after one week.
6. **Prove it:** enabled AWS Config and Security Hub so drift showed up on a dashboard the client's auditor could see.

On day 26 the client's scanner ran again and found nothing public. Their auditor asked how Shaurya knew it would stay that way, and the answer was a pull request link, an SCP and a Kyverno policy report, not a signature on a PDF. The contract was renewed.

> 💡 **What changed**
> 
> The rules barely changed. Customer data was never supposed to be public in 2022 either. What changed was that each rule now had an owner, a measurable standard and a guardrail in code that blocks the mistake before it happens.

---

## 8. Common Myths

**✅ Pros**

- Reality: a two page policy that people read beats a long one that nobody opens.
- Reality: policies set direction; standards and code do the enforcement.
- Reality: good guardrails come with a fast, time limited exception process.
- Reality: auditors want evidence that controls work, not just documents.

**❌ Cons**

- Myth: a longer policy means better security.
- Myth: once the policy is signed, the company is secure.
- Myth: policy as code means engineers can never ship anything unusual.
- Myth: compliance is only paperwork for the legal team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting tool settings in the policy | The policy goes stale every time a tool changes | Keep policy short; put details in standards and code |
| Enforcing new rules on day one | Deployments break and teams demand the rule be removed | Run in Audit mode first and fix existing workloads |
| No exception process | People bypass guardrails with admin access | Ticketed exceptions with an owner and an expiry date |
| Checking only in CI | Console changes skip every check | Add account and cluster guardrails plus drift detection |
| No owner or review date | Nobody updates the policy after a reorg | Name an owner role and review at least yearly |

---

## 10. Interview Questions on This Topic

Policy questions show up in DevSecOps, platform and SRE interviews, often framed around an audit or an incident.

| Question | What a strong answer includes |
|---|---|
| Policy vs standard vs procedure? | What and why, measurable rules, step by step how, with a real example |
| What is policy as code? | Rules in Git, reviewed, tested and enforced by tools like Kyverno, OPA or SCPs |
| How would you stop public S3 buckets? | Checkov in CI, account level block, SCP, AWS Config for drift |
| How do you roll out a new cluster policy safely? | Audit mode, read reports, fix workloads, then Enforce, with exceptions |
| What does an auditor want to see? | Approved policy, owner, evidence the control works over time |

#### A weak answer and a strong one

> We have a security policy document that everyone has to follow, and we do yearly training.

> Our policies are short and owned, and each rule maps to a standard and a guardrail. For example, no public customer data maps to Checkov in every Terraform PR, account level S3 public access block, an SCP that stops anyone turning it off, and AWS Config to catch drift. In clusters we use Pod Security restricted plus Kyverno, rolled out in Audit before Enforce, with time limited exceptions.

The strong answer connects one written rule to several enforcement points, mentions a safe rollout and shows how exceptions are handled. That is what interviewers mean by mature security governance.

---

## 11. Try This Today

Everything below is free and runs on a laptop with Docker in about 30 minutes.

- **Create a cluster:** `kind create cluster --name policy-lab`
- **Install Kyverno:** `helm repo add kyverno https://kyverno.github.io/kyverno/` then `helm install kyverno kyverno/kyverno -n kyverno --create-namespace`
- **Apply the policy:** save the ClusterPolicy above as `policy.yaml` and run `kubectl apply -f policy.yaml`
- **Break the rule:** `kubectl run web --image=nginx:latest` and read the denial message
- **Fix it:** `kubectl run web --image=nginx:1.27 --labels=team=platform` and confirm the pod is created
- **Write one policy:** draft a half page access control policy with an owner, scope, four rules, an exception process and a review date.

---

## 12. Key Takeaways

- A security policy states what the company commits to and why; standards and procedures hold the detail.
- Short policies with an owner, scope, exception process and review date actually get used.
- Policy as code turns rules into guardrails: Checkov in CI, SCPs in AWS, Kyverno and Pod Security in Kubernetes.
- Enforce one rule at several points and detect drift, because each point misses something.
- Roll out new rules in Audit mode first, and keep a fast, time limited exception path.
- Next up is **Patch Management**, which covers how to keep servers, images and clusters patched on time without breaking production.
