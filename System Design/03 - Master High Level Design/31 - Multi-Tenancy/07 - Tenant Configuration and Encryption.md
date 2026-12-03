# Tenant Configuration and Encryption

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-configuration-and-encryption

A clinic software company in Bhavnagar serves 1,500 clinics and two hospital chains. Every clinic wanted something slightly different. One needed Gujarati prescriptions. Another wanted appointments every 10 minutes. A third wanted its own logo on reports. The team kept these choices in environment variables and code branches such as if clinic is 214 then skip this step. A simple change for one clinic needed a full release. The code held 70 such branches.

Security had a similar problem. All patient records were encrypted with one key held in a config file. A hospital chain asked two questions during its audit. Can you prove that our records cannot be read with the key of another customer? Can we cut off your access to our data at any time? The honest answer to both was no. The company nearly lost a contract worth ₹40 lakh a year.

The team rebuilt both areas. Settings moved out of code into a small configuration service with defaults and plan values and tenant values. A support engineer can now change a clinic's slot length in a minute without a release. Each clinic got its own data key and the hospital chain got a key that it controls itself. When the auditor returned the team showed that revoking that key made the chain's data unreadable within minutes.

![Platform defaults with language English are followed by plan settings with 30 day retention and then tenant settings with language Gujarati which combine into a final config of Gujarati and 30 days](../images/tenant-configuration-and-encryption/overview.png)

*Settings are merged from general to specific*

This topic explains **tenant configuration and tenant encryption**. You will learn how to store settings that differ by tenant and how to change them safely. You will also learn why one key for everyone is weak and how envelope encryption gives each tenant its own key. Finally you will see customer managed keys and key rotation and crypto shredding.

---

## 1. Why These Two Topics Go Together

Both answer one question. How can one shared system behave differently for each customer without a separate copy of the code?

- **Configuration** makes the product behave differently for each tenant.
- **Encryption** keeps each tenant's data cryptographically apart.
- **Both depend on tenant context:** the current tenant selects the settings and the key.

> 💡 **Think of Hotel Rooms**
> 
> A hotel has one building and one design. Each guest can choose the room temperature and the wake up call and a vegetarian breakfast. These choices are stored against the room number and do not change the building. That is configuration.
> 
> Each room also has its own lock. The master key sits in a safe and a guest's card opens only one door. If a card is lost one lock is reset and nothing else changes. That is per tenant encryption.
> 
> **Same building for everyone with different settings and different locks for each guest.**

---

## 2. What Tenants Can Configure

Separate what customers may change from what only your staff may change.

| Area | Examples | Who Changes It |
|---|---|---|
| Branding | Logo and colours and email sender | Tenant admin |
| Locale | Language and time zone and currency | Tenant admin |
| Workflow | Approval steps and slot length | Tenant admin |
| Features | Modules on or off by plan | Plan or support |
| Limits | Quotas and rate limits | Plan or support |
| Integrations | Webhook URLs and API credentials | Tenant admin |
| Data rules | Retention period and region | Support with approval |

The rule from the **Single-Tenant vs Multi-Tenant** topic applies here. Anything one customer needs should become a setting and never a code branch.

---

## 3. Layers of Settings

Storing every setting for every tenant would be wasteful. Most tenants use defaults. So settings are layered and a more specific level overrides a more general one.

| Level | Holds | Example |
|---|---|---|
| Platform default | Sensible value for everyone | Slot length 15 minutes |
| Plan | What each plan includes | Premium allows 25 users |
| Tenant | One customer's choices | Slot length 10 minutes |
| Branch or team | Sub groups inside a tenant | Surat branch uses Gujarati |
| User | Personal preference | Dark mode |

A **resolver** merges these levels for each request. Store only the differences so that changing a platform default reaches everyone who has not overridden it. Keep the merge order in one shared library so all services agree.

---

## 4. Storing and Delivering Settings

Settings are read on nearly every request. They must be fast and they must never block the product.

### 4.1 Where They Live

| Store | Good For | Note |
|---|---|---|
| Table in the main database | Small systems | One tenant_id and one JSON value |
| Configuration service | Many services | One API and one audit trail |
| Feature flag platform | Features and rollouts | LaunchDarkly or Flagsmith |
| Key value store | Very fast reads | etcd or Consul |

### 4.2 Keeping Copies Fresh

Services cache settings in memory. When a setting changes they need the new value.

| Approach | How It Works | Trade Off |
|---|---|---|
| Short lifetime | Cache for 60 seconds and reload | Simple with a small delay |
| Push on change | A message tells services to reload | Fast with more moving parts |
| Both | Push for speed and a lifetime as backup | Common in practice |

If the configuration service is down services must keep using their last known values. A settings outage should never stop the product. Ship sensible defaults with the code so that even a cold start works. The **Distributed Configuration** topic covers this in depth.

### 4.3 Settings and Feature Flags

A feature flag is usually short lived. It turns a new feature on for some tenants during a rollout and is removed later. A setting lasts for ever and belongs to the customer. Keeping the two apart stops old flags from piling up in your settings table.

### 4.4 Changing Settings Safely

- **Validate against a schema:** a slot length of minus 5 must be refused.
- **Keep versions:** every change can be viewed and undone.
- **Log who changed what:** support disputes end quickly with an audit trail.
- **Roll out carefully:** a change to a platform default affects everyone so try it on a few tenants first.
- **Limit custom logic:** a setting that holds a formula is really code and needs a sandbox.

---

## 5. Secrets per Tenant

Some settings are secret such as a tenant's WhatsApp token or a webhook signing secret. Treat them differently from ordinary settings.

- Keep them in a secrets manager or encrypt them under the tenant's key.
- Never return a stored secret through the API. Show only the last few characters.
- Never write them to logs.
- Let tenants rotate them without any downtime.

The **Secrets Management** topic explains these practices.

---

## 6. Levels of Encryption

Encryption at rest can be applied at several levels. Each protects against different threats.

| Level | How It Works | Protects Against | Does Not Protect Against |
|---|---|---|---|
| Disk or volume | The cloud encrypts the storage | Stolen disks | Any app or admin with access |
| Database | Transparent encryption by the engine | Stolen backups | Queries through a valid login |
| Application with one key | App encrypts fields | Database only leaks | A leak of that one key |
| Application per tenant | Each tenant has its own key | One key exposing everyone | Compromise of a running app |

With one shared key a single leak exposes every customer and you cannot remove one tenant's access alone. Per tenant keys limit the damage and allow the features in the next sections. The **Encryption at Rest and in Transit** topic explains the basics.

---

## 7. Envelope Encryption

Keeping thousands of keys inside a hardware security module is costly and slow. **Envelope encryption** solves this with two levels of keys.

![A key encryption key that never leaves the KMS wraps separate data keys for clinics A and B and C which are stored wrapped and each data key encrypts the records of its clinic](../images/tenant-configuration-and-encryption/keys.png)

*One master key protects many tenant data keys*

| Key | Lives In | Job |
|---|---|---|
| Key encryption key | Inside a KMS or HSM | Wraps data keys and never leaves |
| Data key | Stored wrapped beside the data | Encrypts the tenant's records with AES-256 |

### 7.1 Reading a Record

![The app reads the record and wrapped key of tenant 812 from the database then asks the KMS to unwrap the data key and receives the plain data key which it uses to decrypt in memory and caches for 5 minutes](../images/tenant-configuration-and-encryption/envelope.png)

*The app unwraps a data key and caches it briefly*

1. Read the ciphertext and the wrapped data key.
2. Send the wrapped key to the KMS and receive the plain key.
3. Decrypt the record in memory.
4. Keep the plain key in memory for a short time and never write it to disk.

Caching the data key matters a great deal. A KMS call takes about 5 to 10 ms and costs money. Without a cache every read would pay that price.

### 7.2 Creating a Key for a New Tenant

When a tenant signs up the provisioning flow asks the KMS for a fresh data key. The KMS returns it in two forms which are plain and wrapped. The service uses the plain copy and then throws it away. It stores only the wrapped copy with the tenant's record. AWS KMS offers this through its GenerateDataKey call. Nothing that sits on disk can be read without asking the KMS first and every such request appears in the KMS audit log.

---

## 8. Customer Managed Keys

Large customers often want control over their own keys. Several options exist.

| Model | Who Holds the Master Key | Control for the Customer |
|---|---|---|
| Provider managed | The SaaS vendor | None |
| BYOK | Customer key imported or held in a KMS the vendor can call | Can disable or rotate |
| HYOK | Key stays in the customer's own system | Strongest and most complex |

With BYOK the customer creates a key in their own cloud account and grants your service permission to use it. Revoking that permission means your app can no longer open the data key. Once cached keys expire the data becomes unreadable to you. This is why the Bhavnagar auditor was satisfied.

There is a cost. If the customer's key is deleted by mistake then the data is gone for ever. Your app also depends on their KMS staying available. Handle those failures clearly and show a useful message.

---

## 9. Key Rotation and Crypto Shredding

A key has a life cycle. It is created and used and replaced and finally destroyed. Two of those moments deserve a closer look.

### 9.1 Rotation

Keys should change regularly. Envelope encryption makes this cheap.

| What Rotates | Work Needed | Speed |
|---|---|---|
| Key encryption key | Rewrap each data key | Minutes |
| Data key | Re-encrypt the tenant's data | Hours or days |

Most systems rotate the master key once a year and leave old versions available for reading. Data keys are replaced only if one is exposed. A version number stored with each record tells the app which key to use.

### 9.2 Crypto Shredding

Deleting a tenant's data from every backup is very hard. If each tenant has its own key there is a neat answer. Destroy the key and every copy of that tenant's data becomes unreadable noise. This is called **crypto shredding**. The **Tenant Data Export and Deletion** topic shows where it fits.

### 9.3 What Encryption Takes Away

Encrypted fields cannot be searched or sorted by the database. A **blind index** stores a keyed hash of a value so that exact matches still work. Range queries and text search need other designs. So encrypt the fields that truly need it and not every column.

---

## 10. A Worked Example

Here is the Bhavnagar system in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** 400 decrypting requests a second on average or about 104 crore a month.
> - **Without a key cache:** at about ₹2.5 per 10,000 KMS calls the bill is about ₹2.6 lakh a month and each read waits about 8 ms.
> - **With a 5 minute cache:** 1,500 tenants at 12 calls an hour make about 1.3 crore calls a month. The bill falls to about ₹3,240.
> - **Design choice:** one KMS master key wraps 1,500 data keys. Only the hospital chains get a key of their own.
> - **Rotation:** rewrapping 1,500 data keys takes about 2 minutes.
> - **Revoke test:** the chain disables its key and within 5 minutes cached keys expire and reads fail with a clear message.
> - **Settings:** 70 code branches became 44 settings. Slot length now changes in about 1 minute.
> - **Settings cache:** a 60 second lifetime means about 25 lookups a second per server at the worst.
> - **Cost of the change:** about 6 engineer weeks and every encrypted field became harder to search.

| Measure | One Key and Code Branches | Per Tenant Keys and Settings |
|---|---|---|
| Damage from one leaked key | Every clinic | One clinic |
| Customer can revoke access | No | Yes for chains |
| Time to change a clinic's slot | A release | About 1 minute |
| Monthly KMS bill | Not used | About ₹3,240 with a cache |
| Delete one tenant from backups | Very hard | Crypto shredding |

---

## 11. Real World Examples

These products show the ideas in practice.

| Product | Approach |
|---|---|
| Salesforce Shield | Tenant secrets and a bring your own key option |
| Slack Enterprise Key Management | Customers control keys in their own AWS KMS |
| AWS KMS | Envelope encryption with GenerateDataKey |
| LaunchDarkly | Feature targeting for each tenant |
| Google Cloud External Key Manager | Keys held outside Google Cloud |

---

## 12. Common Mistakes

These mistakes are easy to make and costly to fix.

- **Tenant checks in code:** every customer request becomes a release.
- **Settings with no validation:** one bad value takes a tenant down.
- **No fallback:** a config outage stops the product.
- **One key for all tenants:** one leak exposes everyone.
- **One KMS key per tenant by default:** cost and API limits grow quickly.
- **No data key cache:** every read pays for a KMS call.
- **Storing plain keys on disk or in logs:** the encryption is then pointless.
- **Encrypting every column:** search and reports stop working.

---

## 13. Questions Interviewers Ask

These questions come up in SaaS and security rounds.

- **How do you customise behaviour per tenant?** Layered settings with defaults and plan values and tenant overrides.
- **How do services learn about a change?** A short cache lifetime and often a push message.
- **What if the config service fails?** Use the last known values and built in defaults.
- **What is envelope encryption?** A master key in a KMS wraps data keys that encrypt the data.
- **Why per tenant keys?** They limit the blast radius and allow customer control and crypto shredding.
- **What is BYOK?** The customer controls the master key and can revoke access.
- **How do you rotate keys cheaply?** Rotate the master key and rewrap data keys.
- **What is crypto shredding?** Destroying a key so that all copies of the data become unreadable.

> **Golden Rule**
> 
> Turn every customer difference into a setting and give every tenant its own lock. Keep the master key in a KMS and cache data keys briefly.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Configuration | Behaviour differs through settings |
| Layers | Platform then plan then tenant then user |
| Delivery | Cache with a push and last known values |
| Safety | Schema checks and versions and audit |
| Secrets | Secrets manager and never in logs |
| Per tenant keys | Limit the damage of a leak |
| Envelope | KMS master key wraps data keys |
| Key cache | Saves money and latency |
| BYOK | Customer can revoke access |
| Rotation | Rewrap data keys |
| Crypto shredding | Destroy the key to erase data |
| Trade off | Encrypted fields are hard to search |
