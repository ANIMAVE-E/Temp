# Secret Encryption

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secret-encryption

Meher was the only DevOps engineer at a healthtech startup in Pune that ran 38 microservices for about 1.2 lakh patients. Every database password, payment gateway key and SMS API token lived in one private Git repository called `config`, as plain YAML. It felt safe. The repo was private, and only 14 people had access.

Then on a Monday morning a contractor reported a stolen laptop from a Mumbai local train. The laptop had a full clone of `config`, and the disk was not encrypted. There was no proof anyone had opened it, but there was no proof they had not. Meher spent the next 31 hours with two backend engineers rotating 63 secrets, including the production Postgres password, while the payment team paused refunds for half a day. The final report had one line Meher could not stop reading: *every secret was readable by anyone who held a copy of the files.*

![Map of this topic. A black header node reads Secret Encryption and points to six parts. Encrypt at rest, unreadable while stored. SOPS and age, encrypted files in Git. Envelope encryption, data keys and master keys. Cloud KMS on AWS, Azure and Google Cloud. Keys and rotation, who can decrypt what. And interview questions, what they really ask.](../images/security-devsecops-secret-encryption/1796026006860-444564264.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Encryption Means

> 💡 **In one line**
> 
> Secret encryption means storing passwords, tokens and keys only in an encrypted form, so a copied disk, backup or repository is useless without a separate key that is protected and audited on its own.

A secret has three places where it can leak: while it is stored (at rest), while it moves over a network (in transit) and while a program uses it (in memory). Encryption in transit was the previous topic. Here we focus on **secrets at rest**: in Git, in config files, in backups, in a secrets store and in a cluster database.

If someone walks away with a copy of the stored data, they should get random looking bytes. Only a process allowed to use the right key should see the real value.

> Encrypting a secret does not remove the problem. It moves the problem to one key, and one key is much easier to protect than 63 passwords.

---

## 2. Encoding, Hashing and Encryption Are Not the Same

Many leaks start with someone believing a value is protected when it is only encoded. Get these three straight first.

| Technique | Can you get the original back? | Needs a key? | Use it for |
|---|---|---|---|
| Base64 encoding | Yes, anyone can, instantly | No | Moving binary data through text formats. Never for protection |
| Hashing (bcrypt, Argon2) | No, it is one way | No | User login passwords you only need to compare |
| Symmetric encryption (AES 256 GCM) | Yes, with the key | Yes, one shared key | Secrets your app must read back, like a DB password |
| Asymmetric encryption (age, RSA) | Yes, with the private key | Yes, a key pair | Letting many people encrypt while few can decrypt |

Your app must send the real database password to Postgres, so it cannot be hashed. It has to be encrypted, and something trusted has to decrypt it at the right moment. You will see in the next topic that Kubernetes stores Secret values as base64, which is exactly the trap in the first row.

---

## 3. Envelope Encryption: How the Cloud Does It

Every serious secrets tool uses the same pattern, called **envelope encryption**. There are two kinds of keys.

- **Data key (DEK):** a fresh AES 256 key that encrypts the actual secret, locally and fast.
- **Master key (KEK):** a key held inside a Key Management Service such as AWS KMS, Azure Key Vault or Google Cloud KMS. It never leaves the service. Its only job is to encrypt and decrypt data keys.

![Envelope encryption in two rows. Top row from left to right: a plaintext secret such as DB_PASSWORD goes to a data key, AES 256 per file, highlighted in yellow, which produces ciphertext locked by the data key. The data key then goes down to the master key in KMS, a black node that never leaves the service, which produces the encrypted data key, highlighted in yellow, stored next to the ciphertext.](../images/security-devsecops-secret-encryption/1796026007858-156200955.png)

*The secret is locked by a data key, and the data key is locked by a master key that stays inside KMS.*

You store the ciphertext and the encrypted data key together. To read the secret, you send the small encrypted data key to KMS, KMS checks your IAM permission, returns the plain data key, and you decrypt locally. On AWS every KMS call is logged in CloudTrail.

Here is the AWS CLI asking KMS for a data key. Run this only in your own sandbox account.

```bash
aws kms generate-data-key \
  --key-id alias/config-secrets \
  --key-spec AES_256 \
  --query '{KeyId:KeyId,EncryptedKey:CiphertextBlob}'
```

*`--key-spec AES_256` asks for a 256 bit data key. The response also has a Plaintext field holding the raw data key; the query here shows only the safe fields.*

```plaintext
{
    "KeyId": "arn:aws:kms:ap-south-1:111122223333:key/4f1c2b7e-9a3d-4e8b-b6c1-2d7f0e9a5c13",
    "EncryptedKey": "AQIDAHh2Fq9tK8vZ0pJ1nWm3...truncated...Xc9w=="
}
```

KMS can also encrypt a small secret directly, up to 4 KB, which is handy for a single token.

```bash
aws kms encrypt \
  --key-id alias/config-secrets \
  --plaintext fileb://razorpay-key.txt \
  --output text --query CiphertextBlob > razorpay-key.enc.b64
```

*AWS CLI v2 needs `fileb://` so the file is sent as raw bytes. The output is base64 ciphertext that is safe to store.*

> **Note**
> 
> Azure Key Vault and Google Cloud KMS use the same pattern of a data key plus a protected master key.

---

## 4. Encrypted Files in Git with SOPS and age

Meher's real problem was a Git repo full of plaintext YAML. The most common fix in 2026 is **SOPS**, an open source tool now maintained under the CNCF as `getsops/sops`. SOPS encrypts only the *values* in YAML, JSON, ENV and INI files, so diffs and code review still show which keys changed. It can use age keys, PGP, AWS KMS, Google Cloud KMS, Azure Key Vault or HashiCorp Vault as the master key.

#### Step 1: create an age key pair

```bash
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
```

*On Linux SOPS looks for age keys in `~/.config/sops/age/keys.txt` by default. The file holds a private key, so treat it like one.*

```plaintext
Public key: age1qz8x0rj5m9w2ehl3d6kq7v4t0sxu9f2c8n5ya3gk7p0wrj6e2vlsq4m8hd
```

#### Step 2: tell SOPS which files to encrypt and with which keys

```yaml
creation_rules:
  - path_regex: secrets/prod/.*\.yaml$
    encrypted_regex: ^(data|stringData|password|apiKey)$
    kms: arn:aws:kms:ap-south-1:111122223333:alias/config-secrets
    age: age1qz8x0rj5m9w2ehl3d6kq7v4t0sxu9f2c8n5ya3gk7p0wrj6e2vlsq4m8hd
  - path_regex: secrets/dev/.*\.yaml$
    age: age1qz8x0rj5m9w2ehl3d6kq7v4t0sxu9f2c8n5ya3gk7p0wrj6e2vlsq4m8hd
```

*Save this as `.sops.yaml` at the repo root. Production files can be opened by the KMS key or the break glass age key. `encrypted_regex` limits encryption to the sensitive fields.*

#### Step 3: encrypt in place and commit

```bash
sops --encrypt --in-place secrets/prod/payments.yaml
git add .sops.yaml secrets/prod/payments.yaml
git commit -m "Encrypt payments secrets with SOPS"
```

*From now on, edit the file with `sops secrets/prod/payments.yaml`, which decrypts into your editor and encrypts again on save.*

This is what the committed file looks like. The key names stay readable, the values do not. A SOPS 3.9 run produces something like this; the long strings are shortened here.

```plaintext
password: ENC[AES256_GCM,data:k9Qx7Rv2mT0b,iv:Zp4...=,tag:Hw1...==,type:str]
apiKey: ENC[AES256_GCM,data:3fLs8Wq0Y1...,iv:aR7...=,tag:Uo2...==,type:str]
sops:
    kms:
        - arn: arn:aws:kms:ap-south-1:111122223333:alias/config-secrets
          enc: AQICAHh2Fq9t...
    age:
        - recipient: age1qz8x0rj5m9w2ehl3d6kq7v4t0sxu9f2c8n5ya3gk7p0wrj6e2vlsq4m8hd
          enc: |
            -----BEGIN AGE ENCRYPTED FILE-----
            ...
    lastmodified: "2026-11-24T06:42:11Z"
    mac: ENC[AES256_GCM,data:Pq2...,type:str]
    version: 3.9.4
```

Notice the envelope pattern again. SOPS generates one data key per file, encrypts every value with AES 256 GCM, then stores that data key once per master key under `sops`. The `mac` line detects tampering, so nobody can quietly swap an encrypted value.

---

## 5. Decrypting Only Where It Is Needed

Encrypted files are only useful if the right machine can open them without a human pasting keys around. The usual flow puts decryption inside the deploy job.

![SOPS flow in two rows. Top row: an engineer edits with sops db.yaml, then SOPS encrypts values only, highlighted in yellow, then the Git repo holds ENC values only. An arrow goes down to the second row: a CI job that can decrypt, highlighted in yellow, runs sops decrypt in memory, and the app, a black node, gets the real value.](../images/security-devsecops-secret-encryption/1796026008590-573637577.png)

*Plaintext exists on the engineer's screen while editing and in the deploy job's memory, nowhere else.*

```bash
#!/usr/bin/env bash
set -euo pipefail

env_name="${1:?usage: deploy-secrets.sh <dev|prod>}"

for file in secrets/"${env_name}"/*.yaml; do
  echo "Applying ${file}"
  sops --decrypt "${file}" | kubectl apply -f -
done
```

*`deploy-secrets.sh` runs in CI. The decrypted YAML goes straight through a pipe into `kubectl apply` and is never written to disk.*

In CI, the job gets permission to call `kms:Decrypt` on that one key through an OIDC role, not a stored access key. Developers on the dev team get the dev age key only. That split is the real security control: the encryption is the lock, and IAM decides who holds which key.

---

## 6. Protecting and Rotating the Keys

Once secrets are encrypted, the master key becomes the single most valuable thing you own. Treat it that way.

- **Least privilege on the key:** the KMS key policy allows `kms:Decrypt` only to the deploy role and two named admins. Encrypt can be wider than decrypt.
- **Automatic rotation:** AWS KMS can rotate key material on a schedule. Old material is kept, so older ciphertext still decrypts.
- **Audit every use:** CloudTrail records each Decrypt call with the caller and time. An alert on unusual callers catches misuse early.
- **No key next to its data:** the age private key never goes into the same repo, the same backup or the same bucket as the encrypted files.

```bash
aws kms enable-key-rotation \
  --key-id 4f1c2b7e-9a3d-4e8b-b6c1-2d7f0e9a5c13 \
  --rotation-period-in-days 180
aws kms get-key-rotation-status \
  --key-id 4f1c2b7e-9a3d-4e8b-b6c1-2d7f0e9a5c13
```

*Rotation applies to customer managed symmetric keys. The period can be set between 90 and 2560 days; 365 is the default.*

```plaintext
{
    "KeyRotationEnabled": true,
    "KeyId": "4f1c2b7e-9a3d-4e8b-b6c1-2d7f0e9a5c13",
    "RotationPeriodInDays": 180,
    "NextRotationDate": "2027-05-23T06:51:02+05:30"
}
```

> 💡 **Key rotation is not secret rotation**
> 
> Rotating the KMS key changes the lock, not the password inside. If a secret value may have leaked, you still have to change the secret itself at its source, exactly as the Secret Rotation topic showed. Encryption limits who can read a secret; rotation limits how long a leaked one stays useful.

---

## 7. Meher's Repo, Fixed Properly

Two weeks after the stolen laptop, Meher rolled out encryption across the `config` repo in one sprint.

1. **Create the master key:** one customer managed KMS key in ap-south-1 with rotation on, decrypt allowed only for the deploy role.
2. **Add a break glass key:** one age key pair, private half printed and sealed with the CTO, for the day KMS is unreachable.
3. **Write `.sops.yaml`:** separate rules for `secrets/dev` and `secrets/prod` so developers can never open production files.
4. **Encrypt everything:** `sops --encrypt --in-place` on all 41 files, then rotate every production value one last time because old plaintext still lives in Git history.
5. **Block regressions:** a pre commit check fails any file under `secrets/` that has no `sops:` block.
6. **Move decryption into CI:** the deploy job pipes `sops --decrypt` into `kubectl apply`, so plaintext never touches disk.

Four months later a designer's laptop with a clone of the repo went missing. Meher checked the clone date, saw it was after the migration, and closed the incident in 20 minutes. Every value in that clone was an `ENC[...]` string, and the KMS logs showed no Decrypt calls from unknown callers. Nothing needed rotating.

---

## 8. Common Myths

**✅ Pros**

- Reality: a private repo still gets cloned to laptops, CI caches and backups. Encryption protects every copy.
- Reality: base64 is an encoding anyone can reverse with one command. It hides nothing.
- Reality: encrypted values with a strong key are safe to commit, as long as the key lives elsewhere.
- Reality: KMS calls take milliseconds and decrypting a data key happens once per file, so the cost is tiny.

**❌ Cons**

- Myth: our repo is private, so plaintext secrets in it are fine.
- Myth: base64 encoded secrets are encrypted.
- Myth: secrets must never be in Git, even encrypted.
- Myth: encryption makes deployments noticeably slower.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing the age private key to the same repo | Anyone with the repo can decrypt everything | Keep private keys in KMS, a password manager or sealed offline |
| Encrypting files but not rotating old values | Plaintext still sits in Git history | Rotate every secret once after the first encryption |
| Writing decrypted files to disk in CI | Plaintext lands in caches and artifacts | Pipe decrypted output straight into the next command |
| One key for dev and prod | Every developer can read production secrets | Separate creation rules and keys per environment |
| Treating key rotation as secret rotation | A leaked password stays valid for months | Rotate the secret value at its source after a leak |

---

## 10. Interview Questions on This Topic

Secret encryption comes up in DevSecOps and platform interviews, often as a follow up to "how do you manage secrets?"

| Question | What a strong answer includes |
|---|---|
| What is envelope encryption? | Data key encrypts the secret, master key in KMS encrypts the data key, both stored together |
| Is base64 encryption? | No, it is reversible encoding with no key; Kubernetes Secrets show this trap |
| How do you keep secrets in Git safely? | SOPS or Sealed Secrets, values encrypted, keys in KMS, decrypt only in CI |
| Hashing or encryption for a DB password? | Encryption, because the app must recover the value; hashing is for login passwords |
| KMS key rotated, are we safe after a leak? | No, rotate the secret itself; key rotation only changes the wrapping key |

#### A weak answer and a strong one

> We encrypt our secrets with AES so they are secure.

> We keep secrets in Git encrypted with SOPS. Each file gets its own data key, wrapped by a customer managed KMS key that only the deploy role can use for Decrypt, so CloudTrail shows every read. Dev and prod use separate keys. After we migrated, we rotated every production value once, because the old plaintext was still in Git history.

The strong answer names the pattern, says who can decrypt, shows auditing and remembers the Git history problem.

---

## 11. Try This Today

This exercise is free and runs entirely on your laptop or a free tier VM in about 20 minutes.

- **Install:** `age` and `sops` from your package manager or their GitHub releases.
- **Create a key:** run `age-keygen -o ~/.config/sops/age/keys.txt` and copy the public key.
- **Encrypt:** write a `demo.yaml` with `password: hunter2`, then run `sops --encrypt --age <your public key> demo.yaml > demo.enc.yaml`.
- **Inspect:** open `demo.enc.yaml` and find the data key, the recipient and the `mac`.
- **Break it:** move `keys.txt` away and try `sops --decrypt demo.enc.yaml`. Watch it fail, then put the key back.

---

## 12. Key Takeaways

- Access control limits who reaches a file; encryption makes a stolen copy useless.
- Base64 is encoding, hashing is one way, and secrets an app must read back need encryption.
- Envelope encryption wraps a per file data key with a master key that never leaves KMS.
- SOPS with age or a cloud KMS keeps secrets encrypted in Git while keeping diffs readable.
- Protect, audit and separate the keys, and remember that key rotation does not replace secret rotation.
- Next up is **Kubernetes Secrets**, which shows how a cluster stores secrets, why base64 is not protection and how to turn on encryption at rest for etcd.
