# CloudHSM

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudhsm

Aarav ran the platform team at a digital lending company in Mumbai that signed about 40,000 loan agreements a day. Each PDF was signed with one RSA private key so borrowers and banks could verify it later. That key lived as a `.pfx` file on two EC2 servers, protected by a password kept in an environment variable.

Then a partner bank sent its due diligence checklist. Line 14 said that document signing keys must be generated and stored in a FIPS 140 Level 3 validated hardware security module under the company's exclusive control. Aarav searched for the key file and found it in three old AMIs and one S3 backup bucket that around 60 people could read. The bank gave the company 45 days to fix it, and the deal was worth ₹300 crore in loan volume.

![Map of this topic. A black header node labelled CloudHSM points to six parts. What CloudHSM is: single tenant and FIPS validated. Cluster design: HSMs, ENIs and two AZs. CloudHSM vs KMS: when to pick which. Setting it up: create, initialize and activate. Using keys from code: PKCS #11, JCE and OpenSSL. Interview questions: what they really ask.](../images/aws-cloudhsm/1796033734846-759570986.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS CloudHSM Is

> 💡 **In one line**
> 
> AWS CloudHSM gives you dedicated, single tenant hardware security modules inside your own VPC, where you create and use cryptographic keys that only your HSM users can access, through standard interfaces like PKCS #11, JCE and OpenSSL.

A **hardware security module** (HSM) is a tamper resistant device built to generate, store and use keys. The important word is *use*: your application sends data to the HSM, the HSM signs or decrypts it inside the device, and the private key never leaves in plain form. Even if someone copies your servers, AMIs and backups, they do not get the key.

With CloudHSM, AWS provisions the hardware, patches the firmware, monitors health and takes backups. You own everything inside: the HSM users, their passwords and the keys. AWS staff cannot log in to your HSMs and cannot read or recover your keys. That is the "exclusive control" the bank was asking for.

---

## 2. How a CloudHSM Cluster Is Built

You never run a single HSM on its own. You create a **cluster** and add HSMs to it. CloudHSM keeps users and keys synchronised across every HSM in the cluster, and the client SDK spreads requests across them.

![CloudHSM architecture from top to bottom. A signing service on EC2 in your VPC talks to the CloudHSM Client SDK 5, highlighted in yellow, which uses the PKCS #11 library over ports 2223 to 2225. The SDK connects to two HSMs, both yellow: HSM 1 in ap-south-1a with ENI 10.0.1.25, and HSM 2 in ap-south-1b with ENI 10.0.2.31. Both HSMs feed encrypted backups, shown in black, that AWS stores in S3.](../images/aws-cloudhsm/1796033742579-827814243.png)

*Each HSM appears in your VPC as a network interface. Two HSMs in two AZs is the minimum for production.*

- **HSM type:** new clusters use the `hsm2m.medium` type, validated at FIPS 140-3 Level 3 when the cluster runs in FIPS mode. The older `hsm1.medium` type is being retired.
- **ENIs in your subnets:** every HSM gets an elastic network interface with a private IP in a subnet you choose. Your clients connect to it on TCP ports 2223 to 2225.
- **Security group:** CloudHSM creates a security group for the cluster. Allow those ports only from the app servers that need the HSM.
- **High availability:** if you run one HSM and it fails, your app stops signing until a replacement is ready. Put at least two HSMs in different Availability Zones.
- **Backups:** CloudHSM backs up the cluster at least once every 24 hours. Backups are encrypted and can only be restored into a CloudHSM cluster. You can copy them to another Region for disaster recovery.

> **Note**
> 
> Backups contain your keys and users in encrypted form, but restoring one still needs valid HSM user credentials. If the team loses every crypto user password, AWS cannot help. Store those credentials with the same care as the keys.

---

## 3. CloudHSM Compared With KMS

Most teams should start with AWS KMS, which you have already met. CloudHSM is for the cases KMS cannot cover.

|  | AWS KMS | AWS CloudHSM |
|---|---|---|
| Tenancy | Multi tenant, fully managed HSMs | Single tenant HSMs dedicated to you |
| Who controls keys | You control policies, AWS runs the service | Only your HSM users can use keys |
| APIs | KMS API, built into S3, EBS, RDS and more | PKCS #11, JCE, OpenSSL engine, Windows KSP and CNG |
| Availability | Built in, nothing to design | You add HSMs across AZs |
| Pricing model | Per key per month plus per request | Per HSM per hour, whether used or not |
| Typical use | Encrypting data in AWS services | Document signing, TLS offload, Oracle or SQL Server TDE, own PKI |

There is also a middle path. A **KMS custom key store** backed by your CloudHSM cluster lets S3, EBS and other services use KMS keys whose key material lives in your own HSMs. It needs at least two active HSMs in different AZs. And if your use case is card payments, PIN blocks and card verification values, look at **AWS Payment Cryptography**, which is built for payment HSM work.

> Choose KMS by default. Choose CloudHSM when a contract, regulator or standard API demands single tenant HSMs that you control.

---

## 4. Creating and Initializing a Cluster

Setup has a strict order, and the cluster state tells you where you are.

![CloudHSM setup in two rows. First row: create the cluster and pick subnets, create the first HSM which is in state UNINITIALIZED, then sign the cluster CSR with your own CA, highlighted in yellow. Second row: initialize the cluster by uploading the signed certificate and trust anchor, then activate the cluster and set the admin password, highlighted in yellow, and finally create a crypto user, in black, ready for apps.](../images/aws-cloudhsm/1796033751116-658305373.png)

*Your own CA signs the cluster certificate, so clients can prove they are talking to your HSMs.*

```bash
aws cloudhsmv2 create-cluster \
  --hsm-type hsm2m.medium \
  --subnet-ids subnet-0a1b2c3d4e5f60718 subnet-0b2c3d4e5f6071829 \
  --backup-retention-policy Type=DAYS,Value=90 \
  --region ap-south-1

aws cloudhsmv2 create-hsm \
  --cluster-id cluster-lu7x3kfm2qa \
  --availability-zone ap-south-1a
```

*Create the cluster across two private subnets with 90 days of backup retention, then add the first HSM.*

```bash
aws cloudhsmv2 describe-clusters \
  --filters clusterIds=cluster-lu7x3kfm2qa \
  --query 'Clusters[0].Certificates.ClusterCsr' \
  --output text > cluster.csr

openssl x509 -req -days 3652 -in cluster.csr \
  -CA customerCA.crt -CAkey customerCA.key -CAcreateserial \
  -out cluster.crt

aws cloudhsmv2 initialize-cluster \
  --cluster-id cluster-lu7x3kfm2qa \
  --signed-cert file://cluster.crt \
  --trust-anchor file://customerCA.crt
```

*Fetch the cluster CSR, sign it with your own certificate authority, and initialize the cluster. Keep `customerCA.key` offline.*

```plaintext
{
    "State": "INITIALIZE_IN_PROGRESS",
    "StateMessage": "Cluster is initializing. State will change to INITIALIZED upon completion."
}
```

Once the state is `INITIALIZED`, install the CloudHSM CLI from the AWS documentation on an EC2 instance in the same VPC, copy `customerCA.crt` to `/opt/cloudhsm/etc/`, and point the CLI at one HSM:

```bash
sudo /opt/cloudhsm/bin/configure-cli -a 10.0.1.25
/opt/cloudhsm/bin/cloudhsm-cli interactive
```

---

## 5. Users and Keys in the CloudHSM CLI

CloudHSM CLI, part of Client SDK 5, has two main roles. An **admin** manages users. A **crypto user** creates and uses keys. Admins cannot use keys, which keeps duties separate.

```plaintext
aws-cloudhsm > cluster activate
aws-cloudhsm > login --username admin --role admin
aws-cloudhsm > user create --username signer --role crypto-user
aws-cloudhsm > logout
aws-cloudhsm > login --username signer --role crypto-user
aws-cloudhsm > key generate-asymmetric-pair rsa --public-exponent 65537 --modulus-size-bits 3072 --public-label loan-sign-pub --private-label loan-sign-key
```

*Commands typed inside the interactive CLI. Each one prompts for passwords where needed.*

```plaintext
{
  "error_code": 0,
  "data": {
    "public_key": {
      "key-reference": "0x00000000001c0011",
      "attributes": { "key-type": "rsa", "label": "loan-sign-pub", "modulus-size-bits": 3072 }
    },
    "private_key": {
      "key-reference": "0x00000000001c0012",
      "attributes": { "key-type": "rsa", "label": "loan-sign-key", "extractable": false }
    }
  }
}
```

*Trimmed output of the key generation on Client SDK 5. Your key references will differ.*

The private key was born inside the HSM. With `extractable` false, no command can export it in plain form. For sensitive admin actions you can also turn on **quorum authentication**, so two or three admins must approve before a user is deleted or changed.

---

## 6. Signing From Application Code

Applications talk to CloudHSM through standard libraries in Client SDK 5: the PKCS #11 library, the JCE provider for Java, the OpenSSL Dynamic Engine for tools like nginx, and KSP and CNG providers on Windows. Here is Aarav's signing service in Python using PyKCS11 and the PKCS #11 library.

```python
import hashlib
import os

import PyKCS11

LIB = "/opt/cloudhsm/lib/libcloudhsm_pkcs11.so"
SHA256_PREFIX = bytes.fromhex("3031300d060960864801650304020105000420")

pkcs11 = PyKCS11.PyKCS11Lib()
pkcs11.load(LIB)
slot = pkcs11.getSlotList(tokenPresent=True)[0]
session = pkcs11.openSession(slot, PyKCS11.CKF_SERIAL_SESSION | PyKCS11.CKF_RW_SESSION)
session.login(os.environ["HSM_USER"] + ":" + os.environ["HSM_PASSWORD"])

key = session.findObjects([
    (PyKCS11.CKA_CLASS, PyKCS11.CKO_PRIVATE_KEY),
    (PyKCS11.CKA_LABEL, "loan-sign-key"),
])[0]

path = "agreement-88412.pdf"
with open(path, "rb") as f:
    digest = hashlib.sha256(f.read()).digest()

mechanism = PyKCS11.Mechanism(PyKCS11.CKM_RSA_PKCS, None)
signature = bytes(session.sign(key, SHA256_PREFIX + digest, mechanism))
print(f"signed {path}, signature {len(signature)} bytes")

session.logout()
session.closeSession()
```

*The PDF is hashed on the server, and only the 32 byte SHA-256 digest with its DigestInfo prefix goes to the HSM for an RSA PKCS #1 v1.5 signature.*

```plaintext
signed agreement-88412.pdf, signature 384 bytes
```

*Output on the EC2 signing server. A 3072 bit RSA key always produces a 384 byte signature.*

The PIN format on SDK 5 is `username:password`. Load those values from AWS Secrets Manager at startup instead of hard coding them, and keep one long lived session per worker, because logging in for every document adds latency.

---

## 7. Operating CloudHSM in Production

1. **Run two or more HSMs** in different AZs, and add a third before big sale days or month end batch jobs if throughput is tight.
2. **Lock down the network** so only the signing service security group can reach ports 2223 to 2225.
3. **Copy backups** to a second Region with `aws cloudhsmv2 copy-backup-to-region` for disaster recovery.
4. **Watch audit logs**: CloudHSM sends HSM audit logs to CloudWatch Logs, and CloudTrail records the control plane API calls.
5. **Plan for cost**: you pay per HSM per hour, roughly US$1.5 to US$2 depending on Region and type, so a two HSM cluster is more than US$2,000 a month even when idle.
6. **Rehearse a restore** by creating a test cluster from a backup with `--source-backup-id` and signing one document.

> 💡 **Why the network design matters**
> 
> An HSM protects the key, not the door to the key. If any server in the VPC can reach the HSM and read the crypto user password, it can sign anything. Narrow security groups and secrets in Secrets Manager are part of the HSM design, not an extra.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: KMS also uses FIPS validated HSMs; CloudHSM differs in tenancy and control.
- Reality: AWS manages hardware and backups, but cannot recover lost user passwords.
- Reality: one HSM is a single point of failure; production needs two AZs.
- Reality: many apps need code changes to call PKCS #11 or JCE.

**❌ Cons**

- Myth: KMS is not secure enough, so serious companies always need CloudHSM.
- Myth: AWS can reset the HSM password if the team forgets it.
- Myth: one HSM is enough because AWS replaces failed hardware.
- Myth: CloudHSM plugs into every app with no changes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a single HSM in production | One failure stops all signing until a new HSM syncs | Run at least two HSMs in different AZs |
| Keeping the CA private key on the client server | Anyone with that server can trust a fake cluster | Keep the CA key offline and separate |
| Hard coding the crypto user password | It ends up in Git, AMIs and logs | Fetch it from Secrets Manager at startup |
| Choosing CloudHSM just to encrypt S3 | High fixed cost for something KMS does natively | Use KMS, or a KMS custom key store if required |
| Logging in for every request | Signing latency jumps and HSM load grows | Reuse sessions per worker process |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you use CloudHSM over KMS? | Single tenant need, exclusive key control, PKCS #11 or JCE apps, TDE or own PKI |
| How do you make CloudHSM highly available? | Two or more HSMs across AZs in one cluster, client SDK load balances |
| Who can access keys in CloudHSM? | Only your crypto users; AWS cannot read or recover keys |
| How are backups handled? | Automatic, encrypted, restorable only to CloudHSM, can be copied across Regions |
| What is a KMS custom key store? | KMS keys whose material lives in your CloudHSM cluster, usable by AWS services |

#### A weak answer and a strong one

> CloudHSM is a more secure version of KMS that big companies use for encryption.

> CloudHSM gives single tenant HSMs in my VPC where only our crypto users can use keys, through PKCS #11 or JCE. I would pick KMS by default and CloudHSM when a contract or standard needs exclusive control. We ran two HSMs across AZs for document signing, kept the key non extractable and loaded the PIN from Secrets Manager.

---

## 10. Aarav's 45 Day Fix

Aarav created a cluster with two HSMs in `ap-south-1a` and `ap-south-1b`, signed the CSR with a company CA kept offline, and generated a fresh 3072 bit signing key inside the HSM. The signing service moved to PKCS #11 with the crypto user password in Secrets Manager. The old `.pfx` file was revoked and every copy was deleted from AMIs and the backup bucket.

At 40,000 documents a day the HSMs barely noticed the load, and signing added only a few milliseconds per document. The bank's auditor reviewed the setup in one call and signed off on day 38. The key that used to sit in four places now sat in one, and nobody at the company, or at AWS, could copy it out.

---

## 11. Try This Today

A real HSM is billed by the hour, so practise the parts that are free.

- **Practise the CA step:** on your laptop, create a test CA with `openssl req -x509 -newkey rsa:2048 -nodes -keyout customerCA.key -out customerCA.crt -days 30 -subj /CN=test-ca`, then sign any CSR with the `openssl x509 -req` command above.
- **Read the cluster states:** in the CloudHSM docs, list every cluster state from `CREATE_IN_PROGRESS` to `ACTIVE` and what moves it forward.
- **Write the signer:** install PyKCS11 locally and run the Python code against SoftHSM2, a free software token, by changing the library path and the PIN.
- **Only if budget allows:** create a one HSM test cluster, initialize and activate it, generate a key, then delete the HSM and cluster within the hour.

---

## 12. Key Takeaways

- CloudHSM gives single tenant, FIPS validated HSMs inside your VPC, and only your users can use the keys.
- A cluster needs at least two HSMs in different AZs for production.
- Setup goes create, sign the CSR with your own CA, initialize, activate, then create crypto users.
- Apps use PKCS #11, JCE, OpenSSL or Windows providers, so plan for code changes.
- Start with KMS and choose CloudHSM only when tenancy, control or APIs demand it.
- Next up is **CloudWatch**, which starts the Monitoring and Logging module and shows how AWS collects metrics, logs and alarms for everything you run.
