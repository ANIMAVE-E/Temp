# API Keys

*Master High Level Design › API Security*

Source: https://algorithmxlr8.io/hld/api-keys

A shipment tracking API company in Rewa serves about 1,400 online sellers across central India. Sellers call its API from their servers to create shipping labels and track parcels. Each seller gets an API key.

One evening a seller's developer pushed code to a public GitHub repository. The API key was written inside a config file. Within six minutes a bot scanning GitHub found it. Over the next night the key made about two lakh calls and created 3,100 fake shipping labels. The courier partners billed about ₹1.8 lakh for pickups that never happened. The company could not even tell which key was leaked at first because keys were plain random strings stored as plain text with full permissions.

The team redesigned their **API keys**. Keys now carry a company prefix so scanners can spot them. They are stored only as hashes and shown once. Each key has scopes and its own rate limit. Keys can be rotated without downtime. When a key leaks now GitHub alerts the company within minutes and the key is revoked automatically.

![The seller server sends the key in the Authorization header to the API gateway which looks up the hash of the key in the key store holding hashes and scopes and if the key is valid and within its rate limit the request goes to the tracking service while an unknown or revoked key is rejected with 401](../images/api-keys/overview.png)

*The gateway checks every key against stored hashes and limits*

This topic explains **API keys**. You will learn what an API key really proves and when it is the right tool. You will also learn how to design and store and send keys safely. Finally you will see how scopes and rotation and leak detection limit the damage when a key escapes.

---

## 1. What an API Key Is

An API key is a long secret string that identifies the **calling application or account**. The client sends it with every request and the server looks it up.

| Aspect | API Key | OAuth Access Token |
|---|---|---|
| Identifies | An app or account | A user and an app together |
| Lifetime | Long until revoked | Short such as one hour |
| Obtained by | Copying from a dashboard | A login and consent flow |
| User consent | None | Yes |
| Best for | Server to server calls and usage tracking | Acting on behalf of a user |

Keys are simple. That is their strength and their weakness. Anyone holding the string can act as that account until the key is revoked.

### 1.1 Signing Requests

High value APIs often go one step further. The client keeps a secret and uses it to sign each request with HMAC. The signature covers the method and path and body and a timestamp. The secret itself never travels over the network and an old request cannot be replayed after a few minutes. AWS Signature Version 4 works this way.

> 💡 **Think of a Society Gate Card**
> 
> A housing society gives each flat a plastic gate card. Tap it at the gate and the barrier opens. The guard does not check who is holding the card. He only checks that the card belongs to a flat.
> 
> If someone drops a card on the road anyone can enter until the flat owner reports it. Smart societies print the flat number on the card so a found card can be returned and they let owners block a card instantly from an app.
> 
> **An API key is that gate card. It identifies the flat and not the person so it must be easy to recognise and quick to block.**

---

## 2. When API Keys Fit

Keys are a good choice in some places and a poor one in others.

| Use Case | Fit | Reason |
|---|---|---|
| Seller server calling a tracking API | Good | Machine to machine with no user present |
| Public data API such as weather | Good | Mainly for metering and rate limits |
| Browser maps widget | Good with restrictions | The key is public so limit it by domain |
| Mobile app acting for a user | Poor alone | Use OAuth or OpenID Connect for the user |
| Moving money | Poor alone | Add signatures and stronger checks |

For user identity use the flows in the **OpenID Connect** and **OAuth / OAuth2** topics. For calls between your own services the **Service-to-Service Authentication** topic describes stronger options such as mutual TLS.

---

## 3. Designing the Key

A well designed key is easy to recognise and impossible to guess.

![A key is made of the company prefix rwt and the environment live and 32 random characters giving about 190 bits of randomness and a 6 character checksum that catches typos and fake keys](../images/api-keys/anatomy.png)

*A prefix makes a key easy to spot and the random part makes it impossible to guess*

- **Prefix:** a short company marker such as rwt. Leak scanners and support staff can recognise the key at a glance.
- **Environment:** live or test so a test key can never create real labels.
- **Randomness:** at least 128 bits from a secure random generator. Never derive a key from the account id or time.
- **Checksum:** a few characters computed from the rest. Scanners can reject random strings that only look like keys.

Stripe uses prefixes such as sk_live for secret keys. GitHub tokens start with ghp and include a checksum. Both choices make leaked keys much easier to find automatically.

---

## 4. Storing Keys Safely

Treat keys like passwords on the server side.

1. Generate the key and show it to the user **once**.
2. Store a SHA-256 hash of the key and never the key itself.
3. Store the prefix and last four characters separately so the dashboard can show which key is which.
4. On each request hash the incoming key and look up the hash.
5. Never write full keys to logs or error messages or analytics.

A fast hash such as SHA-256 is fine here even though passwords need slow hashes such as bcrypt. Passwords are short and guessable so attackers try millions of them. A key with 190 random bits cannot be guessed so speed does not help an attacker. The **Encryption at Rest and in Transit** topic covers the wider storage picture.

### 4.1 Fast Lookups

Hashing and a database lookup on every call can add up at high traffic. Most gateways cache the mapping from key hash to account and scopes for about a minute. Revocation must then clear that cache entry at once or a revoked key keeps working until the entry expires.

---

## 5. Sending Keys

How the client sends the key matters as much as how the server stores it.

| Method | Verdict | Reason |
|---|---|---|
| Authorization header with Bearer | Recommended | Standard and rarely logged |
| Custom header such as X-API-Key | Fine | Common and clear |
| Query string in the URL | Avoid | URLs end up in logs and browser history and proxies |
| Inside the request body | Avoid | Not all requests have a body |

Always require HTTPS. A key sent over plain HTTP can be read by anyone on the network path.

---

## 6. Scopes and Restrictions

A leaked key should be able to do as little as possible.

- **Scopes:** a read only key can track parcels but cannot create labels.
- **Restricted keys:** keys limited to a few endpoints for a single integration.
- **IP allowlists:** the key works only from the seller's server addresses.
- **Domain restrictions:** browser keys work only from the seller's website.
- **Per key rate limits:** such as 20 requests a second and 5,000 labels a day.
- **Expiry:** optional end dates for keys given to contractors.

Per key limits also protect the platform from bugs in a seller's code. The **Rate Limiting** and **API Quotas and Usage-Based Limits** topics explain how such limits are enforced.

---

## 7. Rotation and Revocation

Every key should be replaceable without downtime.

![A timeline shows the old key used by all servers for the first week and then kept in a grace period for six more days while the new key is rolled out from day four and used by all servers from day eight](../images/api-keys/rotation.png)

*Two keys overlap so servers can switch without downtime*

1. Create a second key while the first still works.
2. Deploy the new key to every server.
3. Watch the last used time of the old key.
4. Revoke the old key when it has not been used for a few days.

Allow at least two active keys per account so this overlap is possible. Show the last used time and IP in the dashboard. A key that has not been used for 90 days is a good candidate for removal.

---

## 8. Leak Detection

Keys leak through public repositories and screenshots and support tickets. Detecting leaks quickly matters more than hoping they never happen.

- **GitHub secret scanning partner programme:** GitHub scans public pushes for registered key patterns and notifies the key issuer.
- **Automatic revocation:** on a confirmed leak revoke the key and email the account owner.
- **Anomaly alerts:** sudden traffic from new countries or new IP ranges.
- **Pre commit hooks:** tools such as gitleaks stop developers from committing keys.

When a leak is reported the response should be quick and calm. Revoke the key and create a replacement. Tell the account owner which key leaked and where it was found. Review the calls made with the key since the leak and reverse any fake actions such as unused labels.

This is where the prefix and checksum pay off. Without them scanners cannot tell your key from any other random string.

---

## 9. Publishable and Secret Keys

Some keys must live in browsers or mobile apps where anyone can read them.

| Key Type | Where It Lives | What It Can Do |
|---|---|---|
| Publishable key | Browser or mobile app | Only safe actions such as creating a payment form |
| Secret key | Server only | Everything the account allows |
| Restricted key | A single integration | A small set of chosen actions |

Assume anyone can read a key shipped inside an app. Limit it by domain or app signature and give it the smallest possible scope. Stripe follows this model with publishable keys for browsers and secret keys for servers.

---

## 10. A Worked Example

Here is the Rewa tracking API after the change.

> 💡 **Dry Run**
> 
> - **Accounts:** about 1,400 sellers making about 6 million calls a day.
> - **Before:** one leaked plain key made about two lakh calls and 3,100 fake labels costing about ₹1.8 lakh.
> - **Format:** rwt_live or rwt_test then 32 random characters then a checksum.
> - **Storage:** SHA-256 hashes with prefix and last four characters for display.
> - **Scopes:** track only or labels and track. About 60 percent of sellers now use track only keys.
> - **Limits:** 20 requests a second and 5,000 labels a day per key unless raised by support.
> - **Leak handling:** registered with GitHub secret scanning. A leaked key is revoked in about 3 minutes.
> - **Lookup cost:** hash plus a cached lookup adds about 1 ms per call.
> - **Result:** two later leaks were revoked before any fake label was created.

| Measure | Old Keys | New Keys |
|---|---|---|
| Storage | Plain text | SHA-256 hash |
| Time to revoke a leak | Hours after the bill arrived | About 3 minutes |
| Damage from a leaked key | Full account | Limited by scope and rate |
| Downtime to rotate | Required | None |

---

## 11. Real World Examples

Major APIs share these practices.

| Example | Practice |
|---|---|
| Stripe | Prefixed publishable and secret and restricted keys |
| GitHub | Prefixed tokens with checksums and a secret scanning programme |
| Google Maps Platform | Browser keys restricted by website and API |
| AWS | Access keys with last used tracking and rotation guidance |
| Twilio and SendGrid | Scoped keys for sending only |

---

## 12. Common Mistakes

These mistakes turn a small leak into a large bill.

- **Storing keys in plain text:** a database leak exposes every account.
- **Keys in URLs:** they spread through logs and proxies.
- **One key with full power:** a leak gives away everything.
- **No prefix:** scanners cannot find your leaked keys.
- **Only one key per account:** rotation means downtime so nobody rotates.
- **Secret keys in mobile apps:** anyone can extract them.
- **Using keys as user identity:** keys say which account and not which person.

---

## 13. Questions Interviewers Ask

API keys come up in public API design questions.

- **What does an API key identify?** The calling app or account and not a user.
- **How should keys be stored?** As hashes with only a prefix and last characters kept for display.
- **Why is a fast hash acceptable?** Keys have high randomness so guessing is impossible.
- **Where should a client send the key?** In a header over HTTPS and never in the URL.
- **How do you limit damage from a leak?** Scopes and IP or domain limits and per key rate limits.
- **How do you rotate without downtime?** Allow two active keys and watch last used times.
- **Why add a prefix?** So secret scanners and humans recognise leaked keys.
- **When are keys the wrong tool?** When you need to know which user is acting.

> **Golden Rule**
> 
> Give every key a recognisable prefix and store only its hash. Keep each key as weak as its job allows and make rotation and revocation a two minute task.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Identifies | App or account and not a user |
| Format | Prefix and environment and randomness and checksum |
| Randomness | At least 128 bits |
| Storage | SHA-256 hash and show once |
| Transport | Header over HTTPS |
| Never | In URLs or logs |
| Scopes | Read only where possible |
| Restrictions | IP and domain and rate limits |
| Rotation | Two active keys and last used time |
| Leaks | Secret scanning and auto revoke |
| Public keys | Publishable with tiny scope |
| User identity | Use OAuth or OpenID Connect |
