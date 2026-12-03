# Cloud IAM

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-iam

Advik was the only platform engineer at a logistics startup in Pune that ran its booking and invoice apps on a ROSA cluster in the AWS Mumbai region. To let the invoice service write PDFs to S3, a developer had created an IAM user, generated an access key, and stored it in a Secret. The same key also ended up in a Helm values file. One Tuesday that file was pushed to a public GitHub repository by mistake.

Within four hours someone had used the key to start 60 large instances in another region. By the time the billing alert fired, the bill had jumped by ₹4.2 lakh. Advik spent the whole weekend hunting down 14 static keys spread across 9 namespaces, rotating each one and restarting apps. On Monday the CTO asked a simple question: why does anything in our cluster hold a permanent cloud key at all? This lesson is the answer Advik built.

![Map of this topic. At the top is Cloud IAM. Below it are six parts: three kinds of identity, people, operators and pods. Pod roles, service account to IAM role. Credential modes, mint, passthrough and manual. Advik's key leak, fixed with short tokens. Short lived tokens, STS, Workload ID and WIF. And interview questions, what they really ask.](../images/openshift-cloud-iam/1796028166423-692427728.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud IAM Means for OpenShift

> 💡 **In one line**
> 
> Cloud IAM for OpenShift is the way a cluster, its operators and its pods prove who they are to AWS, Azure or Google Cloud, so each one gets only the cloud permissions it needs, ideally through short lived tokens instead of stored keys.

An OpenShift cluster on a cloud is constantly calling cloud APIs. The machine API creates and deletes instances. The ingress operator creates load balancers and DNS records. The storage driver creates and attaches disks. The image registry writes to a bucket. Your own apps may read from S3, Azure Blob Storage or a Google Cloud Storage bucket. Every one of those calls needs an identity and a set of permissions.

**Cloud IAM** is where those permissions live: AWS Identity and Access Management, Microsoft Entra ID with Azure role based access control, and Google Cloud IAM. OpenShift RBAC decides what someone can do *inside* the cluster. Cloud IAM decides what the cluster can do *in your cloud account*. Mixing up these two layers is the root of most confusion.

---

## 2. Three Kinds of Identity in a Cloud Cluster

Before touching any command, sort every cloud identity into one of three groups. Each group is handled differently.

| Who needs access | Example | How it should get cloud access |
|---|---|---|
| People | An SRE opening the AWS console or running rosa commands | Their own cloud login through SSO, never a shared key |
| Cluster operators | Ingress, storage, image registry, machine API | Roles created from CredentialsRequests, using short lived tokens |
| Your workloads | The invoice service writing to S3 | A service account mapped to its own narrow cloud role |

People logging in to the OpenShift console is a separate topic. That goes through the cluster OAuth server and an identity provider such as Microsoft Entra ID, GitHub or an LDAP directory, and then OpenShift RBAC. A developer can be cluster admin in OpenShift and have zero rights in the AWS account, and that is often exactly right.

---

## 3. How the Cloud Credential Operator Hands Out Access

Every OpenShift component that needs cloud access declares it in a `CredentialsRequest` object: which cloud permissions it wants and which Secret it expects to read them from. The **Cloud Credential Operator** (CCO) turns those requests into real credentials. How it does that depends on the credentials mode.

![The Cloud Credential Operator, shown as a black header that reads CredentialsRequests, has three possible modes. Mint, where an admin key creates separate users. Passthrough, where one shared admin key is used. And manual with tokens, highlighted in yellow, where ccoctl creates roles. Only manual with tokens leads to the black outcome box: no long lived keys inside the cluster.](../images/openshift-cloud-iam/1796028168506-715828010.png)

*The three credential modes. Only manual mode with short lived tokens keeps permanent keys out of the cluster.*

- **Mint:** the CCO uses a powerful admin credential to create a separate cloud user with limited permissions for each component. Each of those still has a long lived key.
- **Passthrough:** the CCO copies the one admin credential to every component. Every component effectively holds the admin key.
- **Manual:** the CCO does not create anything. An admin creates the cloud identities ahead of time. Combined with short lived tokens, this is the mode you want in production.

You can check which mode a running cluster uses. The outputs below are from a self managed OpenShift 4.x cluster on AWS installed in manual mode; your names will differ.

```bash
oc get cloudcredential cluster -o jsonpath='{.spec.credentialsMode}{"\n"}'
oc get credentialsrequests -n openshift-cloud-credential-operator | head -5
```

*An empty mode means the default for that platform, usually mint or passthrough. Manual is shown explicitly.*

```plaintext
Manual
NAME                                                  AGE
aws-ebs-csi-driver-operator                           41d
cloud-credential-operator-iam-ro                      41d
openshift-cluster-api-aws                             41d
openshift-image-registry                              41d
```

---

## 4. Short Lived Tokens: STS, Workload ID and WIF

The idea is the same on all three clouds. The cluster runs its own OpenID Connect (OIDC) issuer that signs service account tokens. You register that issuer with the cloud as a trusted identity provider. A component shows its signed token to the cloud, and the cloud swaps it for temporary credentials that expire on their own.

|  | AWS | Azure | Google Cloud |
|---|---|---|---|
| Feature name | AWS STS with web identity | Microsoft Entra Workload ID | Workload Identity Federation |
| What the token becomes | Temporary keys for an IAM role | A token for a managed identity | A token for a service account |
| Managed offering | ROSA, where STS is the standard | ARO, with service principal or managed identities | OpenShift Dedicated on Google Cloud |
| Self managed setup | ccoctl aws create-all | ccoctl azure create-all | ccoctl gcp create-all |

#### Self managed install in manual mode

For a self managed cluster, you set the mode in `install-config.yaml` before running the installer.

```yaml
apiVersion: v1
baseDomain: example.in
credentialsMode: Manual
metadata:
  name: prod-mum
platform:
  aws:
    region: ap-south-1
```

*Only the fields that matter here are shown. A real install-config also has networking, compute and pull secret sections.*

Then you pull the `ccoctl` tool and the list of CredentialsRequests out of the release image, and let `ccoctl` create the IAM roles, the OIDC provider and a private bucket that hosts the issuer keys.

```bash
RELEASE_IMAGE=$(./openshift-install version | awk '/release image/ {print $3}')
oc adm release extract --command=ccoctl --to=. "$RELEASE_IMAGE"
oc adm release extract --credentials-requests --included \
  --install-config=./install-dir/install-config.yaml \
  --to=./credrequests "$RELEASE_IMAGE"
./ccoctl aws create-all \
  --name=prod-mum \
  --region=ap-south-1 \
  --credentials-requests-dir=./credrequests \
  --output-dir=./ccoctl-output \
  --create-private-s3-bucket
cp ./ccoctl-output/manifests/* ./install-dir/manifests/
cp -a ./ccoctl-output/tls ./install-dir/
```

*`--included` extracts only the requests for components your install config enables. The generated manifests hold role ARNs, not keys.*

#### ROSA does most of this for you

On ROSA, the `rosa` CLI creates the account wide roles and the OIDC configuration. ROSA with hosted control planes always uses STS.

```bash
rosa create account-roles --hosted-cp --mode auto --yes
rosa create oidc-config --mode auto --yes
```

*Account roles are shared by clusters in the account. Operator roles are created per cluster during cluster creation.*

---

## 5. Giving a Pod Its Own Cloud Role

Operators are handled. Now Advik's real problem: the invoice service. On OpenShift on AWS with STS, a pod identity webhook watches for service accounts that carry a role annotation. When a pod uses that service account, the webhook mounts a projected token and sets environment variables that the AWS SDKs already understand.

![Flow in two rows. First row, left to right: a pod using the invoice-api service account, a projected token signed by the cluster, and AWS STS receiving a web identity call, highlighted. Second row: IAM checks the issuer and the trust policy, highlighted, then issues temporary keys that last about one hour, and finally the pod reaches the S3 bucket, invoice files only.](../images/openshift-cloud-iam/1796028167184-580584992.png)

*No key is stored anywhere. The pod trades a signed token for keys that expire on their own.*

First, the trust policy on the IAM role. It says only one service account in one namespace may assume this role.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/oidc.op1.openshiftapps.com/2f8k3lq9v1ab"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "oidc.op1.openshiftapps.com/2f8k3lq9v1ab:sub": "system:serviceaccount:billing:invoice-api"
        }
      }
    }
  ]
}
```

*trust.json. The sub condition pins the role to the invoice-api service account in the billing namespace.*

```bash
OIDC=$(rosa describe cluster -c prod-mum -o json | jq -r .aws.sts.oidc_endpoint_url | sed 's|https://||')
echo "$OIDC"
aws iam create-role --role-name invoice-api-s3 \
  --assume-role-policy-document file://trust.json
aws iam attach-role-policy --role-name invoice-api-s3 \
  --policy-arn arn:aws:iam::123456789012:policy/invoice-bucket-rw
```

*Find the cluster issuer, then create the role and attach a policy that allows only the invoice bucket.*

Then the service account and the Deployment. The only cloud specific line is the annotation.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: invoice-api
  namespace: billing
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::123456789012:role/invoice-api-s3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-api
  namespace: billing
spec:
  replicas: 2
  selector:
    matchLabels:
      app: invoice-api
  template:
    metadata:
      labels:
        app: invoice-api
    spec:
      serviceAccountName: invoice-api
      containers:
        - name: api
          image: quay.io/shipfast/invoice-api:2.4.1
          env:
            - name: AWS_REGION
              value: ap-south-1
          ports:
            - containerPort: 8080
```

*The annotation key is the same one EKS uses, because OpenShift runs the same upstream pod identity webhook.*

To verify, look inside a running pod. On a ROSA cluster the output looks like this; your account number and session name will differ.

```bash
oc exec -n billing deploy/invoice-api -- env | grep ^AWS_
oc exec -n billing deploy/invoice-api -- aws sts get-caller-identity
```

```plaintext
AWS_REGION=ap-south-1
AWS_ROLE_ARN=arn:aws:iam::123456789012:role/invoice-api-s3
AWS_WEB_IDENTITY_TOKEN_FILE=/var/run/secrets/eks.amazonaws.com/serviceaccount/token
{
    "UserId": "AROAX4KQ7EXAMPLE3HZ:botocore-session-1764488123",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/invoice-api-s3/botocore-session-1764488123"
}
```

> **Note**
> 
> The Arn says assumed-role, not user. That single word tells you the pod is using temporary credentials from STS instead of a stored access key.

---

## 6. Advik's Fix, Step by Step

Advik did not try to fix everything in one night. The cleanup took two weeks and went in this order.

1. **Inventory:** searched every namespace for Secrets containing `aws_access_key_id` and listed all 14 keys with their owners.
2. **Check the cluster:** confirmed the ROSA cluster already used STS for its operators, so only app keys were left.
3. **One role per app:** created a narrow IAM role per service, each trusting exactly one service account.
4. **Annotate and roll:** added the annotation, restarted the Deployment and checked `get-caller-identity` showed assumed-role.
5. **Delete the old key:** deactivated the IAM user key, waited a day for errors, then deleted the user and the Secret.
6. **Guard the future:** added a CI check that fails any pull request containing an AWS access key pattern.

A month later a developer again pushed a config file to a public repo. This time it held only a role ARN, which is useless without a token signed by the cluster. Nothing happened, and the bill did not move.

> 💡 **What changed**
> 
> The cluster never got a new permission. What changed is where trust lives: instead of a secret string that works from anywhere in the world, access now depends on a token that only this cluster can sign and that expires within an hour.

---

## 7. Common Myths

**✅ Pros**

- Reality: OpenShift RBAC and cloud IAM are separate; cluster admin does not grant any cloud rights.
- Reality: a role ARN on its own is not a secret, because it cannot be used without a valid signed token.
- Reality: manual mode with short lived tokens is the recommended production setup on all three clouds.
- Reality: each app should get its own role, so one compromised pod cannot touch other data.

**❌ Cons**

- Myth: if you are cluster admin you can do anything in the AWS account.
- Myth: leaking a role ARN is as bad as leaking an access key.
- Myth: manual mode is an old fallback for when automation fails.
- Myth: one shared role for the whole cluster is simpler and just as safe.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Static access keys in Secrets | A leak works from anywhere until someone rotates it | Use service account roles with STS or Workload ID |
| Trust policy without a sub condition | Any service account in the cluster can assume the role | Pin the role to one namespace and service account |
| Attaching AmazonS3FullAccess | The pod can read and delete every bucket | Write a policy for the one bucket and actions needed |
| Deleting the OIDC bucket or provider | Every operator loses cloud access and the cluster degrades | Treat issuer resources as part of the cluster |
| Forgetting to restart pods | Old pods never get the projected token | Roll the Deployment after adding the annotation |

---

## 9. Interview Questions on This Topic

Cloud IAM questions are common in interviews for platform and SRE roles on ROSA or ARO teams, because a wrong answer here usually means a security incident later.

| Question | What a strong answer includes |
|---|---|
| What does the Cloud Credential Operator do? | Turns CredentialsRequests into cloud credentials; mint, passthrough and manual modes |
| Why use STS instead of access keys? | Temporary credentials, nothing to leak or rotate, trust tied to the cluster issuer |
| How does a pod get an IAM role on ROSA? | Annotated service account, projected token, AssumeRoleWithWebIdentity, trust policy sub condition |
| RBAC versus cloud IAM? | RBAC is inside the cluster; IAM is in the cloud account; they are granted separately |
| What does ccoctl create? | OIDC issuer keys and bucket, the identity provider, and one role per component |

#### A weak answer and a strong one

> We give the pod an access key in a Secret and rotate it every 90 days so it stays safe.

> I avoid stored keys. On ROSA the cluster has its own OIDC issuer registered in IAM. I create a role whose trust policy allows only system:serviceaccount:billing:invoice-api, annotate that service account with the role ARN, and the pod swaps its projected token for one hour credentials through STS. I then check get-caller-identity shows assumed-role. Operators get the same model through ccoctl or the rosa CLI.

The strong answer names the exact mechanism, shows the trust condition and ends with how the candidate verifies it. Interviewers value that verification step.

---

## 10. Try This Today

You can practise the core idea for free without an OpenShift cluster.

- **Create a trust policy:** in an AWS free tier account, create an IAM role whose trusted entity is a web identity, and read the JSON the console generates.
- **Compare with an access key:** create an IAM user without console access, note how its key never expires, then delete the user.
- **Read a CredentialsRequest:** if you have any OpenShift cluster, including OpenShift Local, run `oc get credentialsrequests -A` and open one with `-o yaml` to see the permissions an operator asks for.
- **Write it down:** for one app you know, list the exact cloud actions it needs and draft a policy that allows only those.

---

## 11. Key Takeaways

- Cloud IAM controls what the cluster can do in your cloud account; OpenShift RBAC controls what people can do inside the cluster.
- Operators ask for cloud access through CredentialsRequests, and the Cloud Credential Operator fulfils them in mint, passthrough or manual mode.
- Manual mode with short lived tokens (AWS STS, Microsoft Entra Workload ID, Google Workload Identity Federation) keeps permanent keys out of the cluster.
- A pod gets its own role through an annotated service account and a trust policy pinned to that exact service account.
- assumed-role in get-caller-identity is the quick proof that no static key is in use.
- Next up is **Cloud integrations**, which shows how OpenShift plugs into cloud storage, DNS, logging, secrets and managed services once these identities are in place.
