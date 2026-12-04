# Secret Management

*AI Engineer › LangGraph › Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/secret-management

API Keys the previous topic protected the LLM provider's key with a plain environment variable. That is fine for a small project but it has real limits. There is no access log no automatic rotation and no central place to see every secret a service uses. Secret Management covers dedicated tooling that fills exactly those gaps.

A production LangGraph deployment usually holds several secrets at once. The provider API key from the previous topic Module 22's database credentials and Module 23's token signing key all benefit from one central store with an audit trail.

![A Secret Manager centralized storage for every secret beyond plain environment variables](../images/secret-management/1786094253795-389151814.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A growing team had collected a dozen secrets from the previous topic's provider key to Module 22's database credentials. They were scattered across several .env files with no record of who could read which one or when each was last rotated. Moving everything to AWS Secrets Manager gave them one place to view rotate and audit every secret. The first audit found an old unused key that had never been revoked.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Secrets scattered across many .env files give no central view no access audit and no automatic rotation. The problem grows with every new teammate and every new secret.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A dedicated secret manager gives central storage access auditing and rotation for every secret a service uses. It fills the gaps in the previous topic's plain environment variable approach.

---

## 2. Core Concepts

### 2.1 A single source of truth for every secret

Instead of the previous topic's scattered environment variables every secret lives in one central manager. That includes the provider API key Module 22's database credentials and Module 23's signing key. Each secret has a name and versions so you can see when it last changed and roll back if a new value breaks something.

### 2.2 Fetching secrets at startup not from a file

The service fetches its secrets from the manager when it starts. It proves who it is with its own cloud identity such as an IAM role on AWS or a managed identity on Azure. No password is needed to get the passwords and no secret file is copied onto the server.

### 2.3 Access logging and auditing

A secret manager records which identity read which secret and when. On AWS every GetSecretValue call appears in CloudTrail. After a suspected leak you can see exactly which service or person touched the affected secret. Plain environment variables never gave you that.

### 2.4 Automatic rotation

Secret managers can rotate some credentials on a schedule. AWS Secrets Manager has managed rotation for database credentials such as RDS PostgreSQL so a password like Module 22's can change every 30 days with no human involved. A third party key such as an OpenAI or Anthropic key cannot be rotated by AWS on its own. You either write a rotation function that calls the provider or rotate it by hand on a schedule and store the new value as a new version.

| Approach | Best Fit |
|---|---|
| Environment variables from the previous topic | A small project or early development |
| Platform secrets on Cloud Run Container Apps Fly.io Railway or Render | A single service on one platform |
| Dedicated secret manager this topic | A growing team that needs auditing and rotation across services |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adopting a secret manager**
> 
> - Store every secret including the provider key from the previous topic in the secret manager rather than in a .env file.
> - Give the service an identity that may read only the secrets it needs.
> - Fetch secrets at startup with that identity and cache them in memory.
> - Turn on rotation where it is supported and review the access logs on a schedule.

![A service starting fetching secrets from the manager with logged access so no secret ever sits in a config file](../images/secret-management/1786094255987-983175584.png)

---

## 4. Architecture & System Design

### 4.1 One managed store behind every service

Every service in a deployment fetches its secrets from the same central manager. That covers the API service from Module 23 and any background worker. The platforms from Module 24 sit in between. Cloud Run can mount Secret Manager values with --set-secrets and Azure Container Apps can reference Key Vault. Fly.io has fly secrets. These features still deliver the value as an environment variable but the source of truth stays in one audited place.

---

## 5. Examples

### 5.1 A simple example

Storing the provider key from the previous topic and the database URL in AWS Secrets Manager as one JSON secret and then fetching it at startup.

```bash
aws secretsmanager create-secret \
  --name langgraph-prod-secrets \
  --region ap-south-1 \
  --secret-string "{\"OPENAI_API_KEY\": \"$OPENAI_API_KEY\", \"DATABASE_URL\": \"$DATABASE_URL\"}"
```

### 5.2 A slightly bigger example

Fetching the same secret through the AWS caching library. It keeps the value in memory and refreshes it after a while so a rotated secret is picked up without a restart and without a network call on every request.

```python
import json

import botocore.session
from aws_secretsmanager_caching import SecretCache, SecretCacheConfig

client = botocore.session.get_session().create_client(
    "secretsmanager", region_name="ap-south-1"
)
cache = SecretCache(config=SecretCacheConfig(), client=client)

secrets = json.loads(cache.get_secret_string("langgraph-prod-secrets"))
openai_api_key = secrets["OPENAI_API_KEY"]
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common setup in larger companies looks like this. Every secret a LangGraph deployment uses lives in HashiCorp Vault. That includes the provider API key Module 22's PostgreSQL credentials and Module 23's JWT signing key. The security team gets one place to audit access. Vault can also issue short lived database credentials on demand so a leaked password stops working within hours.

---

## 6. Code Implementation

Fetching a secret from AWS Secrets Manager at service startup in place of the previous topic's plain environment variable.

```python
import json

import boto3


def get_secret(secret_name: str) -> dict:
    client = boto3.client("secretsmanager", region_name="ap-south-1")
    response = client.get_secret_value(SecretId=secret_name)
    return json.loads(response["SecretString"])


secrets = get_secret("langgraph-prod-secrets")
openai_api_key = secrets["OPENAI_API_KEY"]
database_url = secrets["DATABASE_URL"]
```

---

## 7. Libraries & Ecosystem

- AWS Secrets Manager Azure Key Vault and GCP Secret Manager which are the managed options from the cloud providers in Module 24.
- HashiCorp Vault a widely used cloud agnostic secret manager. OpenBao is an open source fork created after Vault moved to the Business Source License.
- boto3 from Module 22's Cloud Storage topic which also talks to AWS Secrets Manager.
- aws-secretsmanager-caching for in memory caching with automatic refresh.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps every secret in one auditable place which fixes the scattered .env files from this topic's real-life example.
- Access logs surface forgotten or misused credentials before they cause a real problem.
- Rotation removes the manual error prone job of updating a credential everywhere it is used.

### 8.2 Limitations

- Adds a new dependency and a small startup delay compared with local environment variables. If the manager is unreachable the service cannot start.
- Identity and access permissions must be set up correctly which is real configuration work.
- It costs money. AWS Secrets Manager charges about 0.40 US dollars per secret per month plus a small fee per 10,000 API calls so storing related values as one JSON secret keeps the bill low.

### 8.3 Alternatives to consider

For a small project or early prototype the previous topic's environment variables are still a reasonable start. The platform secret features from Module 24 are a good middle step. Move to a dedicated manager once the team and its secrets grow.

---

## 9. Best Practices

- Move to a dedicated secret manager once a team has more than a handful of secrets which is the trigger in this topic's real-life example.
- Give each service permission to read only its own secrets.
- Cache secrets in memory with a refresh interval rather than calling the manager on every request.
- Review access logs on a schedule to catch unused or forgotten credentials.

---

## 10. Real Company Usage

Production teams running a LangGraph deployment at any real scale usually adopt a dedicated secret manager to centralise and audit the provider key database credentials and signing keys across their services.

Companies choose between a cloud native option like AWS Secrets Manager and a cloud agnostic one like HashiCorp Vault based on whether they are committed to a single cloud provider from Module 24.

Reviewing secret access logs on a routine schedule is standard security hygiene rather than an occasional afterthought.

---

## 11. Hands-on Project

Here is a complete example. First an IAM policy that lets the service read only its own secret. Secrets Manager adds six random characters to every secret ARN so the policy ends with a wildcard.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:langgraph-prod-secrets-*"
    }
  ]
}
```

Next the Python code. It fetches the secret once and caches it with lru_cache so later calls reuse the value.

```python
import json
from functools import lru_cache

import boto3
from langchain_openai import ChatOpenAI


@lru_cache(maxsize=1)
def load_secrets(secret_name: str = "langgraph-prod-secrets") -> dict:
    client = boto3.client("secretsmanager", region_name="ap-south-1")
    response = client.get_secret_value(SecretId=secret_name)
    return json.loads(response["SecretString"])


def build_model() -> ChatOpenAI:
    secrets = load_secrets()
    return ChatOpenAI(model="gpt-5-mini", api_key=secrets["OPENAI_API_KEY"])


if __name__ == "__main__":
    model = build_model()
    print("Model initialised using a secret fetched from the secret manager")
```

Run this on a machine whose IAM role carries the policy above. It prints Model initialised using a secret fetched from the secret manager and the key never appears in a local .env file. Open CloudTrail afterwards and you will find a GetSecretValue event for langgraph-prod-secrets with the role that made the call. That audit trail is what this topic adds over the previous topic's plain environment variables.

---

## 12. Production Tips & Debugging

- Scope IAM permissions to the specific secret ARN not to every secret in the account.
- Cache fetched secrets in memory for the service's lifetime or with a refresh interval to avoid a network call on every request.
- Use CloudTrail to see which identity read an affected secret after a suspected leak.
- After rotating a secret confirm every service picked up the new version before revoking the old one.

> **Common mistake**
> 
> Granting a service broad access to every secret in the manager for convenience. A single compromised service can then read every secret the team has ever stored and not just its own.

---

## 13. Summary

A dedicated secret manager gives central storage access auditing and rotation for every secret a service uses. It fills the gaps in the previous topic's plain environment variable approach.

- Every secret including the provider key Module 22's database credentials and Module 23's signing key lives in one auditable place.
- Access logs and rotation reduce the risk of a forgotten or long lived compromised credential.
- The next topic Authentication returns to verifying user identity and builds on secrets stored with this topic's practices.

