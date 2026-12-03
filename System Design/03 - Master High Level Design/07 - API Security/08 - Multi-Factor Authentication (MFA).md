# Multi-Factor Authentication (MFA)

*Master High Level Design › API Security*

Source: https://algorithmxlr8.io/hld/multi-factor-authentication

A GST and accounting software company in Satna serves about 3,000 chartered accountant firms across Madhya Pradesh. Each firm stores the books and tax returns of dozens of business clients. Staff log in with an email and a password.

During the July filing rush attackers sent emails that looked exactly like the company's login page. Some staff typed their passwords there. Others had reused passwords already leaked from unrelated sites. Attackers logged in to 41 firms and downloaded client returns and bank details. Some clients later received fake notices asking them to pay tax into a fraud account.

The company added **multi-factor authentication**. A password alone no longer opens an account from a new device. Staff now confirm with a code from an authenticator app or with a passkey on their phone. Firm owners must use passkeys which cannot be phished at all. In the next filing season attackers stole passwords again but could not use a single one.

![After a correct password a risk check looks at device and place and a known device with low risk gets a session while a new device or risky action asks for a second factor which on success creates a session and remembers the device and after five failures locks the account and alerts the owner](../images/multi-factor-authentication/overview.png)

*A second factor is asked when the risk is higher*

This topic explains **multi-factor authentication**. You will learn why passwords alone fail and what counts as a real second factor. You will also learn how authenticator codes and passkeys work and which attacks still beat weak MFA. Finally you will see how to handle enrolment and recovery and when to ask for a second factor.

---

## 1. Why Passwords Alone Fail

Passwords can be stolen or guessed in many ways that the owner never notices.

| Attack | How It Works |
|---|---|
| Phishing | A fake login page captures the password |
| Credential stuffing | Passwords leaked from one site are tried on another |
| Password spraying | Common passwords are tried against many accounts |
| Malware | A keylogger records what the user types |
| Shoulder surfing | Someone watches the password being typed in an office |

People reuse passwords across many sites. One breach anywhere exposes accounts everywhere. A second factor breaks this chain because a stolen password is no longer enough.

> 💡 **Think of a Bank Locker**
> 
> A bank locker needs two keys. The customer holds one key and the bank manager holds the other. Neither key alone opens the locker.
> 
> A thief who copies the customer's key still cannot open it without the manager's key and the manager checks the customer's face and signature too.
> 
> **MFA works the same way. The password is one key and the phone or security key is the second. Stealing one is not enough.**

---

## 2. The Three Kinds of Factor

A factor is a category of proof. MFA means using proofs from **different** categories.

| Factor | Meaning | Examples |
|---|---|---|
| Something you know | A secret in your head | Password and PIN |
| Something you have | A device in your hand | Phone with an authenticator app and hardware security key |
| Something you are | A body feature | Fingerprint and face |

Two passwords are not MFA because both are things you know. A password plus a security question is still one category. Two factor authentication or 2FA is MFA with exactly two factors.

---

## 3. Second Factor Options Compared

Not all second factors are equally strong.

| Method | Phishing Resistant | Main Weakness |
|---|---|---|
| SMS OTP | No | SIM swap and SMS interception |
| Email OTP | No | Email account may already be taken over |
| Authenticator app code | No | Code can be typed into a fake site |
| Push approval | No | Users may tap approve on prompts they did not start |
| Push with number matching | Partly | Still works on a live phishing proxy |
| Hardware security key | Yes | Cost and risk of losing the key |
| Passkey | Yes | Recovery needs care when a device is lost |

Any MFA is far better than none. Microsoft has reported that MFA blocks well over 99 percent of automated account attacks. But only security keys and passkeys stop a skilled phishing attack because the user cannot hand the proof to the wrong site.

### 3.1 Picking Factors for Different Users

Not every user owns a smartphone. Staff in small offices may carry basic phones. Offer a ladder of choices. Passkeys and security keys for those who can use them. Authenticator apps for most others. SMS only as a last resort for people with no other option and never for admins.

---

## 4. How Authenticator App Codes Work

Most authenticator apps use **TOTP** which stands for time based one time password. It is defined in RFC 6238.

![A shared secret from the QR code and the current time in 30 second steps go into an HMAC which produces a 6 digit code such as 482915 and the server computes the same code and compares and a match passes the second factor while no match asks the user to try again](../images/multi-factor-authentication/totp.png)

*Phone and server compute the same code from a shared secret and the time*

1. During enrolment the server creates a random secret and shows it as a QR code.
2. The app stores the secret. The server stores an encrypted copy.
3. Every 30 seconds both sides compute an HMAC of the secret and the current time step.
4. A few digits of the result become the 6 digit code.
5. At login the server computes the expected code and compares.

Servers usually accept the code for the previous and next time step too. This allows for small clock differences on phones. Each code should work only once so a code seen over a shoulder cannot be reused.

---

## 5. Why Passkeys Cannot Be Phished

Passkeys and hardware security keys use the **WebAuthn** standard from the FIDO Alliance and W3C.

![The GST app server sends a random challenge to the browser which asks the phone authenticator to sign it for the real site origin and the user confirms with a fingerprint then the authenticator returns a signature from the private key and the browser sends the signature and origin to the server which verifies it with the stored public key](../images/multi-factor-authentication/passkey.png)

*The signature is bound to the real website so a fake site gets nothing useful*

- **Key pair per site:** the device creates a private key that never leaves it. The server stores only the public key.
- **Origin binding:** the browser tells the authenticator which site is asking. A key made for the real site will not sign for a lookalike domain.
- **Fresh challenge:** each login signs a new random value so old signatures are useless.
- **Local check:** a fingerprint or PIN releases the key on the device and never travels to the server.

Passkeys come in two forms. Synced passkeys live in Google Password Manager or iCloud Keychain and move to a new phone automatically. Device bound keys such as a USB security key never leave the hardware. Synced passkeys are easier for most users while device bound keys suit admins who need the strictest control.

A passkey can count as two factors at once. The device is something you have and the fingerprint or PIN that releases it is something you are or know. That is why many services now let passkeys replace the password entirely.

---

## 6. Attacks That Beat Weak MFA

Attackers adapt when MFA becomes common.

| Attack | How It Works | Defence |
|---|---|---|
| SIM swap | Attacker convinces the telecom company to move the victim's number | Avoid SMS for high value accounts |
| MFA fatigue | Attacker sends push prompts again and again until the user taps approve | Number matching and limits on prompts |
| Real time phishing proxy | Fake site passes the password and code to the real site instantly | Passkeys or security keys |
| Support desk tricks | Attacker calls support and asks to reset MFA | Strict identity checks for resets |
| Stolen session cookie | Malware copies the cookie after login | Short sessions and device binding |

With number matching the login screen shows a two digit number and the user must type it into the phone prompt. A user who did not start the login has no number to type so a random prompt cannot be approved by mistake.

The 2022 Uber breach began with MFA fatigue. An attacker sent many push prompts to a contractor and then messaged them pretending to be IT support. The contractor finally approved one. Number matching would have made that much harder.

---

## 7. Enrolment and Recovery

MFA is only as strong as its weakest recovery path.

- **Enrol at least two factors:** for example a passkey on the phone and an authenticator app.
- **Give recovery codes:** ten single use codes shown once to store offline.
- **Make resets hard:** support resets should need verified identity and a waiting period with alerts.
- **Alert on changes:** email and notify when a factor is added or removed.
- **Re-check before changes:** ask for a factor before letting anyone change MFA settings.

Many account takeovers skip MFA entirely by attacking recovery. Treat the recovery flow as part of the login system and test it as carefully.

---

## 8. When to Ask for a Second Factor

Asking for MFA on every click annoys users. Asking only at the first login leaves gaps.

| Situation | Common Rule |
|---|---|
| Login from a known device | Skip MFA for up to 30 days |
| Login from a new device or country | Always ask |
| Changing bank details or email | Ask again even inside a session |
| Downloading all client data | Ask again |
| Admin actions | Require a phishing resistant factor |

Asking again before a sensitive action is called **step up authentication**. Choosing when to ask based on device and location and behaviour is called **adaptive** or **risk based** MFA. Identity providers such as Okta and Microsoft Entra ID offer these rules out of the box.

### 8.1 Implementation Notes

- Limit code attempts such as 5 tries then a lock for 15 minutes.
- Expire SMS and email codes after a few minutes.
- Encrypt TOTP secrets at rest because they work like passwords.
- Store a signed remember device token rather than trusting an IP address.
- Put MFA in the central identity provider so every app benefits.

The **Single Sign-On (SSO)** topic shows how a central provider spreads one MFA setup across many apps.

---

## 9. A Worked Example

Here is the Satna accounting platform after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 3,000 firms and 14,000 staff accounts.
> - **Before:** password only. Phishing and reused passwords led to 41 firms being breached in one filing season.
> - **Factors offered:** passkeys and authenticator app codes. SMS kept only as a backup for staff with basic phones.
> - **Firm owners and admins:** passkeys required because they can export all client data.
> - **Risk rules:** MFA on new devices and new states and before changing bank details or exporting data.
> - **Remembered devices:** 30 days with a signed device token.
> - **Recovery:** 10 recovery codes plus a 48 hour waiting period for support resets with alerts to the firm owner.
> - **Adoption after six months:** 62 percent passkeys and 33 percent authenticator apps and 5 percent SMS.
> - **Result:** the next season saw about 900 phished passwords used in login attempts and zero successful logins.

| Measure | Password Only | Adaptive MFA |
|---|---|---|
| Firms breached in a season | 41 | 0 |
| Phished passwords that worked | Most | None |
| Prompts for a typical user | None | About once a month |
| Admin factor | Password | Passkey |

---

## 10. Real World Examples

Large organisations have shown how much MFA helps.

| Example | Lesson |
|---|---|
| Google | After requiring security keys for employees in 2017 it reported no successful phishing of work accounts |
| Uber 2022 | MFA fatigue let an attacker in through push approvals |
| GitHub | Required 2FA for code contributors from 2023 |
| Indian card payments | An additional factor such as an OTP is required for online card payments |
| Apple and Google and Microsoft | Support passkeys synced across devices |

---

## 11. Common Mistakes

These mistakes make MFA weaker than it looks.

- **SMS only for admins:** SIM swaps defeat it.
- **Unlimited push prompts:** fatigue attacks wear users down.
- **Easy support resets:** attackers skip MFA through the help desk.
- **No recovery codes:** users get locked out and support takes shortcuts.
- **MFA only at first login:** sensitive actions inside a session go unchecked.
- **Plain text TOTP secrets:** a database leak clones every authenticator.
- **Two passwords called MFA:** both factors are of the same kind.

---

## 12. Questions Interviewers Ask

MFA comes up in authentication and security design questions.

- **What is MFA?** Logging in with proofs from at least two different factor types.
- **What are the factor types?** Something you know and something you have and something you are.
- **How does TOTP work?** Phone and server compute an HMAC of a shared secret and the time step.
- **Why are passkeys phishing resistant?** Signatures are bound to the real site origin.
- **Why is SMS weak?** SIM swaps and interception.
- **What is MFA fatigue?** Spamming push prompts until a user approves one.
- **What is step up authentication?** Asking for a factor again before a sensitive action.
- **How do you handle lost devices?** Multiple factors and recovery codes and careful support resets.

> **Golden Rule**
> 
> Any second factor beats a password alone. Use passkeys or security keys for admins and protect the recovery flow as carefully as the login itself.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| MFA | Two or more different factor types |
| Factors | Know and have and are |
| Weakest | SMS and email codes |
| TOTP | HMAC of secret and 30 second step |
| Strongest | Passkeys and security keys |
| Phishing resistance | Origin bound signatures |
| Fatigue defence | Number matching and prompt limits |
| Recovery | Two factors plus recovery codes |
| Step up | Ask again for sensitive actions |
| Adaptive | Ask based on device and place |
| Storage | Encrypt TOTP secrets |
| Admins | Phishing resistant factors only |
