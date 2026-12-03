# Token Rotation and Revocation

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/token-rotation-and-revocation

A digital gold savings app in Ludhiana lets about 8 lakh users buy small amounts of gold every day. When a user logged in the server issued a JWT that stayed valid for 30 days. The app saved it on the phone and sent it with every request. It was simple and the servers never had to look anything up.

Then a fake gold offer spread on WhatsApp. People installed a cloned app from a link and it quietly copied their tokens to an attacker. Users noticed odd sell orders and changed their passwords. Nothing changed. The stolen tokens were still valid for weeks because the server checked only the signature and the expiry date. A password change did not touch them. Support could not log out a single user. The only option was to change the signing key which logged out all 8 lakh users at once.

Later a former developer's laptop was found to still hold a copy of that signing key. Rotating it was a nightmare because the key was baked into five services and nobody knew which tokens it had signed.

The team rebuilt token handling. Access tokens now last 10 minutes. A refresh token renews them and each refresh token works only once. If an old one is ever used again the whole chain is cancelled. Changing a password or pressing log out on all devices takes effect within seconds. Signing keys now have ids and rotate every 30 days with no downtime.

![A login creates an access token that lives 10 minutes and a refresh token that lives 30 days and is used once then rotating gives a fresh pair of tokens while reuse of an old refresh token is treated as theft and the whole family is revoked](../images/token-rotation-and-revocation/overview.png)

*Short access tokens and single use refresh tokens limit the damage of theft*

This topic explains **token rotation and revocation**. You will learn why long lived tokens are dangerous and how short access tokens with refresh tokens work. You will also learn how refresh token rotation detects theft and how to revoke tokens when stateless checks cannot. Finally you will see how to rotate signing keys and other secrets without downtime.

---

## 1. Two Different Problems

The words sound alike but they solve different problems.

| Term | Meaning | Why It Matters |
|---|---|---|
| Token rotation | Replacing a token with a new one regularly | A stolen token soon stops working |
| Revocation | Cancelling a token before it expires | React at once to logout or theft |
| Key rotation | Replacing the key that signs or encrypts tokens | Limits the damage of a leaked key |
| Secret rotation | Replacing passwords and API keys | Old copies in logs or laptops lose value |

> 💡 **Think of Office Visitor Passes**
> 
> A big office gives visitors a paper pass that is good for the day. A new one is printed each morning. If someone drops a pass in the car park a stranger can use it only until evening.
> 
> If security learns that a pass was stolen at noon they add its number to a list at the gate. The guard checks the list and turns the person away. Every few months the office also changes the hologram printed on all passes so that old forged passes stop working.
> 
> **Daily passes are rotation and the list at the gate is revocation. The new hologram is key rotation.**

---

## 2. Why Long Lived Tokens Are Dangerous

A bearer token works for whoever holds it. Like cash it does not check who is carrying it. Tokens get stolen in many ways.

- **Malware or a cloned app** reads storage on the device.
- **Cross site scripting** reads tokens kept in browser storage.
- **Logs** record full request headers by mistake.
- **Shared links** carry a token in the URL.
- **Lost phones and laptops** keep active sessions.

A self contained JWT is checked using only its signature and expiry. The server stores nothing so it cannot cancel one token. A JWT that lives 30 days gives an attacker 30 days. The **JWT** topic covers how these tokens are built.

---

## 3. Short Access Tokens and Refresh Tokens

The common answer splits one token into two with different jobs.

| Token | Lifetime | Sent To | Checked By |
|---|---|---|---|
| Access token | 5 to 15 minutes | Every API call | Signature and expiry with no lookup |
| Refresh token | Days to weeks | Only the auth server | A lookup in the token store |

APIs stay fast because access tokens need no database lookup. The auth server checks refresh tokens against a store so it can refuse them at any time. A stolen access token works for at most a few minutes. A stolen refresh token is the real prize so it needs extra protection.

### 3.1 Choosing Lifetimes

| Lifetime | Gain | Cost |
|---|---|---|
| Very short access token such as 2 minutes | Small theft window | Many refresh calls |
| Medium such as 10 minutes | Good balance | Changes take up to 10 minutes |
| Long such as 24 hours | Few refresh calls | Long theft window |

Banking and payment apps lean shorter. Content apps can be longer. Also set an **idle timeout** so that a refresh token not used for 7 days expires and an **absolute limit** such as 90 days after which the user must log in again.

---

## 4. Refresh Token Rotation

With rotation each refresh token can be used only once. Using it returns a new access token and a new refresh token. The old one is marked as used.

### 4.1 How It Detects Theft

If a used refresh token ever appears again then two parties hold copies. One of them is a thief. The server cannot tell which so it cancels every token in that chain. The chain is called a **token family**.

![The real user refreshes with token R1 and gets fresh tokens including R2 so R1 is now used then a thief refreshes with stolen R1 and the auth server sees R1 was already used and revokes R1 and R2 and rejects the thief and when the user later refreshes with R2 it is rejected and the user logs in again](../images/token-rotation-and-revocation/reuse.png)

*Reuse of a spent refresh token cancels the whole family*

The real user is asked to log in again which is a small cost. The thief loses access completely. OAuth 2.0 security best practice recommends rotation for refresh tokens given to public clients such as mobile apps and single page apps. Auth0 and Okta and other providers support it.

### 4.2 Handling Races

A phone on a poor network may send a refresh and lose the reply. It then retries with the same token and looks like a thief. Many systems allow a short grace period of a few seconds in which the last used token returns the same new pair. Keep that window short.

### 4.3 Storing Refresh Tokens

- **Store a hash and not the token:** a leaked database then holds no usable tokens.
- **Record the family and device:** users can see and end each session.
- **On mobile:** keep tokens in the iOS Keychain or Android Keystore.
- **On the web:** use an HttpOnly and Secure and SameSite cookie so scripts cannot read it.

---

## 5. Revoking Tokens

Some events need an immediate stop.

| Event | What to Revoke |
|---|---|
| User logs out | That session's refresh token |
| Log out of all devices | Every refresh token family for the user |
| Password change | All other sessions |
| Account suspended | All tokens for the user |
| Suspected theft | The affected family or all sessions |
| Permission removed | Tokens that carry the old role |

### 5.1 Ways to Revoke Access Tokens

Revoking a refresh token stops new access tokens but the current access token still works until it expires. When minutes matter there are a few options.

| Method | How It Works | Trade Off |
|---|---|---|
| Wait for expiry | Access token dies in 10 minutes | Simple but slow |
| Deny list | Store revoked token ids until they expire | A fast lookup on each call |
| Version number | Each user has a token version and old versions fail | One small lookup per user |
| Introspection | Ask the auth server about every token | Accurate but adds a call |
| Opaque tokens | Random strings checked in a session store | Always revocable but stateful |

The version approach is neat. Store a small number per user such as token_version 7 in Redis. Each access token carries the version it was issued with. A password change raises the number to 8 and all older tokens fail at once. The check is one cached lookup.

A deny list stays small because entries can be deleted when the token would have expired anyway. Each token needs a unique id called jti for such a list. The **Session vs Token Based Authentication** topic compares these trade offs.

---

## 6. Rotating Signing Keys

Tokens are signed with a private key. If that key leaks an attacker can create valid tokens for any user. Keys must rotate regularly and quickly after any suspected leak.

### 6.1 Key Ids and JWKS

Every token header carries a **kid** which names the key that signed it. Services fetch public keys from a **JWKS** endpoint which lists all currently valid keys. To verify a token a service looks up the key with the matching kid.

### 6.2 Rotation Without Downtime

![Key k2 is published in the JWKS on 29 January while k1 still signs then from 31 January k2 signs new tokens and k1 only verifies then on 2 February old k1 tokens have expired and k1 is removed and the cycle repeats with k3 on 2 March](../images/token-rotation-and-revocation/keys.png)

*Old and new keys overlap so no token fails during rotation*

1. Create key k2 and publish its public part in the JWKS before using it.
2. Wait until every service has refreshed its JWKS cache.
3. Start signing new tokens with k2.
4. Keep k1 in the JWKS until tokens signed with it have expired.
5. Remove k1.

With 10 minute access tokens k1 can be removed soon after the changeover. Refresh tokens are usually checked in the store and not by signature so they are not affected. Keep private keys in a KMS or HSM so that they never sit on a laptop. The **Secrets Management** topic covers key storage.

### 6.3 Emergency Rotation

If a key leaks you cannot wait for normal overlap. Remove the leaked key from the JWKS at once. Every token it signed fails and users must refresh or log in again. Practise this before you need it.

---

## 7. Rotating Other Secrets

API keys and database passwords and webhook secrets need the same care.

- **Support two at once:** accept both old and new during a changeover.
- **Automate:** AWS Secrets Manager and Vault can rotate database passwords on a schedule.
- **Prefer short lived credentials:** dynamic database logins from Vault last hours.
- **Prefer workload identity:** cloud roles remove static keys entirely.
- **Rotate after people leave:** anyone who could read a secret makes it suspect.

The **Principle of Least Privilege** topic explains why short lived credentials limit damage.

---

## 8. Binding Tokens to a Client

Rotation shortens the window. Binding makes a stolen token useless outside its device.

| Method | How It Works |
|---|---|
| DPoP | The client proves it holds a private key with each request |
| Mutual TLS binding | The token is tied to a client certificate |
| Device checks | Refresh is tied to a device id and app attestation |

DPoP is defined in RFC 9449 and is growing in use for mobile and single page apps. A thief who copies the token cannot sign the proof because the private key stays in the device's secure storage.

---

## 9. A Worked Example

Here is the Ludhiana app in numbers.

> 💡 **Dry Run**
> 
> - **Before:** 30 day JWTs and no way to revoke one. About 4,000 stolen tokens stayed valid for weeks.
> - **After:** access tokens last 10 minutes and refresh tokens last 30 days and rotate on each use.
> - **Refresh load:** 2 lakh active users at a time refresh every 10 minutes. That is about 333 refresh calls a second.
> - **Store:** each refresh token row is about 200 bytes. 8 lakh users with 2 devices each need about 320 MB.
> - **Version check:** one Redis lookup of under 1 ms per API call.
> - **Password change:** raising the version stops all old access tokens at once.
> - **Theft caught:** about 120 reuse events a month. Each one revokes a family and asks the user to log in.
> - **False alarms:** a 5 second grace window cut alarms from flaky networks by about 90 percent.
> - **Key rotation:** every 30 days with a 2 day overlap and no user logged out.

| Measure | Before | After |
|---|---|---|
| Window for a stolen access token | 30 days | 10 minutes |
| Log out one user | Impossible | Within seconds |
| Stolen refresh token reuse | Unseen | Detected and revoked |
| Signing key rotation | Logged out everyone | No downtime |
| Extra cost | None | About 333 refresh calls a second |

---

## 10. Real World Examples

These products and standards show the approach.

| Example | Practice |
|---|---|
| Auth0 and Okta | Refresh token rotation with reuse detection |
| Google OAuth | Short access tokens with refresh tokens that can be revoked |
| AWS STS | Temporary credentials that expire within hours |
| GitHub | Scans for leaked tokens and revokes them automatically |
| OAuth 2.0 RFC 7009 | Defines a standard token revocation endpoint |

---

## 11. Common Mistakes

These mistakes keep stolen tokens alive.

- **Long lived access tokens:** theft lasts for weeks.
- **No revocation path:** password changes do nothing.
- **Reusable refresh tokens:** theft is never noticed.
- **Plain refresh tokens in the database:** a leak exposes every session.
- **Tokens in localStorage:** any script on the page can read them.
- **Tokens in URLs or logs:** they spread far beyond the user.
- **No key id:** rotating a key breaks every token at once.
- **Signing keys on laptops:** a lost machine means a full rotation.

---

## 12. Questions Interviewers Ask

These questions come up in authentication designs.

- **Why are access tokens short lived?** A stolen token stops working within minutes.
- **What is a refresh token?** A longer lived token used only to get new access tokens.
- **What is refresh token rotation?** Each refresh token works once and returns a new one.
- **How does rotation detect theft?** Reuse of a spent token cancels the whole family.
- **How do you revoke a JWT early?** A deny list by jti or a per user version or introspection.
- **How do you rotate signing keys safely?** Publish the new key first and keep the old one until its tokens expire.
- **Where should a web app store tokens?** In HttpOnly and Secure cookies and not in localStorage.
- **What is DPoP?** Binding a token to a key held by the client.

> **Golden Rule**
> 
> Assume every token will be stolen one day. Make it expire soon and make sure you can cancel it at once and rotate the keys behind it without logging everyone out.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Rotation | Replace tokens often |
| Revocation | Cancel before expiry |
| Access token | Minutes and no lookup |
| Refresh token | Days and checked in a store |
| Single use | Each refresh returns a new one |
| Reuse | Revoke the whole family |
| Grace window | A few seconds for retries |
| Early revoke | Deny list or token version |
| Signing keys | kid and JWKS with overlap |
| Storage | Hashes in the database and Keychain on phones |
| Web storage | HttpOnly cookies |
| Binding | DPoP or mutual TLS |
