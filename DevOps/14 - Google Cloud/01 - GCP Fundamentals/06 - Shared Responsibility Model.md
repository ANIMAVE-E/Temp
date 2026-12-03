# Shared Responsibility Model

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-shared-responsibility-model

Samar was the only DevOps engineer at an edtech startup in Pune with about 1.8 lakh students preparing for state board exams. Everything ran on Google Cloud: an exam API on Compute Engine, a few services on Cloud Run and a Cloud Storage bucket called `vidyapath-uploads` holding scanned answer sheets and ID cards. One Monday morning an email arrived from a security researcher. Around 46,000 files, roughly 12 GB, could be downloaded by anyone on the internet who guessed the URL pattern.

The founder's first reaction in the meeting room was: "We pay Google to keep this secure. How did Google let this happen?" Samar dug in and found the truth within ten minutes. Eight months earlier a developer had granted `allUsers` read access on the bucket so that thumbnails would load faster in the app. Google had not failed at anything. The same audit also found the exam API VM running Ubuntu with 140 pending security updates, because everyone assumed "Google manages the servers". Both problems sat on the company's side of a line that nobody on the team had ever drawn. This topic draws it.

![Map of this topic. At the top is the Shared Responsibility Model. Below it are six parts: the split, security of the cloud versus security in the cloud. Line per service, for VMs, GKE and Cloud Run. Shared fate, Google's secure defaults. Checking your side with gcloud and org policies. Samar's bucket leak, fixed the right way. And interview questions, what they really ask.](../images/gcp-shared-responsibility-model/1796034249506-28030097.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Shared Responsibility Model Actually Is

> 💡 **In one line**
> 
> The shared responsibility model says that Google secures the cloud itself, meaning data centres, hardware, the hypervisor and the global network, while you secure everything you put into the cloud and how you configure it, meaning your data, identities, access settings and, depending on the service, your operating system and code.

People often say it as "Google handles security *of* the cloud, you handle security *in* the cloud". That short version is a good start, but the exact line is not fixed. It moves up or down depending on which service you use. On a raw VM you own a lot. On a fully managed service you own much less. One thing never moves: **your data and who can access it are always your responsibility**.

This matters because most cloud security incidents are not caused by the provider being hacked. They come from customer side settings: a public bucket, an over powered service account, a leaked key, an unpatched VM, a firewall rule open to `0.0.0.0/0`. Knowing the model tells you exactly where to look first.

---

## 2. Where the Line Sits for Each Service

Here is how the split looks across services you will actually use on Google Cloud. Read each column top to bottom.

| Layer | Compute Engine (IaaS) | GKE Standard | GKE Autopilot and Cloud Run | Google Workspace (SaaS) |
|---|---|---|---|---|
| Data centres, hardware, network | Google | Google | Google | Google |
| Hypervisor and host OS | Google | Google | Google | Google |
| Guest OS and node patching | You | Shared: Google ships node images, you control upgrades unless auto upgrade is on | Google | Google |
| Container image and dependencies | You | You | You | Not applicable |
| Application code | You | You | You | Google |
| Network rules, IAM, data | You | You | You | You (users, sharing, admin settings) |

![A stack of responsibility layers from top to bottom. At the top, in black, your data and IAM, which is always your job. Then app code and container image, yours on VMs, GKE and Cloud Run. Then guest OS and patches, highlighted in yellow, yours on Compute Engine only. Then the hypervisor and network, always Google. At the bottom, data centres and hardware, always Google.](../images/gcp-shared-responsibility-model/1796034251384-152840824.png)

*The more managed the service, the more of the middle layers move to Google. The top layer never moves.*

Notice the middle rows. On Compute Engine, the guest operating system is fully yours, including patches, SSH keys, installed packages and the local firewall. Samar's exam API VM fell exactly here. On Cloud Run, Google runs and patches the machines underneath, but the container image is still yours, so an old vulnerable library baked into the image is still your problem.

---

## 3. What Google Always Owns

Whatever service you choose, Google is responsible for the foundation. This part you cannot configure, and you do not need to.

- **Physical security:** guarded data centre buildings, access controls and secure disposal of old disks.
- **Hardware:** custom servers and the Titan security chip that helps verify machines boot trusted firmware.
- **Hypervisor and host:** the virtualisation layer that keeps one customer's VM isolated from another's.
- **Global network:** Google's private backbone between regions, plus protection against large network level attacks on Google's front ends.
- **Encryption at rest by default:** data stored in Google Cloud is encrypted at rest with Google managed keys without you turning anything on.

Google proves its side through independent audits and certifications such as ISO 27001 and SOC 2 reports, which your compliance team can download from the Compliance Reports Manager. You prove your side yourself.

---

## 4. What You Always Own

These belong to you on every service, from a raw VM to Gmail.

- **Identity and access:** who has which IAM role, service account keys, and whether `allUsers` or `allAuthenticatedUsers` appears anywhere.
- **Data:** what you store, its classification, retention and backups. Google keeps it durable; deciding who may read it is your call.
- **Configuration:** VPC firewall rules, public IPs, bucket settings, Cloud SQL authorised networks.
- **Keys you choose to manage:** if you use customer managed keys in Cloud KMS, rotating and protecting them is on you.
- **Logging choices:** Admin Activity audit logs are always on, but Data Access audit logs for most services, including Cloud Storage, are off until you enable them.

> **Note**
> 
> Samar could not tell the founder who had downloaded the leaked files, because Data Access audit logs for Cloud Storage had never been turned on. That gap was also on the customer side of the line.

---

## 5. Shared Fate: Google's Newer Framing

Google also talks about **shared fate**. The idea is that the provider should not just draw a line and walk away. It should help customers succeed on their side too. In practice that shows up as:

- **Secure by default organisation policies:** organisations created since 2024 start with guardrails such as blocking service account key creation and enforcing uniform bucket level access.
- **Blueprints:** the enterprise foundations blueprint gives a tested Terraform starting point for folders, networks and logging.
- **Built in findings:** Security Command Center flags public buckets, open firewall rules and risky IAM grants.
- **Recommendations:** the IAM recommender suggests removing roles that a principal has not used.

Shared fate does not remove your responsibilities. It gives you better tools to meet them. If you ignore a Security Command Center finding about a public bucket, the leak is still yours.

---

## 6. Checking Your Side With gcloud

Here is the hands on part: the commands Samar used to find, fix and lock down the problem. They run in Cloud Shell or any machine with the Google Cloud CLI installed.

#### Who can read this bucket?

```bash
gcloud storage buckets get-iam-policy gs://vidyapath-uploads
```

*Prints the bucket's IAM policy. Look for allUsers or allAuthenticatedUsers.*

```plaintext
bindings:
- members:
  - projectEditor:vidyapath-prod
  - projectOwner:vidyapath-prod
  role: roles/storage.legacyBucketOwner
- members:
  - projectViewer:vidyapath-prod
  role: roles/storage.legacyBucketReader
- members:
  - allUsers
  role: roles/storage.objectViewer
etag: CAU=
```

The last binding is the leak: `allUsers` with `roles/storage.objectViewer` means anyone on the internet can read every object.

#### Contain it and block it from coming back

```bash
gcloud storage buckets remove-iam-policy-binding gs://vidyapath-uploads \
  --member=allUsers --role=roles/storage.objectViewer

gcloud storage buckets update gs://vidyapath-uploads \
  --public-access-prevention --uniform-bucket-level-access

gcloud storage buckets describe gs://vidyapath-uploads \
  --format="default(public_access_prevention,uniform_bucket_level_access)"
```

*Remove the public binding, then enforce public access prevention and uniform bucket level access, then confirm.*

```plaintext
public_access_prevention: enforced
uniform_bucket_level_access: true
```

With public access prevention enforced, even a future `allUsers` grant cannot make objects public. Uniform bucket level access turns off per object ACLs, so IAM is the only place access is decided.

#### Make it a rule for the whole organisation

```yaml
name: organizations/123456789012/policies/storage.publicAccessPrevention
spec:
  rules:
    - enforce: true
```

*public-access-policy.yaml, applied with gcloud org-policies set-policy public-access-policy.yaml*

#### A quick audit script for every bucket

```bash
#!/usr/bin/env bash
set -euo pipefail

for bucket in $(gcloud storage buckets list --format="value(name)"); do
  if gcloud storage buckets get-iam-policy "gs://${bucket}" --format=json \
    | grep -qE '"(allUsers|allAuthenticatedUsers)"'; then
    echo "PUBLIC  gs://${bucket}"
  else
    echo "ok      gs://${bucket}"
  fi
done
```

*find-public-buckets.sh lists every bucket in the current project and marks the public ones.*

```plaintext
ok      gs://vidyapath-backups
PUBLIC  gs://vidyapath-marketing-site
ok      gs://vidyapath-uploads
```

The marketing site bucket is meant to be public, so Samar documented it as an exception. That is the point: public should be a decision someone wrote down, not an accident.

#### Patch the VM side of the line

```bash
gcloud compute os-config patch-jobs execute \
  --instance-filter-group-labels=env=prod \
  --reboot-config=default \
  --display-name="monthly-prod-patch"
```

*Runs a VM Manager patch job on every VM labelled env=prod. VM Manager and the OS Config agent must be enabled first.*

---

## 7. Samar's Incident, Replayed Properly

![Incident flow in two rows. First row: a report arrives that a bucket is public. Then the key question, highlighted in yellow: which layer? The answer is our own IAM. Then contain by dropping the allUsers binding. Second row: add a guardrail that blocks public access, highlighted in yellow. Then the final outcome in black: never again, through an org policy and audit logs.](../images/gcp-shared-responsibility-model/1796034252307-685556359.png)

*Find the layer first. That tells you who fixes it and what guardrail stops it returning.*

1. **Confirm the report:** run `get-iam-policy` and see the `allUsers` binding.
2. **Contain in minutes:** remove the binding and enforce public access prevention on the bucket.
3. **Serve thumbnails safely:** the app now issues signed URLs that expire after 15 minutes instead of relying on public objects.
4. **Set the org guardrail:** apply the `storage.publicAccessPrevention` org policy so no project can repeat it.
5. **Turn on visibility:** enable Data Access audit logs for Cloud Storage on buckets holding personal data.
6. **Close the VM gap:** schedule a monthly VM Manager patch deployment and move the stateless parts of the API to Cloud Run.
7. **Write the line down:** a one page table listing each service, who owns each layer and which team member covers it.

> 💡 **What changed**
> 
> Google did not change anything. Samar's team stopped treating "we are on Google Cloud" as a security plan. Every layer above the hypervisor got a named owner, and every risky setting got a guardrail instead of a reminder.

---

## 8. Common Myths

**✅ Pros**

- Reality: Google secures the infrastructure; access settings and data are always yours.
- Reality: on Compute Engine you patch the guest OS, or you set up VM Manager to do it.
- Reality: managed services shrink your share but never remove IAM and data.
- Reality: Google's certifications cover its layers; your auditor still checks your configuration.

**❌ Cons**

- Myth: once you move to the cloud, security is the provider's job.
- Myth: Google automatically patches every VM you create.
- Myth: serverless means nothing is left for you to secure.
- Myth: a Google ISO 27001 certificate makes your app compliant.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting allUsers to fix a loading issue | Every object becomes readable by anyone | Use signed URLs and enforce public access prevention |
| Assuming Google patches VMs | Known vulnerabilities sit open for months | Use VM Manager patch deployments or move to managed services |
| Leaving Data Access logs off | After a leak you cannot say who read what | Enable them for buckets and databases with personal data |
| Downloading service account keys | A leaked JSON key gives long lived access | Use attached service accounts or Workload Identity Federation |
| No named owner per layer | Everyone assumes someone else handles it | Write a table of layer, owner and control for each service |

---

## 10. Interview Questions on This Topic

This comes up early in cloud and DevSecOps interviews, often followed by a scenario.

| Question | What a strong answer includes |
|---|---|
| Explain the shared responsibility model. | Security of the cloud versus in the cloud, and that the line moves with the service model |
| Who patches the OS on Compute Engine? On Cloud Run? | You on Compute Engine; Google on Cloud Run, while the container image stays yours |
| A bucket was found public. Whose fault? | Customer configuration, plus how to contain it and stop it with an org policy |
| What is shared fate? | Google's approach of secure defaults, blueprints and findings that help customers on their side |
| What never moves to the provider? | Data, identities and access decisions |

#### A weak answer and a strong one

> Google takes care of security in the cloud, so we mostly focus on writing our application.

> Google secures the infrastructure: buildings, hardware, hypervisor and network. We secure what we put on it, and the line moves with the service. On Compute Engine we patch the OS; on Cloud Run Google does, but our container image and IAM are still ours. When I found a public bucket at work, I removed the allUsers binding, enforced public access prevention and added an org policy so it could not happen again.

The strong answer gets the direction of the model right, shows that the line moves, and ends with a real fix that includes a guardrail, not just a cleanup.

---

## 11. Try This Today

This takes about 20 minutes and stays inside the Cloud Storage free tier if you use a small bucket in `us-central1`, `us-east1` or `us-west1`.

- **Create a lab bucket:** in Cloud Shell run `gcloud storage buckets create gs://YOUR-NAME-srm-lab --location=us-central1`.
- **Make it public on purpose:** add the `allUsers` objectViewer binding and confirm it with `get-iam-policy`.
- **Fix it properly:** remove the binding, run the update with `--public-access-prevention`, then try to add `allUsers` again and read the error.
- **Draw your line:** pick three services your team uses and fill in a table of layer, owner and control for each.
- **Clean up:** delete the bucket with `gcloud storage rm --recursive gs://YOUR-NAME-srm-lab`.

---

## 12. Key Takeaways

- Google secures the cloud itself; you secure what you put in it and how you configure it.
- The line moves with the service: you patch the OS on Compute Engine, Google does on Cloud Run and Autopilot.
- Data, IAM and access decisions are always yours, on every service.
- Shared fate gives you secure defaults, blueprints and findings, but you still have to act on them.
- Fix incidents at the right layer and add a guardrail such as an org policy so they cannot return.
- Next up is **GCP Global Infrastructure**, which shows how Google's regions, zones, network edge and private backbone fit together and why that shapes every design you build.
