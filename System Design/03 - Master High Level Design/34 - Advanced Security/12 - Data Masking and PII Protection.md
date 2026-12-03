# Data Masking and PII Protection

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/data-masking-and-pii

A furniture e-commerce company in Thrissur sells sofas and beds across Kerala. A contractor building a new feature asked for a copy of the production database to test with. The team gave a full dump on a shared drive. It held 3 lakh customers with names and phone numbers and home addresses and some Aadhaar numbers collected for EMI loans.

Months later the contractor's laptop was stolen from a train. The dump was not encrypted. At the same time the team found that support agents could see full card details and Aadhaar numbers on their screens though they never needed them. Application logs stored full phone numbers and addresses in plain text and those logs were shipped to a third party tool. Analysts had a copy of the customer table with real names to build sales reports.

The company had personal data in at least seven places when only one needed it. It had to report the breach and tell every customer.

The team rebuilt the way personal data moved through the company. Real values now live in one token vault. Support agents see masked numbers. Logs remove personal fields before writing. Analysts work with hashed ids. Test databases are filled with fake but realistic data. A second stolen laptop would have held nothing of value.

![A phone number 9846012345 is masked for agents as 98xxxxxx45 and tokenized for storage as tok_7f3a9c and hashed for analytics as a long hash value](../images/data-masking-and-pii/overview.png)

*One value takes different safe forms for different uses*

This topic explains **data masking and PII protection**. You will learn what counts as personal data and why minimising it matters. You will also learn the main techniques of masking and tokenization and hashing and encryption and when to use each one. Finally you will see how to keep personal data out of logs and test systems and analytics.

---

## 1. What Is PII?

**Personally identifiable information** or PII is any data that can identify a person directly or when combined with other data. India's Digital Personal Data Protection Act of 2023 calls it personal data and applies to any data about an identifiable individual.

| Kind | Examples | Risk |
|---|---|---|
| Direct identifiers | Name and phone and email and Aadhaar and PAN | Identify a person on their own |
| Quasi identifiers | Pin code and birth date and gender and job | Identify a person when combined |
| Sensitive data | Health and finance and biometrics and religion | Serious harm if leaked |
| Online identifiers | IP address and device id and cookies | Track a person across visits |

Quasi identifiers are easy to overlook. Studies have shown that a pin code with a birth date and gender can identify a large share of a population. Removing only names is not enough to make data anonymous.

> 💡 **Think of a Post Office Counter**
> 
> A clerk handing over a parcel needs to see the name and check an ID. The clerk does not need to keep a photocopy of every customer's Aadhaar card in a drawer.
> 
> The sorting staff need only the pin code. The manager counting parcels per area needs only totals. Each person sees exactly what their job needs and nothing more.
> 
> **PII protection works the same way. Show each person and system only the part of the data their job needs.**

---

## 2. Start by Collecting Less

The safest personal data is data you never collected or have already deleted. This idea is called **data minimisation** and it is a core principle of the DPDP Act and of GDPR.

- **Ask why:** collect each field only for a clear purpose.
- **Collect the least:** a birth year may be enough instead of a full date.
- **Avoid sensitive fields:** verify Aadhaar through an approved provider instead of storing the number.
- **Delete on time:** remove data when its purpose ends.
- **Map your data:** know every place personal data lives.

Each field you avoid storing is one you never have to protect or report on. The **Data Retention and Lifecycle Policies** topic covers deletion rules.

---

## 3. Techniques for Protecting Data

When you must keep personal data there are several ways to protect it. Each fits a different use.

| Technique | What It Does | Reversible | Good For |
|---|---|---|---|
| Masking | Hides part of a value on display | Not from the masked view | Support screens and receipts |
| Tokenization | Replaces a value with a random token | Yes through a vault | Storing card or Aadhaar references |
| Encryption | Scrambles data with a key | Yes with the key | Data at rest and in transit |
| Hashing | Turns a value into a fixed digest | No | Matching and joining without the value |
| Pseudonymisation | Replaces identifiers with consistent ids | Only with a separate key | Analytics and research |
| Anonymisation | Removes the link to a person entirely | No | Public or shared datasets |
| Synthetic data | Fake data with the same shape | Nothing to reverse | Testing and demos |

---

## 4. Masking

Masking shows only a fragment so a person can confirm a value without seeing all of it.

| Field | Masked Form | Who Sees It |
|---|---|---|
| Phone | 98xxxxxx45 | Support agents |
| Card | Last four digits 4821 only | Customers and agents |
| Email | an***@gmail.com | Support agents |
| Aadhaar | Last four digits 9012 only | Loan officers |
| Address | City and pin code only | Delivery partners before pickup |

### 4.1 Static and Dynamic Masking

- **Static masking** changes the data itself in a copy such as a test database.
- **Dynamic masking** leaves stored data alone and masks it when shown based on the viewer's role.

Dynamic masking can live in the application or in the database. SQL Server and Snowflake and others offer column masking policies that show masked values unless the user has a special role. Always mask on the server. Masking only in the browser still sends the full value over the network where it can be read.

---

## 5. Tokenization

Tokenization replaces a sensitive value with a random token that has no meaning on its own. The real value is kept in a secure **token vault**. Most systems store and pass around only the token.

![The order service asks the token vault to tokenize phone 9846012345 and receives tok_7f3a9c and stores only the token then later asks to detokenize it for delivery and the vault checks the caller is allowed and logs the request and returns the real phone which the order service sends to the courier API](../images/data-masking-and-pii/vault.png)

*Only the vault holds real values and every lookup is checked*

### 5.1 Why It Helps

- **Small blast radius:** a leaked order database holds only meaningless tokens.
- **Smaller audit scope:** card rules under PCI DSS apply mainly to the vault and not every system.
- **Central control:** one place decides who may see real values and records each request.

Payment networks use tokens heavily. RBI rules since 2022 stop Indian merchants from storing card numbers. Card networks give merchants tokens that work only for that merchant. This is called **card on file tokenization**.

### 5.2 Format Preserving Tokens

Some systems need a token that looks like the original such as a 10 digit phone shaped value. Format preserving tokens or format preserving encryption keep the shape so old systems keep working. They add complexity so use them only when needed.

---

## 6. Hashing and Pseudonymisation

Hashing turns a value into a fixed string. The same input always gives the same output so analysts can count unique users or join tables without seeing phone numbers.

Plain hashing of phone numbers is weak. India has only about 400 crore possible mobile numbers so an attacker can hash all of them and reverse any hash in minutes. Use a **keyed hash** such as HMAC with a secret key that analysts never see. Without the key the hashes cannot be reversed by guessing.

**Pseudonymised** data is still personal data under the law because someone with the key can link it back. It reduces risk but does not remove legal duties. Truly **anonymised** data is outside most privacy laws but is hard to achieve. Techniques such as k-anonymity and differential privacy help when data must be shared widely.

---

## 7. Keeping PII Out of Logs

Logs are one of the most common places personal data leaks. They are copied to many tools and kept by many vendors.

- **Log ids and not values:** write customer 4412 and not the name or phone.
- **Redact automatically:** a logging filter removes known fields such as phone and email and card.
- **Scan for patterns:** detect strings that look like card numbers or Aadhaar and mask them.
- **Never log request bodies blindly:** forms carry passwords and personal details.
- **Check third party tools:** error trackers and session replay tools can capture inputs.

Session replay tools deserve special care. They record what users type unless configured to mask inputs. The **Logging Best Practices** and **Synthetic vs Real User Monitoring** topics touch on both risks.

---

## 8. Test and Analytics Copies

Copies of production data spread personal data far beyond the systems that need it.

![Production holds real data in a vault while support screens show a masked view and logs are redacted and analytics use hashed ids and test copies use fake data and model training uses no direct identifiers](../images/data-masking-and-pii/flow.png)

*Each place gets only the form of the data it needs*

### 8.1 Test Data

| Approach | How It Works | Trade Off |
|---|---|---|
| Masked copy | Copy production and replace personal fields | Realistic but must be done right every time |
| Synthetic data | Generate fake records with tools such as Faker | Safe but may miss edge cases |
| Subset and mask | Take a small slice and mask it | Smaller and faster to refresh |

Masking a copy must keep data useful. Fake phones should still have 10 digits. The same customer should keep the same fake name across tables so joins still work. This is called **consistent masking**.

### 8.2 Analytics and AI

Analysts rarely need names. Give them hashed or pseudonymised ids and coarse fields such as city instead of full address. When personal data feeds AI models remove direct identifiers first and check that the model does not memorise and repeat them.

---

## 9. Laws and Rules in India

Several rules shape how Indian companies handle personal data.

| Rule | Key Points |
|---|---|
| DPDP Act 2023 | Consent and purpose limits and data principal rights and breach reporting and heavy penalties |
| RBI card rules | Merchants may not store card numbers and must use tokens |
| Aadhaar rules | Store Aadhaar numbers only in approved vaults and show masked forms |
| CERT-In directions | Report certain cyber incidents within 6 hours |
| PCI DSS | Card data security standard for anyone handling cards |

Penalties under the DPDP Act can reach ₹250 crore for failing to protect personal data. The **Encryption at Rest and in Transit** topic covers another layer of protection that these rules expect.

---

## 10. A Worked Example

Here is the Thrissur company before and after.

> 💡 **Dry Run**
> 
> - **Before:** personal data in 7 places including a test dump and logs and an analyst copy.
> - **Breach:** 3 lakh customers in a stolen unencrypted dump.
> - **Vault:** phones and addresses and Aadhaar references now live in one token vault.
> - **Tokens:** 3 lakh customers produce about 9 lakh tokens in about 2 hours of migration.
> - **Detokenize calls:** about 20,000 a day for deliveries and each one is logged.
> - **Support:** 60 agents see masked phones and addresses. Full values need a reason and a manager.
> - **Logs:** a redaction filter removes about 40 lakh personal fields a day before shipping.
> - **Tests:** a nightly job builds a 10 percent subset with consistent fake values.
> - **Analytics:** customer ids are HMAC hashes and addresses become pin codes.

| Measure | Before | After |
|---|---|---|
| Places holding real PII | 7 | 1 vault plus the order flow |
| Agents seeing full Aadhaar | 60 | 0 |
| PII in logs | Plain text | Redacted |
| Test data | Real production dump | Consistent fake data |
| Value of a stolen laptop | 3 lakh records | Nothing useful |

---

## 11. Real World Examples

Many large systems use these patterns.

| Example | Practice |
|---|---|
| Indian card networks | Merchant specific tokens replace stored card numbers |
| UIDAI | Aadhaar data vaults and virtual ids instead of real numbers |
| Stripe | Card data stays in Stripe and merchants hold tokens |
| Google Cloud DLP | Finds and masks personal data in text and tables |
| Snowflake | Dynamic masking policies on columns |

---

## 12. Common Mistakes

These mistakes spread personal data quietly.

- **Copying production to test:** every developer laptop becomes a risk.
- **Masking only in the browser:** full values still travel over the network.
- **Plain hashes of phone numbers:** easy to reverse by guessing.
- **Personal data in logs:** copied to many tools and vendors.
- **Removing names and calling it anonymous:** quasi identifiers still reveal people.
- **Collecting fields just in case:** more data means more risk.
- **Unlogged detokenization:** nobody knows who saw real values.
- **Session replay without masking:** it records what users type.

---

## 13. Questions Interviewers Ask

These questions come up in privacy and security designs.

- **What is PII?** Data that can identify a person directly or when combined.
- **What is data minimisation?** Collecting and keeping only what a purpose needs.
- **What is the difference between masking and tokenization?** Masking hides part of a value while tokenization replaces it with a random reference.
- **Why not just hash phone numbers?** The space is small so hashes can be reversed. Use a keyed hash.
- **Is pseudonymised data anonymous?** No. It can be linked back with the key.
- **How do you keep PII out of logs?** Log ids and redact known fields automatically.
- **How do you get realistic test data?** Synthetic data or consistent masking of a subset.
- **Why do Indian merchants use card tokens?** RBI rules forbid storing card numbers.

> **Golden Rule**
> 
> Collect less and keep the real values in one guarded place. Everywhere else should see only a mask or a token or a hash.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| PII | Data that identifies a person |
| Quasi identifiers | Harmless alone but revealing together |
| Minimisation | Collect less and delete on time |
| Masking | Hide part of a value |
| Dynamic masking | By role on the server |
| Tokenization | Random token and a vault |
| Hashing | HMAC with a secret key |
| Pseudonymised | Still personal data |
| Logs | Ids not values and redaction |
| Test data | Synthetic or consistently masked |
| India | DPDP Act and RBI card tokens |
| Goal | Each system sees only what it needs |
