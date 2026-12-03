# Identity Across Clouds

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-identity-across-clouds

Aadhya ran the platform team at a health tech startup in Hyderabad with about 300 employees. The main product lived on Azure, the machine learning team trained models on AWS, and the analytics team had moved its reports to BigQuery on Google Cloud. Each cloud had grown its own logins. Azure used the company's Microsoft Entra ID accounts. AWS had 180 IAM users with passwords and access keys. Google Cloud had 46 accounts, a few of them personal Gmail addresses.

On a Saturday night an AWS billing alarm fired. Someone had launched 40 GPU instances in a region the company never used, and by Monday the bill was close to ₹6.8 lakh. The access key belonged to a data engineer who had left four months earlier. Their Entra account was disabled on the last day, but nobody remembered the AWS IAM user, and the key had been sitting in an old public GitHub repository. Aadhya found 23 more long lived keys pasted into CI pipelines. Offboarding meant three different consoles, and one had been missed.

![Map of this topic. A black header node reads Identity Across Clouds and points to six parts. One source of truth, Entra ID first. Three names, the same idea in Azure, AWS and GCP. People into AWS and GCP, SSO and SCIM. Aadhya's cleanup, leavers lose access. Workloads without keys, OIDC federation. And interview questions, what they really ask.](../images/azure-identity-across-clouds/1796034261655-112209972.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Identity Across Clouds Means

> 💡 **In one line**
> 
> Identity across clouds means every person and every workload has one identity in one trusted provider, and every cloud accepts that identity through federation, so access is granted, audited and removed in one place instead of three.

There are two kinds of identity to solve, and they need different tools.

| Who | Example | Right pattern |
|---|---|---|
| People | Engineers, analysts, on call staff | Single sign on with SAML or OIDC, plus SCIM provisioning |
| Workloads | CI pipelines, apps, scheduled jobs | Workload identity federation with OIDC tokens, no stored keys |
| Break glass | Emergency admin when the IdP is down | One or two local accounts, hardware MFA, alert on every use |

The rule underneath both is simple. Long lived secrets that live outside your identity provider are the thing to remove. Aadhya's ₹6.8 lakh weekend came from exactly one of those.

---

## 2. One Source of Truth: Entra ID and Your Directory

Most Indian enterprises already have Microsoft Entra ID because of Microsoft 365, and many still run Active Directory on premises. Pick one identity provider as the source of truth. For a company on Azure that is almost always Entra ID.

- **Microsoft Entra Connect Sync:** the older server based tool that syncs users, groups and password hashes from on premises AD to Entra ID.
- **Microsoft Entra Cloud Sync:** the lighter agent based option that Microsoft now recommends for new setups when it covers your needs.
- **HR driven provisioning:** Entra ID can also create and disable users from HR systems such as Workday or SuccessFactors, so a leaver is disabled when HR marks the exit.

Once Entra ID is the source, the other clouds become *service providers* that trust it. They never hold a password of their own for your staff.

---

## 3. People Into AWS and Google Cloud

For AWS, the clean pattern is **AWS IAM Identity Center** with Entra ID as the external identity provider. You add the AWS IAM Identity Center app from the Entra gallery, set up SAML single sign on, and turn on SCIM automatic provisioning so users and groups appear in Identity Center by themselves. In Identity Center you map groups to **permission sets**, which become IAM roles in each AWS account.

![Sign in flow from top to bottom. An engineer opens the AWS access portal. They are sent to Microsoft Entra ID, highlighted in yellow, which checks MFA and Conditional Access. Entra ID returns a signed, short lived SAML assertion. IAM Identity Center, also yellow, maps groups to permission sets. The final outcome in black is a role in the AWS account with temporary credentials only. A dotted line from Entra ID to Identity Center shows SCIM provisioning about every 40 minutes.](../images/azure-identity-across-clouds/1796034262380-944272279.png)

*Entra ID decides who you are. AWS only decides what that group may do.*

Engineers then use the CLI with SSO instead of access keys.

```bash
aws configure sso --profile ml-dev
aws sso login --profile ml-dev
aws sts get-caller-identity --profile ml-dev
```

*configure sso asks for the start URL, such as https://d-9067xxxxxx.awsapps.com/start, the Identity Center region, the account and the permission set.*

The output shows an assumed role created by a permission set, not an IAM user; your account ID and names will differ.

```plaintext
{
    "UserId": "AROAZ4XKQ7EXAMPLE5T2N:aadhya.r@acmehealth.in",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/AWSReservedSSO_MLEngineer_3f1c9a2b7d4e6f80/aadhya.r@acmehealth.in"
}
```

For Google Cloud there are two supported options. You can sync users into Cloud Identity with the Entra gallery app for Google Cloud and use SAML for sign in, or you can use **Workforce Identity Federation**, which lets Entra ID users reach the Google Cloud console and gcloud without creating Google accounts at all. Aadhya picked Workforce Identity Federation, which also got rid of the personal Gmail logins.

---

## 4. Workloads Without Keys: OIDC Federation

Pipelines were the bigger problem: 23 keys copied into CI settings. Modern clouds can trust a signed **OIDC token** from GitHub, GitLab, Kubernetes or another cloud, check a few claims, and hand back short lived credentials. Nothing is stored.

![Token exchange in three rows. First row: a GitHub Actions job in environment prod gets an OIDC token signed by GitHub, highlighted in yellow. Second row: the token goes to two places side by side, Entra ID, which checks a federated credential, and AWS STS, which checks the role trust policy. Third row: both lead to the final outcome in black, short lived access with no stored keys anywhere.](../images/azure-identity-across-clouds/1796034263048-584211047.png)

*One signed token, checked by each cloud against its own rule.*

On the Azure side, add a federated credential to the app registration the pipeline uses.

```json
{
  "name": "github-reports-prod",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:acmehealth/reports-api:environment:prod",
  "audiences": ["api://AzureADTokenExchange"]
}
```

*fic.json: only jobs from this repository running in the prod environment can sign in.*

```bash
az ad app federated-credential create --id "$APP_ID" --parameters fic.json
```

On the AWS side, register GitHub as an OIDC provider once, then give the role a trust policy that checks the same claims.

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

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
          "token.actions.githubusercontent.com:sub": "repo:acmehealth/reports-api:environment:prod"
        }
      }
    }
  ]
}
```

*trust.json for the gh-reports-deploy role. Without the sub condition, any repository on GitHub could assume it.*

Now one workflow signs in to both clouds with no secrets at all.

```yaml
name: deploy-reports
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: prod
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
        with:
          client-id: ${{ vars.AZURE_CLIENT_ID }}
          tenant-id: ${{ vars.AZURE_TENANT_ID }}
          subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gh-reports-deploy
          aws-region: ap-south-1
      - run: |
          az account show --query name -o tsv
          aws sts get-caller-identity --query Arn --output text
```

*id-token: write lets the job ask GitHub for an OIDC token. The IDs are plain variables, not secrets.*

In the job log the last step prints this; your names will differ.

```plaintext
sub-health-prod
arn:aws:sts::123456789012:assumed-role/gh-reports-deploy/GitHubActions
```

The same idea works between clouds. An Azure Function with a managed identity can read BigQuery through a Google Cloud workload identity pool that trusts Entra ID tokens.

```bash
gcloud iam workload-identity-pools create azure-pool \
  --location=global --display-name="Azure workloads"

gcloud iam workload-identity-pools providers create-oidc entra \
  --location=global \
  --workload-identity-pool=azure-pool \
  --issuer-uri="https://sts.windows.net/${TENANT_ID}/" \
  --allowed-audiences="api://gcp-reports-reader" \
  --attribute-mapping="google.subject=assertion.sub"
```

*The subject becomes the managed identity's object ID, which you then grant a role such as roles/bigquery.dataViewer.*

---

## 5. Same Idea, Three Names

| Concept | Azure | AWS | Google Cloud |
|---|---|---|---|
| Workforce sign in | Microsoft Entra ID | IAM Identity Center | Cloud Identity or Workforce Identity Federation |
| Permission bundle | Azure RBAC role | Permission set and IAM role | IAM role |
| Identity for a cloud resource | Managed identity | IAM role for EC2, Lambda and others | Service account |
| Trust an outside OIDC token | Federated identity credential | IAM OIDC provider and AssumeRoleWithWebIdentity | Workload Identity Federation |
| Sign in logs | Entra sign in logs | CloudTrail | Cloud Audit Logs |

> **Note**
> 
> GitHub's subject claim changes when a job uses an environment. A job with `environment: prod` sends `repo:org/repo:environment:prod`, not `ref:refs/heads/main`. Most failed first attempts come from this mismatch.

---

## 6. Aadhya's Cleanup, Replayed Properly

1. **Contain:** deactivate and delete the leaked key, terminate the GPU instances and raise a billing case with AWS.
2. **Inventory:** list every IAM user and access key with `aws iam generate-credential-report`, and every Google account with project roles.
3. **Federate people:** connect Entra ID to IAM Identity Center and Workforce Identity Federation, with groups like *ml-engineers* and *analytics-readers*.
4. **Federate pipelines:** replace all 23 CI keys with OIDC, one repository at a time.
5. **Delete the old way:** remove the 180 IAM users and add an SCP that denies `iam:CreateAccessKey` outside a small admin role.
6. **Keep break glass:** two emergency accounts per cloud with hardware keys and an alert on every sign in.

Six weeks later a senior analyst left. HR marked the exit at 6 PM, Entra ID disabled the account, and the next SCIM cycle removed the user from AWS within 40 minutes. Google Cloud access stopped at once because it was federated. Nobody opened a single extra console.

> 💡 **What changed**
> 
> Not the clouds. Aadhya stopped creating identities inside each cloud and made every cloud trust one provider. Access now has one off switch.

---

## 7. Common Myths

**✅ Pros**

- Reality: OIDC federation gives pipelines short lived credentials with no stored keys.
- Reality: each cloud keeps its own permissions; federation only shares who the user is.
- Reality: SCIM runs on a schedule, so removal is fast but not instant.
- Reality: you still need break glass accounts in case the IdP is down.

**❌ Cons**

- Myth: CI pipelines need access keys stored as secrets.
- Myth: federating with Entra ID gives Microsoft control of your AWS permissions.
- Myth: disabling a user in Entra ID removes AWS sessions that very second.
- Myth: with SSO you can delete every local admin account.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trust policy without a sub condition | Any GitHub repository can assume the role | Pin aud and sub to one repo and environment |
| Assigning AWS access to users, not groups | Access drifts and leavers stay assigned | Assign permission sets to Entra groups |
| Keeping IAM users after SSO goes live | Old keys stay valid and get leaked | Delete them and block key creation with an SCP |
| Wildcard subjects like repo:org/* | Every repository in the org gets prod access | One federated credential per repo and environment |
| No break glass account | An IdP outage locks everyone out | Two vaulted accounts with hardware MFA |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you give Entra ID users access to AWS? | IAM Identity Center, SAML SSO, SCIM, groups mapped to permission sets |
| How does a pipeline deploy without keys? | OIDC token, federated credential or trust policy, aud and sub checks |
| What is SCIM for? | Automatic create, update and remove of users and groups in the target |
| How do you offboard across three clouds? | Disable in the IdP, SCIM and federation remove access, no local users |
| What is a break glass account? | Emergency local admin, vaulted, hardware MFA, alerts on use |

#### A weak answer and a strong one

> We create an IAM user for each engineer in AWS and store the CI access keys in GitHub secrets.

> Entra ID is our single identity provider. People reach AWS through IAM Identity Center with SAML and SCIM, and Google Cloud through Workforce Identity Federation. Pipelines use GitHub OIDC with trust policies pinned to repo and environment, so we store no cloud keys. When we did this we removed 180 IAM users and 23 CI keys, and a leaver now loses AWS access within one SCIM cycle.

The strong answer separates people from workloads, names the real services and gives numbers from actual work.

---

## 10. Try This Today

- **Set up OIDC:** in a free Azure account, create an app registration and add a federated credential for one of your own GitHub repositories.
- **Run it:** add the workflow above with only the `azure/login` step and `az account show`. It should pass with no secrets.
- **Break it:** change the job's environment name and watch the login fail with a subject mismatch error. Read the error carefully.
- **Bonus on AWS:** create the OIDC provider and a role with a read only policy in a free tier account, then add the AWS step.

---

## 11. Key Takeaways

- Pick one identity provider, usually Entra ID on Azure, and make every cloud trust it.
- People reach AWS through IAM Identity Center and Google Cloud through federation, with SCIM keeping groups in sync.
- Workloads use OIDC federation, so pipelines and apps need no stored keys.
- Always pin the audience and subject claims to one repository and environment.
- Keep two break glass accounts per cloud and delete everything else that is local.
- Next up is **Hybrid Security**, which brings servers in your own data centre and other clouds under the same Defender, Policy and Sentinel controls.
