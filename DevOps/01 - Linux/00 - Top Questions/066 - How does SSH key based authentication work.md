# How does SSH key based authentication work

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-ssh-key-based-authentication-work

#### **Interviewer:**

How does SSH key based authentication work?

#### **Himanshu:**

You have a key pair and private and public.

The public key goes on the server and inside authorized_keys.

The private key stays with you and it never leaves your machine at all.

#### **Interviewer:**

How does the server verify you without ever seeing the private key?

#### **Himanshu:**

It challenges your client to prove it has the matching private key and using public key cryptography.

Neither the password and nor the private key itself and ever crosses the network at any point.

#### **Interviewer:**

What happens during that challenge step and at a high level?

#### **Himanshu:**

The server encrypts a random value using your public key and sends it over.

Only your matching private key can decrypt that value correctly.

Proving you were able to decrypt it proves you own the matching private key and without that key ever having to be transmitted anywhere.

#### **Interviewer:**

Should the private key itself be protected with a passphrase too?

#### **Himanshu:**

Ideally and yes.

If someone steals your laptop and a passphrase on the key is the last line of defense before they can use it to authenticate as you.

Without a passphrase and anyone with a copy of that private key file can log in immediately and with nothing else standing in their way.

#### **Interviewer:**

What key types are commonly used today and does it matter which one you pick?

#### **Himanshu:**

RSA has been the traditional default for a long time.

Ed25519 is newer and generally preferred now. Since it is faster and uses much shorter keys for an equivalent level of security.

Either works fine in practice. But ed25519 is what I would generate for a new key today. Unless something specifically required RSA for compatibility reasons.
