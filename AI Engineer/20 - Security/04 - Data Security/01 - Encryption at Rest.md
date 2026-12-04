# Encryption at Rest

*AI Engineer › Security › Data Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/encryption-at-rest

Module 3 Common Attacks covered attacks like SQL Injection and XSS and Prompt Injection. This new module Data Security starts with Encryption at Rest. It turns stored data into ciphertext so a stolen disk or backup or database file is useless without the key.

![Real data sitting stored on a disk completely unencrypted and readable encryption at rest transforming that stored data into unreadable ciphertext instead data safe even if the physical storage itself gets stolen or accessed](../images/encryption-at-rest/1785976438321-699854516.png)

*This is exactly what encryption at rest provides: keeping stored data safe and unreadable even if the physical storage itself is stolen or accessed.*

---

## 1. Introduction

### 1.1 What is it?

Encryption at Rest means data is encrypted while it sits in storage. That covers disks and database files and backups and object storage like S3 and the vector store that holds your embeddings. Only a process that holds the key can turn the ciphertext back into readable data.

### 1.2 Why does it exist?

Authorization from Module 1 controls who can ask the application for data. It does nothing if someone skips the application and reads the storage directly. Think of a lost laptop or a leaked backup or a snapshot shared by mistake or a cloud bucket made public. Encryption at rest protects data in those cases.

### 1.3 Why should you learn it?

Leaked backups and exposed storage buckets are among the most common causes of data breaches. Laws and standards expect encryption too. PCI DSS requires stored card numbers to be unreadable. India's DPDP Act 2023 requires reasonable security safeguards for personal data. For AI apps the stored data often includes chat transcripts and uploaded documents that users consider private.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A locked safe protects its contents even if someone manages to steal the entire safe since the lock itself still needs to be defeated. Encryption at rest gives stored data that same protection safe even if the physical storage itself is taken.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team copied a nightly database backup to an external drive that was later lost in transit. Because the backup was encrypted with a key held in a cloud key management service the drive alone exposed nothing. Without encryption every customer record would have been readable by whoever found it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authorization protects data through the application. Encryption at Rest is a separate layer for when the storage itself leaks. It does not replace authorization. If an attacker gets in through the application with SQL injection the database decrypts data for them like for any other query.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ciphertext | Data after encryption which looks like random bytes |
| AES-256-GCM | The most common symmetric cipher mode today. It encrypts and also detects tampering |
| Data key and key encryption key | In envelope encryption each piece of data gets its own data key and that key is itself encrypted by a master key |
| KMS | A key management service such as AWS KMS or Google Cloud KMS or Azure Key Vault that stores master keys and never exports them |
| Full disk and transparent encryption | Encryption done by the disk or database layer so the application does not change |
| Field level encryption | The application encrypts chosen fields before saving so even database admins see ciphertext |

### 3.2 Fundamental principles

Encryption at Rest protects data while it sits stored on disk. Encryption in Transit in the next lesson protects data while it travels across a network. A secure system needs both.

![Encryption at Rest protecting data while it sits stored on disk compared with Encryption in Transit covered next protecting data while it travels across a network](../images/encryption-at-rest/1785976440298-229594204.png)

*This comparison shows exactly how encryption at rest and encryption in transit protect data during two different states.*

### 3.3 Important components

- A strong standard cipher such as AES-256 in GCM mode.
- Keys kept separate from the data in a KMS or hardware security module.
- A layer choice: disk or database or application field level.
- Key rotation so an old key can be retired without losing data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The application or storage layer receives data to save.
> - It gets a data key and encrypts the data with AES-GCM.
> - The data key is encrypted with a master key held in a KMS and stored next to the ciphertext.
> - To read the data the system asks the KMS to decrypt the data key and then decrypts the data. Anyone who has only the stored bytes sees nothing useful.

### 4.2 Internal processing

This pattern is called envelope encryption. The KMS only ever handles small data keys so large data never leaves your service. Access to the master key is controlled by IAM policies and every use is logged so you can see exactly who decrypted what.

![Real data gets written to persistent storage like a disk or database encryption transforming that data into unreadable ciphertext before it ever touches storage checking if someone with direct access to the storage itself could read the data directly the data remaining safely unreadable without the proper decryption key if no unencrypted data exposing everything to anyone with direct storage access if yes](../images/encryption-at-rest/1785976441896-170792774.png)

*This flow is exactly the practical process behind protecting stored data even against direct storage access.*

### 4.3 Data flow

The layer you choose decides what you are protected from. Disk encryption protects against a stolen disk but not against someone who can log into the running server. Database transparent encryption protects data files and backups. Field level encryption in the application also protects against people who can query the database directly. Higher layers give more protection and need more work.

![Why encryption at rest matters even behind strong access controls including a stolen disk or backup still exposing everything without this protection adding a real layer of defense beyond Access Control alone covered earlier in Module 1 and meeting common legal and regulatory requirements around sensitive data storage](../images/encryption-at-rest/1785976443781-821950526.png)

*Recognizing these benefits together is exactly why encryption at rest matters as an independent layer even with strong access controls in place.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Data that needs long term storage enters the encryption layer. A data key encrypts it with AES-GCM and a master key in the KMS wraps the data key. Only ciphertext and the wrapped key are written to disk and only a process allowed to use the master key can decrypt them again.

![Data needing long-term storage entering the encryption layer a strong encryption algorithm transforming the data using a securely managed key encrypted ciphertext getting written to disk never the original plain data only a process holding the proper key ever decrypting and reading it again](../images/encryption-at-rest/1785976445386-355081873.png)

*This end-to-end view is exactly how encryption at rest keeps stored data protected against direct storage access.*

### 5.2 Component interaction

- The next lesson covers Encryption in Transit which protects data while it travels across a network.
- It adds a layer below Authorization from Module 1 for when storage is reached directly.
- Secrets Management at the end of this module covers how to keep the keys themselves safe.

### 5.3 Scalability considerations

AES runs very fast on modern CPUs with AES-NI instructions so disk and database encryption add little overhead. Field level encryption costs more because encrypted fields cannot be indexed or searched normally.

### 5.4 Where it fits in production

Most teams turn on encryption at the storage or database layer for everything and add field level encryption only for the most sensitive fields. Examples are government ID numbers or health notes or private documents.

---

## 6. Examples

### 6.1 Beginner example

Fernet from the cryptography library is a simple safe recipe for encrypting small records. It uses AES with an HMAC so it also detects tampering.

```python
from cryptography.fernet import Fernet, InvalidToken

key = Fernet.generate_key()
f = Fernet(key)

record = b'{"name": "Asha Verma", "phone": "+91 98xxxxxx10"}'
token1 = f.encrypt(record)
token2 = f.encrypt(record)

print("same plaintext gives different ciphertext:", token1 != token2)
print("ciphertext starts with:", token1[:6], "length", len(token1))
print("decrypted:", f.decrypt(token1))

try:
    Fernet(Fernet.generate_key()).decrypt(token1)
except InvalidToken:
    print("wrong key: InvalidToken")

tampered = token1[:-5] + (b"A" if token1[-5:-4] != b"A" else b"B") + token1[-4:]
try:
    f.decrypt(tampered)
except InvalidToken:
    print("tampered ciphertext: InvalidToken")
```

```text
same plaintext gives different ciphertext: True
ciphertext starts with: b'gAAAAA' length 164
decrypted: b'{"name": "Asha Verma", "phone": "+91 98xxxxxx10"}'
wrong key: InvalidToken
tampered ciphertext: InvalidToken
```

Each encryption uses a fresh random IV so the same record never gives the same ciphertext twice. A wrong key or a single changed byte makes decrypt raise InvalidToken rather than return garbage. Every Fernet token starts with gAAAAA because it begins with a version byte and a timestamp.

### 6.2 Intermediate example

Envelope encryption with AES-256-GCM. Each record gets its own data key which is wrapped by a master key. In production the master key lives in a KMS and the wrap and unwrap steps are API calls. Here a local key stands in for it.

```python
import os

from cryptography.exceptions import InvalidTag
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

master_key = AESGCM.generate_key(bit_length=256)


def encrypt_record(record_id: str, plaintext: bytes) -> dict:
    data_key = AESGCM.generate_key(bit_length=256)
    nonce = os.urandom(12)
    ciphertext = AESGCM(data_key).encrypt(nonce, plaintext, record_id.encode())
    key_nonce = os.urandom(12)
    wrapped_key = AESGCM(master_key).encrypt(key_nonce, data_key, b"data-key")
    return {"id": record_id, "nonce": nonce, "ciphertext": ciphertext, "key_nonce": key_nonce, "wrapped_key": wrapped_key}


def decrypt_record(row: dict) -> bytes:
    data_key = AESGCM(master_key).decrypt(row["key_nonce"], row["wrapped_key"], b"data-key")
    return AESGCM(data_key).decrypt(row["nonce"], row["ciphertext"], row["id"].encode())


row = encrypt_record("user-42", b"PAN ABCDE1234F")
print("stored bytes:", len(row["ciphertext"]), "ciphertext +", len(row["wrapped_key"]), "wrapped key")
print("decrypted:", decrypt_record(row))

row["id"] = "user-43"
try:
    decrypt_record(row)
except InvalidTag:
    print("ciphertext moved to another record: InvalidTag")
```

```text
stored bytes: 30 ciphertext + 48 wrapped key
decrypted: b'PAN ABCDE1234F'
ciphertext moved to another record: InvalidTag
```

The ciphertext is 16 bytes longer than the 14 byte plaintext because GCM adds an authentication tag. The record ID is passed as associated data. It is not secret but it is bound to the ciphertext so copying an encrypted value onto another user's row fails with InvalidTag. Never reuse a nonce with the same key in GCM.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support chatbot stores every conversation so users can come back to it. Transcripts often hold phone numbers and account details. The team turns on database encryption for the whole cluster and adds field level encryption for the transcript body with keys in a KMS. Backups and database snapshots now hold only ciphertext and a person who can run queries on the database still cannot read conversations without access to the key.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation is a small transcript store with field level encryption and key rotation. It uses MultiFernet which decrypts with any key in its list and always encrypts with the first one.

```python
import sqlite3

from cryptography.fernet import Fernet, MultiFernet


class EncryptedTranscriptStore:
    def __init__(self, keys: list[bytes]):
        self.crypto = MultiFernet([Fernet(k) for k in keys])
        self.db = sqlite3.connect(":memory:")
        self.db.execute("CREATE TABLE transcripts (id INTEGER PRIMARY KEY, user_id TEXT, body BLOB)")

    def save(self, user_id: str, text: str) -> int:
        body = self.crypto.encrypt(text.encode())
        cur = self.db.execute("INSERT INTO transcripts (user_id, body) VALUES (?, ?)", (user_id, body))
        return cur.lastrowid

    def load(self, row_id: int) -> str:
        (body,) = self.db.execute("SELECT body FROM transcripts WHERE id = ?", (row_id,)).fetchone()
        return self.crypto.decrypt(body).decode()

    def rotate(self, new_keys: list[bytes]) -> int:
        self.crypto = MultiFernet([Fernet(k) for k in new_keys])
        rows = self.db.execute("SELECT id, body FROM transcripts").fetchall()
        for row_id, body in rows:
            self.db.execute("UPDATE transcripts SET body = ? WHERE id = ?", (self.crypto.rotate(body), row_id))
        return len(rows)


old_key = Fernet.generate_key()
store = EncryptedTranscriptStore([old_key])
row_id = store.save("u1", "User: my Aadhaar is linked to the wrong mobile number")

raw = store.db.execute("SELECT body FROM transcripts WHERE id = ?", (row_id,)).fetchone()[0]
print("stolen database file shows:", raw[:6] + b"...", "| contains Aadhaar:", b"Aadhaar" in raw)
print("what the app reads:", store.load(row_id))

new_key = Fernet.generate_key()
print("rows re-encrypted:", store.rotate([new_key, old_key]))
store.crypto = MultiFernet([Fernet(new_key)])
print("readable with only the new key:", store.load(row_id))
```

```text
stolen database file shows: b'gAAAAA...' | contains Aadhaar: False
what the app reads: User: my Aadhaar is linked to the wrong mobile number
rows re-encrypted: 1
readable with only the new key: User: my Aadhaar is linked to the wrong mobile number
```

### 7.2 Code explanation

- save encrypts the transcript before it reaches the database so the stored BLOB is ciphertext.
- A copy of the database file shows only Fernet tokens. The word Aadhaar is not in the stored bytes.
- rotate puts the new key first and calls MultiFernet.rotate on every row. Each row is decrypted with whichever key works and encrypted again with the new key.
- After rotation the old key can be removed and every row is still readable.
- In production the keys would come from a KMS or secrets manager and never from code.

### 7.3 Best coding practices

- Use a vetted library such as cryptography and standard algorithms like AES-GCM. Never write your own cipher.
- Keep keys in a KMS or secrets manager and never in the same place as the data.
- Rotate keys on a schedule and after any suspected leak.
- Encrypt backups and snapshots and exports and not only the live database.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- cryptography gives Fernet and MultiFernet for simple cases and AESGCM for lower level control.
- Cloud SDKs such as boto3 for AWS KMS provide GenerateDataKey and Decrypt for envelope encryption.
- The AWS Encryption SDK and Google Tink package envelope encryption so you do not wire it up by hand.

### 8.2 Frameworks

Databases offer built in options. MySQL InnoDB supports tablespace encryption. MongoDB Atlas encrypts storage at rest by default. Managed PostgreSQL services such as Amazon RDS and Cloud SQL encrypt storage. Community PostgreSQL has no built in transparent encryption so self hosted setups use disk encryption or the pgcrypto extension.

### 8.3 Tools

At the operating system level LUKS on Linux and BitLocker on Windows and FileVault on macOS encrypt whole disks. Cloud KMS services and hardware security modules hold the master keys.

### 8.4 When to use each

Turn on disk and database encryption everywhere since it is cheap. Add field level encryption for the most sensitive fields. Use envelope encryption with a KMS whenever you encrypt in the application.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A stolen disk or leaked backup or snapshot exposes nothing without the key.
- KMS logs show every use of a key which helps audits and investigations.
- Helps meet PCI DSS and DPDP Act expectations for protecting stored data.

### 9.2 Drawbacks

- Key management adds real work. A lost key means lost data.
- Data is decrypted while in use so a compromised running app or a SQL injection still exposes it.
- Field level encryption makes searching and sorting on those fields hard.

### 9.3 Trade-offs

Encryption at rest trades some key management work and some loss of query flexibility for strong protection against storage leaks. Pick the layer by asking who you need to protect the data from.

### 9.4 Common mistakes

- Storing the key next to the encrypted data such as in the same database or the same repository.
- Using home made schemes such as XOR with a hashed password instead of a standard cipher.
- Encrypting the database but leaving backups and exports and logs in plain text.
- Reusing a nonce with AES-GCM which breaks its security.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is AES-256 for data at rest with keys in a KMS or hardware security module and envelope encryption for application level data. NIST and OWASP's Cryptographic Storage Cheat Sheet both recommend authenticated modes such as GCM.

### 10.2 Optimization techniques

Enable default encryption on every storage service and use infrastructure as code checks to catch any bucket or volume created without it.

### 10.3 Performance recommendations

Cache decrypted data keys for a short time when you read many records so you do not call the KMS for each one. This is what the AWS Encryption SDK's caching feature does.

---

## 11. Real Company Usage

### 11.1 Amazon S3

Since January 2023 Amazon S3 applies server side encryption with S3 managed keys to every new object by default. Customers can choose keys in AWS KMS for more control and audit logs.

### 11.2 Google Cloud

Google Cloud documents that it encrypts all customer data at rest by default with AES-256 using envelope encryption. Customers can bring their own keys through Cloud KMS.

### 11.3 MongoDB Atlas

MongoDB Atlas encrypts cluster storage and snapshots at rest by default. It also offers Queryable Encryption which keeps chosen fields encrypted even while they are queried.

### 11.4 Apple devices

Apple's Platform Security Guide describes how iPhone data is encrypted with keys tied to the device and the passcode. A lost phone does not expose its files.

### 11.5 PCI DSS

PCI DSS which every card payment business must follow requires stored card numbers to be rendered unreadable with methods such as strong cryptography. Payment companies in India follow it too.

### 11.6 AWS KMS envelope encryption

AWS KMS documentation describes envelope encryption with GenerateDataKey. Services such as EBS and RDS and S3 use it so the master key never leaves KMS.

### 11.7 Production architecture

A typical production setup encrypts every disk and database and bucket by default with keys in a KMS. Field level encryption covers the most sensitive data. Key use is logged and keys rotate on a schedule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small notes API that stores private notes encrypted at rest with envelope encryption and supports key rotation.

### 12.2 Step-by-step implementation

1. List which fields in your notes app are sensitive.
2. Encrypt the note body with AES-GCM and a per note data key and bind the note ID as associated data.
3. Wrap data keys with a master key loaded from an environment variable as a stand in for a KMS.
4. Read the raw SQLite file and confirm no note text appears in it.
5. Add a rotation script that re-encrypts all rows under a new master key.

### 12.3 Production-ready approach

A production ready approach turns on storage level encryption everywhere and uses envelope encryption with a KMS for sensitive fields. It keeps keys away from data and rotates them and encrypts backups too.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the encryption key stored in the same database or committed to the code repository. Another is a backup or export job that writes plain text copies. A third is AES-GCM used with a fixed nonce.

### 13.2 Debugging techniques

When a security review finds unencrypted data check each layer. Look at disk and database and backups and object storage and log files and analytics exports. Cloud tools such as AWS Config rules can list resources without encryption.

### 13.3 Monitoring

Alert on any new bucket or volume or database created without encryption. Watch KMS logs for unusual decrypt calls such as a burst of decrypts from a new service.

### 13.4 Logging

Log key use and rotation events. Never log key material or decrypted sensitive values.

### 13.5 Security

Encryption at Rest connects to Authorization from Module 1 and to PII Protection and Secrets Management later in this module.

### 13.6 Cost optimization

Storage level encryption is usually free or cheap in the cloud. KMS calls have a small per request price so cache data keys when you decrypt many records.

---

## 14. Summary

### 14.1 Key takeaways

- Encryption at Rest keeps stored data unreadable without the key.
- Use AES-GCM through a vetted library and keep keys in a KMS.
- Envelope encryption gives each piece of data its own key wrapped by a master key.
- It does not protect data from attacks through the running application.

### 14.2 Important points to remember

- Never store keys next to the data.
- Encrypt backups and snapshots too.
- The next lesson covers Encryption in Transit which protects data while it travels across a network.

### 14.3 Quick revision

Encryption at Rest turns stored data into ciphertext so a leaked disk or backup exposes nothing without the key. Use standard ciphers and a KMS and rotate keys. The next lesson covers Encryption in Transit which protects data while it travels across a network.

