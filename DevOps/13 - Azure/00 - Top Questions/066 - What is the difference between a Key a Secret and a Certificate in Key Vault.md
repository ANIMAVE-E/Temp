# What is the difference between a Key a Secret and a Certificate in Key Vault

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-a-key-a-secret-and-a-certificate-in-key-vault

#### **Interviewer:**

What is the difference between a Key a Secret and a Certificate in Key Vault?

#### **Himanshu:**

A Key is a cryptographic key used for operations like encryption and signing that never leaves the vault's protected boundary.

A Secret is any arbitrary sensitive value like a connection string while a Certificate manages TLS certificates including their private keys.

#### **Interviewer:**

Why does a Key specifically never leaving the vault matter compared to how a Secret is typically retrieved and used?

#### **Himanshu:**

- Cryptographic operations happen inside the vault itself so the raw key material is never directly exposed
- A Secret by contrast is retrieved as plain text for the application to use directly in its own logic
- That distinction reflects distinctly different security models suited to different kinds of sensitive data

#### **Interviewer:**

What would be a good example of something that belongs as a Secret rather than being stored as a Key or Certificate?

#### **Himanshu:**

A database connection string or an API key from a third party service fits the Secret category well.

Neither of those values involves a cryptographic operation the way a Key does or the certificate specific structure a Certificate has.

#### **Interviewer:**

Would you ever store a raw private key as a Secret rather than using Key Vault's dedicated Key or Certificate object type?

#### **Himanshu:**

No that would bypass the stronger protection Key Vault's dedicated Key type provides for cryptographic material specifically.

Using the right object type for each kind of sensitive data ensures it gets the protection model specifically designed for it.

#### **Interviewer:**

Have you had to correct a design that stored the wrong type of sensitive data in the wrong Key Vault object type?

#### **Himanshu:**

Yes a team had stored a private key as a plain Secret rather than using the dedicated Key object type meant for that purpose.

Migrating it to a proper Key object gave it the stronger protection model that raw cryptographic material truly needs.

It reinforced why understanding these distinct object types matters rather than treating Key Vault as one generic storage bucket.
