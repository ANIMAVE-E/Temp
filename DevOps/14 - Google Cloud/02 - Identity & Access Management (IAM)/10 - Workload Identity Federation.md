# Workload Identity Federation

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-workload-identity-federation

Imagine a pipeline running inside GitHub Actions that needs to deploy a container to GCP every time someone merges a pull request. The old way was downloading a service account key file and pasting it into a GitHub secret which meant a long lived credential sitting outside GCP forever.

Workload Identity Federation removes that key file completely. GitHub Actions proves its own identity directly to GCP and GCP exchanges that proof for a short lived token without any key ever being created or stored anywhere.

This topic covers how workload identity federation lets an external system authenticate to GCP safely without a single downloadable credential ever existing.

![An external workload trades its own identity token for temporary access to GCP without ever holding a key](../images/gcp-workload-identity-federation/1786797597351-498260618.png)

*An external workload trades its own identity token for temporary access to GCP without ever holding a key*

---

## 1. Core Concepts

A few core ideas explain how an outside system can be trusted by GCP without ever holding a GCP credential of its own.

### 1.1 What a workload identity pool is

A workload identity pool is a container that groups external identities together so GCP can apply one consistent trust configuration to all of them at once.

### 1.2 What a workload identity provider is

A provider sits inside a pool and defines exactly which external identity system GCP should trust such as GitHub Actions AWS or a corporate identity provider along with how to read that system's tokens.

### 1.3 The token exchange at the center of it all

The external workload presents its own token issued by its own identity system and GCP's security token service exchanges it for a short lived GCP access token after verifying the token is valid.

### 1.4 Why impersonation is still part of the picture

The exchanged token does not grant permissions directly. Instead it grants permission to impersonate a specific service account which is the entity that really holds the IAM roles being used.

### 1.5 Why no key file is ever created

Because trust is based on verifying a token from an already trusted external system there is nothing to download or store since the whole flow happens through live verification at request time.

### 1.6 Attribute mapping between identity systems

A provider config maps fields from the external token such as a repository name or a subject claim into attributes GCP can use inside IAM conditions for fine grained trust decisions.

### 1.7 The types of providers GCP supports

GCP supports OIDC based providers for systems like GitHub Actions and generic identity providers as well as a dedicated AWS provider type built specifically around how AWS issues its own signed identity information.

### 1.8 Principal versus principal set in IAM bindings

A binding can target one exact external identity as a single principal or an entire matching group of identities as a principal set depending on how precisely trust needs to be scoped.

### 1.9 Granting direct access without impersonation

A newer mode lets an external identity be granted IAM roles directly on a resource skipping service account impersonation entirely for teams that prefer that simpler direct model.

| Term | Role |
|---|---|
| Workload Identity Pool | Groups external identities under one trust boundary |
| Workload Identity Provider | Defines which external system and how to verify its tokens |
| Service Account | Holds the actual IAM roles being used through impersonation |

---

## 2. How It Works

Setting up workload identity federation for a new external system follows a repeatable sequence.

> 💡 **Connecting an external workload to GCP**
> 
> Create a workload identity pool to hold the new trust relationship.Create a provider inside the pool describing the external identity system.Define attribute mappings and conditions restricting exactly which external identities are trusted.Grant the mapped external identity permission to impersonate a specific service account.Configure the external system to request a GCP token using its own native token instead of a key file.

### 2.1 Why the attribute condition step really matters

Skipping the condition step would let any identity from the external provider impersonate the service account so the condition is what narrows trust down to the exact workload that should be allowed.

### 2.2 How long an exchanged token stays valid

The GCP token returned from the exchange is short lived typically lasting under an hour so a compromised token becomes worthless again on its own after a short window passes.

---

## 3. Architecture

A typical workload identity federation setup connecting a CI pipeline to GCP looks like a short chain of trust.

![A CI pipeline run trades its own short lived token for permission to impersonate a deploy service account](../images/gcp-workload-identity-federation/1786797597779-176350942.png)

*A CI pipeline run trades its own short lived token for permission to impersonate a deploy service account*

### 3.1 Separate pools for separate trust boundaries

A company running pipelines across several external systems typically creates a separate pool for each one keeping the trust boundaries cleanly isolated from each other.

### 3.2 Keeping the target service account narrowly scoped

The service account being impersonated should only hold the roles that specific pipeline truly needs rather than a broad role reused across every external integration.

### 3.3 Scoping trust down to a single branch or environment

An attribute condition can restrict trust to only pipeline runs coming from a specific branch such as main which stops a pull request from an untrusted fork from ever gaining deploy access.

### 3.4 How an AWS workload federates into GCP

An AWS based service uses its own AWS IAM role credentials to sign a request that the workload identity pool verifies against AWS directly letting the service reach GCP without ever holding a separate GCP credential.

### 3.5 A common multi cloud architecture pattern

Companies running workloads split across AWS and GCP often use federation as the bridge letting a single AWS hosted service call GCP APIs directly without maintaining a second set of stored credentials.

### 3.6 Federating identities from an external Kubernetes cluster

A Kubernetes cluster running outside GCP can federate its own service account tokens the same way letting a workload running on any cluster reach GCP without a key file baked into a container image.

---

## 4. Key Features

- No downloadable key file ever needs to exist for the integration
- Trust is scoped precisely using attribute conditions on the external token
- Access is always short lived rather than a standing credential
- Works across many external identity systems including AWS GitHub and generic OIDC providers

### 4.1 Revoking trust takes effect immediately

Removing or narrowing a provider's configuration takes effect on the very next token exchange attempt since there is no outstanding key anywhere that would keep working after trust is removed.

### 4.2 Every exchange leaves a clear audit trail

Each token exchange and each impersonation call shows up in audit logs tied to the specific external identity that made it giving a much clearer trail than a shared key file ever could provide.

---

## 5. Hands-on / CLI

Setting up workload identity federation from the CLI involves a short sequence of creation commands.

### 5.1 Creating a workload identity pool

```bash
# Creates a new pool to hold the external trust relationship
gcloud iam workload-identity-pools create github-pool \
  --location=global \
  --display-name=GitHub Actions Pool
```

### 5.2 Creating a provider for GitHub Actions

```bash
# Adds a provider trusting GitHub Actions issued tokens
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location=global \
  --workload-identity-pool=github-pool \
  --issuer-uri=https://token.actions.githubusercontent.com \
  --attribute-mapping=google.subject=assertion.sub
```

### 5.3 Allowing the provider to impersonate a service account

```bash
# Grants the mapped external identity permission to impersonate the deploy service account
gcloud iam service-accounts add-iam-policy-binding \
  deploy-sa@my-project-id.iam.gserviceaccount.com \
  --role=roles/iam.workloadIdentityUser \
  --member=principalSet://iam.googleapis.com/projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/attribute.repository/my-org/my-repo
```

### 5.4 Inspecting an existing pool configuration

```bash
# Shows the full configuration of an existing pool
gcloud iam workload-identity-pools describe github-pool \
  --location=global
```

### 5.5 Listing every provider inside a pool

```bash
# Lists all providers configured under a given pool
gcloud iam workload-identity-pools providers list \
  --location=global \
  --workload-identity-pool=github-pool
```

### 5.6 Disabling a provider that should no longer be trusted

```bash
# Disables a provider without deleting its configuration entirely
gcloud iam workload-identity-pools providers update-oidc github-provider \
  --location=global \
  --workload-identity-pool=github-pool \
  --disabled
```

---

## 6. IAM & Security

Workload identity federation is considered one of the strongest security improvements available for connecting external systems to GCP.

### 6.1 Removing the single biggest source of credential leaks

Downloaded service account key files sitting in CI secrets or repositories have historically been one of the most common ways a GCP environment gets compromised so removing the key entirely removes that whole class of leak.

### 6.2 Writing attribute conditions narrowly

A condition written too broadly such as trusting an entire GitHub organization instead of one specific repository defeats much of the security benefit the whole feature was meant to provide.

- Scope every provider condition down to the exact repository or workload it should trust
- Grant the impersonated service account only the roles that pipeline truly needs

### 6.3 Auditing which external identities have access

Periodically reviewing every IAM binding that grants workloadIdentityUser catches a stale binding left over from a pipeline or repository that no longer exists.

### 6.4 Combining federation with VPC Service Controls

A security conscious setup can pair federation with VPC Service Controls so an impersonated service account still cannot move data outside an approved network boundary even with valid access.

### 6.5 Why GCP verifies the issuer strictly

GCP checks the token's issuer against the exact configured value rejecting anything that does not match precisely which prevents a lookalike identity provider from ever being mistaken for the real one.

---

## 7. Networking

The token exchange itself happens over a public GCP endpoint so no special networking setup is required for most external systems to use this feature.

### 7.1 Why no VPN or private connection is needed

Because trust is proven cryptographically through the token rather than through network location an external system anywhere on the internet can safely federate without any private networking setup.

### 7.2 Optionally routing the exchange through private connectivity

A company with strict network policies can still route the token exchange through private connectivity options if keeping all GCP API traffic off the public internet is a hard requirement.

---

## 8. Scaling & Availability

Workload identity federation scales naturally as a company connects more and more external systems to GCP over time.

### 8.1 One pool can hold many providers

A single pool can hold providers for several different external systems letting a company centralize related trust relationships without creating a brand new pool for every integration.

### 8.2 No central bottleneck issuing tokens

Because the token service is a managed GCP endpoint rather than infrastructure a team runs itself scaling to many simultaneous pipeline runs needs no capacity planning on the team's side at all.

---

## 9. Pricing & Cost Optimization

Workload identity federation itself carries no direct cost which makes it strictly better than the operational cost of managing rotating key files.

### 9.1 The hidden cost this feature removes

Manually rotating service account keys on a schedule across many pipelines consumes real engineering time every quarter so removing keys entirely removes that recurring maintenance cost completely.

### 9.2 The cost avoided when there is no key to leak

A leaked service account key can trigger a costly incident response process involving key rotation and access review across every system so removing the key removes that entire risk category too.

### 9.3 No per integration fee for federation itself

GCP does not charge extra for setting up a pool or a provider so a team can federate as many external systems as it needs without that decision ever showing up as a separate line item on the bill.

---

## 10. Monitoring & Troubleshooting

A failed federation attempt usually comes down to a mismatch between the external token and the configured attribute condition.

### 10.1 Debugging a failed token exchange

Checking the exact attribute values inside the external token against the condition configured on the provider is the fastest way to find why a specific workload is being rejected.

- Confirm the external token's issuer matches the provider's configured issuer exactly
- Check the attribute condition is not accidentally excluding the workload trying to authenticate

> **Common beginner mistake**
> 
> Forgetting to grant the workloadIdentityUser role on the target service account after creating the pool and provider is a common early mistake that leaves the whole setup non functional.

### 10.2 Reading federation activity in audit logs

Every successful and failed token exchange is recorded in audit logs along with the mapped external identity making it straightforward to trace exactly which workload attempted access and when.

---

## 11. Real-World Use Cases

Companies running CI pipelines on GitHub Actions commonly use workload identity federation to deploy directly to GCP without ever storing a service account key inside GitHub secrets.

Enterprises running workloads on AWS alongside GCP frequently federate AWS IAM roles into GCP letting an AWS based service securely call GCP APIs without any separate GCP credential.

Organizations with an existing corporate identity provider often federate that same provider into GCP so employees and internal services can reach GCP using identities that already exist.

Software vendors building integrations that need to reach a customer's GCP project often ask the customer to configure federation trusting the vendor's own identity instead of ever handling a customer issued key.

Startups running their entire deployment pipeline through GitHub Actions widely adopt federation early since it removes the single riskiest secret from their entire CI setup on day one.

---

## 12. Common Mistakes

A few mistakes repeat often when teams first set up workload identity federation.

- Writing an attribute condition too broadly trusting an entire organization instead of one repository
- Forgetting the impersonation role grant on the target service account after creating the pool
- Reusing one broad service account across many unrelated external integrations
- Continuing to keep old service account keys around as a fallback after federation is already working
- Writing the issuer URI slightly wrong causing every token exchange to fail silently

Workload identity federation replaces a standing downloadable credential with a live cryptographic proof checked on every single request which is a real security upgrade over anything a key file could ever offer.

Treating federation as the default connection method for every new external integration rather than an occasional special case is what keeps an organization's credential footprint small as it grows.
