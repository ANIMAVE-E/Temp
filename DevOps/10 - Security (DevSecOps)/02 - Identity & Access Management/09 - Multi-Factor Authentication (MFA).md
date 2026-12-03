# Multi-Factor Authentication (MFA)

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-multi-factor-authentication-mfa

Nitya was a cloud engineer at a payments startup in Gurugram with about 90 engineers. One Sunday at 2:40 AM, someone logged into the company's AWS console as `contractor-rahul`, an IAM user created for a short project a year earlier. The password was correct. It had been reused on a shopping site that was breached in 2024, and the list was for sale.

In twenty hours the attacker launched 40 GPU instances across three regions to mine cryptocurrency. AWS Cost Anomaly Detection flagged the spike on Monday morning, and the bill for one day came to about ₹3.9 lakh. When Nitya pulled the IAM credential report, the real cause was one column: 31 of 54 IAM users with console passwords had no MFA. A stolen password was all anyone needed.

This topic follows Nitya from that Monday to a setup where a stolen password, and even a phished one time code, is not enough to get in.

![Map of this topic. A black header node labelled Multi-Factor Authentication points to six parts. Three factor types, know, have and are. Phishing resistant MFA, passkeys and security keys. How TOTP works, time plus a shared secret. Enforcing MFA on AWS, GitHub and SSH. Factors compared, from SMS to FIDO2. And interview questions, what they really ask.](../images/security-devsecops-multi-factor-authentication-mfa/1796026390767-971718556.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What MFA Actually Is

> 💡 **In one line**
> 
> Multi-factor authentication means proving who you are with at least two different kinds of evidence, such as a password plus a device you hold, so that one stolen secret is not enough to log in.

The factors come in three kinds:

- **Something you know:** a password or PIN.
- **Something you have:** a phone with an authenticator app, a hardware security key or a passkey stored on a device.
- **Something you are:** a fingerprint or face scan, usually used to unlock the device that holds the real key.

Two passwords are not MFA, because both are the same kind of factor. The point is that an attacker who steals one kind of evidence still lacks the other. In the previous topic, service accounts got short lived tokens instead of passwords. MFA is the matching protection for humans, who still log in with something that can be stolen.

> Passwords leak. MFA decides whether a leaked password becomes an incident.

---

## 2. Factor Types Compared

Not all second factors are equal. The biggest difference is whether they survive a convincing phishing page.

| Factor | How it works | Phishing resistant? | Main weakness |
|---|---|---|---|
| SMS one time code | Code sent to a phone number | No | SIM swap and phishing; NIST SP 800-63B treats it as restricted |
| TOTP authenticator app | Code from a shared secret and the time | No | A fake login page can relay the code within 30 seconds |
| Push notification | Approve a prompt on a phone | No | MFA fatigue: users tap approve to stop repeated prompts |
| Push with number matching | Type the number shown on screen into the app | Partly | Still relayable by a live phishing proxy |
| FIDO2 security key | Key signs a challenge bound to the site | Yes | Cost and needing a backup key |
| Passkey | FIDO2 credential synced or stored on a device | Yes | Recovery depends on the platform account |

> **Note**
> 
> Any MFA is far better than none. Nitya's first goal was MFA on every human login within a week. Moving admins to phishing resistant keys came next.

---

## 3. How TOTP Actually Works

Most authenticator apps implement TOTP, defined in RFC 6238. When you scan the QR code, the app and the server both store the same secret. Every 30 seconds each side computes a code from that secret and the current time. Nothing is sent over the network to generate it, which is why the app works in airplane mode.

![How a TOTP code is made, top to bottom. A shared secret, scanned once from a QR code and highlighted in yellow, and the current time in a 30 second window both feed into HMAC-SHA1, which combines the secret with a time counter. The result is a 6 digit code such as 287082, highlighted in yellow. The server repeats the same math, the codes match and the login is allowed, shown in black.](../images/security-devsecops-multi-factor-authentication-mfa/1796026395600-977545637.png)

*Both sides do the same math. If the clocks agree, the codes agree.*

```python
import base64
import hashlib
import hmac
import struct
import time


def totp(secret_b32, at=None, step=30, digits=6):
    key = base64.b32decode(secret_b32, casefold=True)
    counter = int((time.time() if at is None else at) // step)
    mac = hmac.new(key, struct.pack(">Q", counter), hashlib.sha1).digest()
    offset = mac[-1] & 0x0F
    code = struct.unpack(">I", mac[offset:offset + 4])[0] & 0x7FFFFFFF
    return str(code % 10**digits).zfill(digits)


secret = base64.b32encode(b"12345678901234567890").decode()
print(secret)
print(totp(secret, at=59))
print(totp(secret, at=1111111109))
```

*totp.py: a complete TOTP generator using only the Python standard library, run against the test secret from RFC 6238.*

Running `python3 totp.py` on any machine prints the same three lines, because the times are fixed. They match the published RFC test values.

```plaintext
GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
287082
081804
```

- **The secret:** is the real credential. Anyone who copies the QR code or the secret can generate valid codes forever.
- **The counter:** is the Unix time divided by 30, so codes change every 30 seconds.
- **Clock drift:** servers usually accept one window either side, so a phone a few seconds off still works.

---

## 4. Why Phishing Resistant MFA Matters

TOTP stopped the credential stuffing that hit Nitya. But a month later the security team ran a phishing drill: a fake AWS sign in page that forwarded everything to the real one. Eleven engineers typed their password and their six digit code, and the proxy logged in as them within seconds. A code is just text, and text can be relayed.

FIDO2 security keys and passkeys work differently. They use the WebAuthn standard, and the browser includes the real website's origin in what the key signs.

![WebAuthn login in two rows. Top row from left to right: the login page sends a random challenge. The browser adds the origin, the real domain, highlighted in yellow. The key signs the challenge and origin, also in yellow, and the private key stays on the device. Bottom row: the server verifies the signature with the stored public key, and the user is logged in, shown in black. A phishing site fails because its origin does not match.](../images/security-devsecops-multi-factor-authentication-mfa/1796026396281-505821170.png)

*The signature is tied to the real domain, so a look alike site gets nothing it can reuse.*

- **Origin binding:** a key registered for `signin.aws.amazon.com` will not produce a valid signature for a look alike domain.
- **No shared secret:** the server stores only a public key, so a database leak gives attackers nothing to log in with.
- **User presence:** a touch or PIN on the key proves a human is there, which stops silent remote use.

---

## 5. Enforcing MFA on AWS

Nitya started by finding every user without MFA. The credential report is a CSV of all IAM users; columns 1, 4 and 8 are the user name, whether a password is set and whether MFA is active.

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text \
  | base64 --decode | cut -d, -f1,4,8
```

*Run in AWS CloudShell or on Linux. On a Mac, use base64 -D instead.*

```plaintext
user,password_enabled,mfa_active
<root_account>,not_supported,true
asha.k,true,true
contractor-rahul,true,false
ci-deploy,false,false
```

`ci-deploy` has no password, so it never logs in to the console; it is a machine identity and belongs with the service accounts from the last topic. `contractor-rahul` was deleted that day. For the remaining humans, Nitya attached a guardrail policy that denies almost everything until the session has MFA.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyAllExceptMfaSetupWithoutMfa",
      "Effect": "Deny",
      "NotAction": [
        "iam:CreateVirtualMFADevice",
        "iam:EnableMFADevice",
        "iam:GetUser",
        "iam:ListMFADevices",
        "iam:ListVirtualMFADevices",
        "iam:ResyncMFADevice",
        "sts:GetSessionToken"
      ],
      "Resource": "*",
      "Condition": {
        "BoolIfExists": { "aws:MultiFactorAuthPresent": "false" }
      }
    }
  ]
}
```

*require-mfa.json: without MFA, a user can only set up an MFA device. BoolIfExists also catches long term access keys, where the key is missing.*

Engineers who still used access keys on the CLI now had to swap them for MFA backed session credentials:

```bash
aws sts get-session-token \
  --serial-number arn:aws:iam::111122223333:mfa/nitya-phone \
  --token-code 482913 \
  --duration-seconds 43200
```

*Returns temporary credentials valid for 12 hours, marked as MFA authenticated.*

```plaintext
{
    "Credentials": {
        "AccessKeyId": "ASIARZ4EXAMPLE7Q2LMN",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "SessionToken": "IQoJb3JpZ2luX2VjEXAMPLE...",
        "Expiration": "2026-11-30T21:42:10+00:00"
    }
}
```

The longer term fix was moving every human to IAM Identity Center, where MFA is a single setting for all sign ins and IAM users with passwords are no longer needed. The root user got two hardware security keys, one kept in the office safe; AWS lets you register up to eight MFA devices per root or IAM user.

---

## 6. MFA Beyond the Cloud Console

Attackers go for the weakest door, so Nitya covered the other places engineers log in.

| Where | How to enforce | How to check |
|---|---|---|
| GitHub organisation | Organisation settings: require two factor authentication | `gh api "orgs/pay-platform/members?filter=2fa_disabled" --jq '.[].login'` |
| SSH to the bastion | FIDO2 backed SSH keys of type ed25519-sk | Only sk key types in authorized_keys |
| Identity provider (Entra ID, Okta, Google Workspace) | Conditional access or sign in policies requiring MFA | Sign in logs filtered for single factor logins |
| Break glass accounts | Hardware keys stored in a safe, alerts on every use | Alert rule on any sign in |

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -C "nitya@bastion"
```

*Creates an SSH key that lives on a FIDO2 security key. verify-required asks for the key's PIN as well as a touch.*

Machines are the exception. A pipeline cannot tap a security key, so it should not have a password at all. It uses the short lived, federated identities from the Service Accounts topic.

---

## 7. Nitya's Rollout, Done Properly

1. **Measure:** credential report, GitHub 2FA filter and identity provider sign in logs, all in one sheet.
2. **Remove:** delete unused IAM users and convert machine users to roles.
3. **Require:** MFA on every human login, with a one week deadline and help sessions.
4. **Upgrade admins:** two FIDO2 security keys each for the 9 engineers with production admin rights.
5. **Centralise:** move console access to IAM Identity Center with MFA required on every sign in.
6. **Watch:** alerts on root sign in, MFA device removal and any console login without MFA.

> 💡 **What changed**
> 
> Six weeks later the security team ran the same phishing drill. Eight engineers still typed their password into the fake page, because people are people. This time nobody got in. Admins were on security keys that refused to sign for the wrong domain, and every console sign in went through Identity Center with MFA required. The ₹3.9 lakh Sunday did not happen again.

---

## 8. Common Myths

**✅ Pros**

- Reality: SMS is better than nothing, but SIM swaps and relayed codes defeat it.
- Reality: a live phishing proxy can relay TOTP codes; only origin bound factors stop it.
- Reality: machine identities should use short lived federated tokens, not MFA.
- Reality: security keys and passkeys are usually faster than typing a six digit code.

**❌ Cons**

- Myth: any second factor makes an account impossible to break into.
- Myth: a six digit code cannot be phished because it changes every 30 seconds.
- Myth: CI pipelines and service accounts need MFA too.
- Myth: strong MFA always slows engineers down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| MFA on the root user only | IAM users with passwords stay open | Require MFA on every human login |
| One MFA device per admin | A lost phone locks someone out of production | Register a backup key or device |
| Approving every push prompt | MFA fatigue lets attackers in | Use number matching or security keys |
| Leaving old IAM users around | Forgotten accounts carry reused passwords | Delete them and use Identity Center |
| Saving TOTP secrets in shared notes | Anyone with the note can make codes | Each person enrols their own device |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is MFA? | Two or more different factor types: know, have, are |
| How does TOTP work? | Shared secret, time counter, HMAC, 30 second codes, RFC 6238 |
| Why is TOTP phishable? | A proxy relays the code in real time; nothing binds it to the domain |
| What is phishing resistant MFA? | FIDO2 or passkeys with origin binding and no shared secret |
| How do you enforce MFA on AWS? | Identity Center, deny policy on aws:MultiFactorAuthPresent, root keys, credential report |

#### A weak answer and a strong one

> MFA is when you get an OTP on your phone after entering the password. It makes accounts secure.

> MFA means two different factor types, so one stolen secret is not enough. SMS and TOTP stop password reuse attacks but can be relayed by a phishing proxy. FIDO2 keys and passkeys sign a challenge bound to the real domain, so they resist phishing. At my last company we moved admins to security keys, put every console login behind Identity Center with MFA, and our next phishing drill gave attackers nothing.

The strong answer separates kinds of MFA, explains why one beats another and ends with a result from real work.

---

## 11. Try This Today

About 20 minutes, free, using accounts you already have.

- **Run the code:** save `totp.py` from section 3 and run it. Then change `at=59` to `at=None` and watch the code change every 30 seconds.
- **Secure GitHub:** open GitHub settings, then Password and authentication, and add a passkey or security key next to your existing method.
- **Secure your AWS free tier root user:** add an MFA device under Security credentials, and add a second one as a backup.
- **Check an account:** in a free tier account, generate the IAM credential report and confirm every user with a password has mfa_active set to true.

---

## 12. Key Takeaways

- MFA combines different kinds of evidence, so one stolen password is not enough.
- TOTP codes come from a shared secret and the time; they stop password reuse but can be relayed by phishing pages.
- FIDO2 security keys and passkeys are phishing resistant because their signatures are bound to the real domain.
- On AWS, use Identity Center with MFA, protect root with backup keys and check the credential report.
- Humans get MFA; machines get short lived federated identities instead.
- Next up is **What are Secrets?**, which explains the passwords, keys and tokens your systems depend on and why they need far more care than ordinary config.
