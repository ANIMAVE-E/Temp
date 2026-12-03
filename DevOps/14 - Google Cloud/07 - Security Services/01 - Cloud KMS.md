# Cloud KMS

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-kms

Advik was the only DevOps engineer at a digital lending startup in Pune. The company stored PAN numbers, bank statements and salary slips for about 1.2 million borrowers in Cloud SQL and Cloud Storage. One Monday the security auditor hired by a partner bank sent a three line email: the AES key used to encrypt PAN numbers was sitting in a YAML file inside the backend repository, and 23 engineers and two former interns had read access to that repository.

The bank gave them 21 days to fix it or lose the partnership, which brought in roughly ₹4 crore of loans a month. Advik could not simply move the key to another file. The auditor wanted three things: keys that no engineer could copy, a log of every time a key was used, and a way to rotate keys without re-encrypting a 600 GB bucket overnight. That is exactly what Cloud KMS is built for, and this lesson follows Advik through the fix.

![Map of this topic. A black header node, Cloud KMS, points to six parts. What Cloud KMS is, keys Google guards for you. Envelope encryption, a DEK wrapped by a KEK. Key rings and versions, how keys are organised. CMEK on services, buckets, disks and databases. gcloud and IAM, create, encrypt and grant. And interview questions, what they really ask.](../images/gcp-cloud-kms/1796026748182-644895677.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud KMS Actually Is

> 💡 **In one line**
> 
> Cloud KMS (Key Management Service) is a managed Google Cloud service that creates, stores, rotates and uses cryptographic keys for you, so applications can encrypt, decrypt and sign data without ever holding the raw key material.

The important phrase is *without holding the key*. When Advik's app wants to encrypt something with a Cloud KMS key, it sends the data to the KMS API and gets ciphertext back. The key itself never leaves Google's key management system. Nobody can download it, not even a project Owner. What you control is **who may use the key**, and that is decided by IAM.

Google Cloud already encrypts all data at rest by default with keys Google manages. Cloud KMS is for the cases where you need more control: you want to choose the location of the key, set the rotation period, disable a key in an emergency, see every use in audit logs, or satisfy an auditor who asks "who controls the key?". Keys used this way on Google services are called **customer managed encryption keys (CMEK)**.

---

## 2. How Keys Are Organised

Cloud KMS has a small hierarchy, and the names show up in every command and every resource path.

![Cloud KMS hierarchy from top to bottom. The black project node lendwise-prod contains a location, asia-south1. The location contains a key ring called payments-ring. The key ring contains a yellow key node, customer-pii-key, which rotates every 90 days. The key has two versions: version 1 is enabled and still decrypts old data, and version 2, highlighted yellow, is the primary and encrypts new data.](../images/gcp-cloud-kms/1796026749054-972141089.png)

*A key is really a set of versions. Rotation adds a new primary version and keeps the old ones.*

- **Location:** where the key lives, such as `asia-south1` (Mumbai), `asia-south2` (Delhi), a multi region like `asia`, or `global`. A CMEK key must usually be in the same location as the resource it protects.
- **Key ring:** a named group of keys in one location, used to organise keys and grant access to all of them at once.
- **Key:** the named object you reference in code and IAM. It has a purpose, an algorithm and a protection level.
- **Key version:** the actual key material. One version is the *primary* and is used for new encryption. Older versions stay enabled so old data can still be decrypted.

> **Note**
> 
> Key rings and keys can never be deleted, only their versions can be destroyed. This is on purpose: deleting a key would make every piece of data encrypted with it unreadable forever. Name key rings carefully because the names stay with your project for good.

---

## 3. Protection Levels and Key Purposes

When you create a key you choose how the key material is protected and what the key is for.

| Protection level | Where the key lives | When to use it | Rough cost |
|---|---|---|---|
| SOFTWARE | Google's software key system | Most CMEK and app encryption | Lowest, a few cents per version a month |
| HSM (Cloud HSM) | FIPS 140-2 Level 3 certified hardware modules | PCI DSS or bank rules asking for HSM keys | Higher per version and per operation |
| EXTERNAL | A partner key manager outside Google (Cloud EKM) | Key must stay outside Google Cloud | Highest, plus the partner's licence |
| EXTERNAL_VPC | External key manager reached over a VPC | Same as above, private network path | Highest, plus the partner's licence |

The purpose decides which operations a key supports. `encryption` is symmetric encrypt and decrypt, the one you will use most. `asymmetric-signing` signs data such as release artifacts or JWTs, and the public key can be downloaded for verification. `asymmetric-encryption` lets anyone encrypt with the public key while only KMS can decrypt. `mac` creates and checks HMAC tags.

---

## 4. Creating and Using a Key with gcloud

Advik started in a fresh project. First enable the API, then create a key ring and a key with automatic rotation every 90 days.

```bash
gcloud services enable cloudkms.googleapis.com

gcloud kms keyrings create payments-ring \
  --location=asia-south1

gcloud kms keys create customer-pii-key \
  --keyring=payments-ring \
  --location=asia-south1 \
  --purpose=encryption \
  --protection-level=software \
  --rotation-period=90d \
  --next-rotation-time=2026-12-15T00:00:00Z
```

*The rotation period and next rotation time make Cloud KMS create a new primary version on schedule.*

```bash
gcloud kms keys list --keyring=payments-ring --location=asia-south1
```

```plaintext
NAME                                                                                          PURPOSE          ALGORITHM                    PROTECTION_LEVEL  LABELS  PRIMARY_ID  PRIMARY_STATE
projects/lendwise-prod/locations/asia-south1/keyRings/payments-ring/cryptoKeys/customer-pii-key  ENCRYPT_DECRYPT  GOOGLE_SYMMETRIC_ENCRYPTION  SOFTWARE                  1           ENABLED
```

The output above comes from Cloud Shell in a new project; your project name will differ. Now encrypt and decrypt a small file directly with the key.

```bash
printf '%s' 'ABCPK1234F' > pan.txt

gcloud kms encrypt \
  --key=customer-pii-key --keyring=payments-ring --location=asia-south1 \
  --plaintext-file=pan.txt --ciphertext-file=pan.enc

gcloud kms decrypt \
  --key=customer-pii-key --keyring=payments-ring --location=asia-south1 \
  --ciphertext-file=pan.enc --plaintext-file=-
```

*A plaintext file of `-` prints the decrypted result to the terminal.*

```plaintext
ABCPK1234F
```

Notice that decrypt does not need a version number. The ciphertext carries the version that encrypted it, so Cloud KMS picks the right one automatically. Direct encryption like this accepts at most 64 KiB of plaintext, which is why real data uses envelope encryption.

---

## 5. Envelope Encryption: How Big Data Gets Encrypted

You do not send a 2 GB bank statement archive to the KMS API. Instead you use two layers of keys. A **data encryption key (DEK)** encrypts the data locally. A **key encryption key (KEK)** in Cloud KMS encrypts, or *wraps*, the DEK.

![Envelope encryption in two rows. Top row from left to right: the app makes a DEK, a random 256 bit AES key. The DEK encrypts the data locally, at any size. Cloud KMS, highlighted yellow, wraps the DEK with the KEK. Bottom row: the ciphertext and the wrapped DEK are stored together. Finally, in black, the plain DEK is discarded and the KEK never leaves KMS.](../images/gcp-cloud-kms/1796026749714-774811340.png)

*Only the small DEK ever travels to Cloud KMS. The data itself is encrypted locally and fast.*

Here is the pattern Advik used in the Python service that stores PAN numbers. It uses the `google-cloud-kms` and `cryptography` libraries.

```python
import os
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from google.cloud import kms

client = kms.KeyManagementServiceClient()
key_name = client.crypto_key_path(
    "lendwise-prod", "asia-south1", "payments-ring", "customer-pii-key"
)


def encrypt_record(plaintext: bytes) -> dict:
    dek = AESGCM.generate_key(bit_length=256)
    nonce = os.urandom(12)
    ciphertext = AESGCM(dek).encrypt(nonce, plaintext, None)
    wrapped = client.encrypt(request={"name": key_name, "plaintext": dek})
    return {"ciphertext": ciphertext, "nonce": nonce, "wrapped_dek": wrapped.ciphertext}


def decrypt_record(record: dict) -> bytes:
    dek = client.decrypt(
        request={"name": key_name, "ciphertext": record["wrapped_dek"]}
    ).plaintext
    return AESGCM(dek).decrypt(record["nonce"], record["ciphertext"], None)

```

*The app calls KMS only to wrap and unwrap the 32 byte DEK. Everything else happens in memory.*

This also answers the auditor's rotation question. When the KEK rotates, old wrapped DEKs still decrypt with the old version. If a policy demands it, you only re-wrap the small DEKs, not the 600 GB of data.

---

## 6. IAM: Who May Use the Key

Cloud KMS separates managing keys from using them. That separation is the heart of what auditors want.

| Role | What it allows | Give it to |
|---|---|---|
| roles/cloudkms.admin | Create keys, change rotation, disable or destroy versions | A small security or platform group |
| roles/cloudkms.cryptoKeyEncrypterDecrypter | Encrypt and decrypt with the key | The app's service account, service agents |
| roles/cloudkms.cryptoKeyEncrypter | Encrypt only | A writer that should never read data back |
| roles/cloudkms.cryptoKeyDecrypter | Decrypt only | A batch job that only reads |
| roles/cloudkms.viewer | See keys and metadata, no crypto operations | Auditors and dashboards |

```bash
gcloud kms keys add-iam-policy-binding customer-pii-key \
  --keyring=payments-ring --location=asia-south1 \
  --member=serviceAccount:loan-api@lendwise-prod.iam.gserviceaccount.com \
  --role=roles/cloudkms.cryptoKeyEncrypterDecrypter
```

*Grant on the key itself, not on the project, so the service account can use only this one key.*

Admin Activity audit logs for Cloud KMS are always on, so key creation, IAM changes and version destruction are recorded. Every encrypt and decrypt call is a *Data Access* log, which is off by default. Advik enabled Data Access logs for `cloudkms.googleapis.com` in the project's audit config, which gave the auditor the "every use is logged" evidence.

---

## 7. CMEK: Pointing Google Services at Your Key

For data inside Google services you usually do not write encryption code at all. You tell the service to use your key. Each service acts through its own **service agent**, which needs the encrypter and decrypter role on the key.

```bash
PROJECT_NUMBER=$(gcloud projects describe lendwise-prod --format='value(projectNumber)')
KEY=projects/lendwise-prod/locations/asia-south1/keyRings/payments-ring/cryptoKeys/customer-pii-key

gcloud kms keys add-iam-policy-binding customer-pii-key \
  --keyring=payments-ring --location=asia-south1 \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gs-project-accounts.iam.gserviceaccount.com" \
  --role=roles/cloudkms.cryptoKeyEncrypterDecrypter

gcloud storage buckets update gs://lendwise-statements \
  --default-encryption-key="$KEY"
```

*Give the Cloud Storage service agent access first, then set the bucket's default key. New objects are encrypted with the KMS key.*

The same idea works for Compute Engine disks, Cloud SQL, BigQuery, GKE and many more. If you manage infrastructure as code, the Terraform looks like this. The `prevent_destroy` lifecycle stops an accidental `terraform destroy` from scheduling your key versions for destruction.

```hcl
resource "google_kms_key_ring" "payments" {
  name     = "payments-ring"
  location = "asia-south1"
}

resource "google_kms_crypto_key" "customer_pii" {
  name            = "customer-pii-key"
  key_ring        = google_kms_key_ring.payments.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = "7776000s"

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_crypto_key_iam_member" "loan_api" {
  crypto_key_id = google_kms_crypto_key.customer_pii.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:loan-api@lendwise-prod.iam.gserviceaccount.com"
}

```

*7776000 seconds is 90 days. Terraform wants the rotation period in seconds.*

> **Note**
> 
> If you disable or destroy a CMEK key version, the data it protects becomes unreadable. That is the point of CMEK, and it is also how teams cause their own outages. Disable a version first, wait, watch for errors, and destroy only when you are sure.

---

## 8. Advik's Fix, Step by Step

With 21 days on the clock, Advik finished in nine. Here is the order of work.

1. **Create the key:** key ring `payments-ring` in `asia-south1`, key `customer-pii-key` with 90 day rotation.
2. **Lock down access:** only the `loan-api` service account gets encrypt and decrypt; two senior engineers get `cloudkms.admin`; the auditor gets `cloudkms.viewer`.
3. **Switch the app:** deploy the envelope encryption code, so new PAN numbers use KMS wrapped DEKs.
4. **Migrate old rows:** a batch job decrypts each row with the old YAML key and re-encrypts it the new way, 1.2 million rows in about 40 minutes.
5. **Protect the bucket:** set the 600 GB statements bucket's default key to the KMS key and rewrite existing objects in batches.
6. **Turn on logs:** enable Data Access audit logs for Cloud KMS.
7. **Kill the old key:** remove it from the repository and Git history, and treat it as leaked.

The audit follow up took one call. Advik showed the key in the console, the IAM policy on it, and a log query listing every decrypt call by `loan-api` in the last 24 hours. The partnership stayed.

> 💡 **What changed**
> 
> The encryption algorithm barely changed, it was AES before and after. What changed was where the key lived. It moved from a file anyone could copy into a service where use is controlled by IAM, every use is logged and rotation is automatic.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Google already encrypts all data at rest; CMEK adds control over the key, not encryption itself.
- Reality: rotation adds a new primary version; old data stays encrypted with old versions until you re-encrypt it.
- Reality: no one can export a Cloud KMS key, so you control use through IAM, not by guarding a file.
- Reality: software keys cost a few cents per version a month, so cost is rarely the blocker.

**❌ Cons**

- Myth: without Cloud KMS my data in Google Cloud is stored unencrypted.
- Myth: rotating a key re-encrypts all existing data automatically.
- Myth: a project Owner can download the raw key if needed.
- Myth: Cloud KMS is too expensive for a small startup.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting KMS roles at project level | Every key in the project is usable by that account | Grant roles on the specific key or key ring |
| Same person is KMS admin and data user | No separation of duties, auditors flag it | Split cloudkms.admin from encrypter roles |
| Destroying a version to "clean up" | Old data encrypted with it is gone for good | Disable first, check logs, destroy only when unused |
| Key in a different location from the resource | CMEK setup fails or is rejected | Create the key in the resource's location |
| Sending large files to kms encrypt | Requests fail above 64 KiB and are slow | Use envelope encryption with a local DEK |
| Forgetting the service agent grant | Bucket or disk creation fails with permission denied | Grant the service agent encrypter and decrypter first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Cloud KMS? | Managed keys, key material never leaves, IAM controls use, audit logs |
| Explain envelope encryption | Local DEK encrypts data, KEK in KMS wraps the DEK, store wrapped DEK with data |
| What happens when a key rotates? | New primary version; old versions still decrypt; data is not re-encrypted automatically |
| Google default encryption vs CMEK? | Both encrypt at rest; CMEK gives you location, rotation, disable and audit control |
| How do you give Cloud Storage access to a CMEK key? | Grant cryptoKeyEncrypterDecrypter to the Cloud Storage service agent on that key |
| Software vs HSM keys? | HSM keys sit in FIPS 140-2 Level 3 hardware, used when compliance demands it |

#### A weak answer and a strong one

> Cloud KMS is where we store our encryption keys in Google Cloud so they are secure.

> Cloud KMS holds keys that never leave Google's key system, so apps call the API to encrypt and IAM decides who can. For anything over 64 KiB we use envelope encryption: a local AES DEK encrypts the data and a KMS key wraps the DEK. In my last project we moved a hardcoded PAN encryption key into a KMS key with 90 day rotation, gave only the API's service account encrypt and decrypt, and turned on Data Access logs for the audit.

The strong answer explains that keys are used, not stored and fetched, mentions the 64 KiB limit and envelope encryption, and ends with a real migration story.

---

## 11. Try This Today

This exercise costs almost nothing: a software key is a few cents a month, and you can disable it after. Use Cloud Shell in a free trial or sandbox project.

- **Create:** a key ring and a key in `asia-south1` with `--rotation-period=30d`.
- **Encrypt:** a small text file with `gcloud kms encrypt`, then decrypt it back to the terminal.
- **Rotate by hand:** run `gcloud kms keys versions create --key=KEY --keyring=RING --location=asia-south1 --primary` and check that your old ciphertext still decrypts.
- **Check access:** try decrypt as a service account without the role and read the permission denied error.
- **Clean up:** schedule the versions for destruction with `gcloud kms keys versions destroy`, since disabled versions are still billed and destroyed ones are not.

---

## 12. Key Takeaways

- Cloud KMS keeps key material inside Google's key system; you control who uses a key through IAM.
- The hierarchy is project, location, key ring, key and key versions; key rings and keys can never be deleted.
- Rotation adds a new primary version and keeps old versions for decryption.
- Direct encryption is limited to 64 KiB, so real data uses envelope encryption with a DEK and a KEK.
- CMEK lets Cloud Storage, disks, Cloud SQL and BigQuery use your key once the service agent has access.
- Next up is **Secret Manager**, which stores passwords, API keys and certificates that apps need to read, with versions and IAM of its own.
