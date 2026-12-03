# MFA

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-mfa

Advik was the only DevOps engineer at a logistics startup in Pune with 31 people who could log in to the company AWS account. On a Sunday morning a billing alarm fired: the estimated bill had jumped by ₹4.2 lakh in eleven hours. Advik opened the EC2 console and found 18 large GPU instances running in a region the company never used, all busy mining cryptocurrency.

CloudTrail told the story in a few minutes. An intern had reused a personal password that had leaked in a breach of an unrelated shopping site. Someone tried it on the AWS sign in page, it worked, and nothing else stood in the way. Advik then pulled the credential report and found that 23 of the 31 console users, including two admins, had no MFA at all. A six digit code from a phone would have stopped the whole thing at the login screen. This lesson walks through what Advik set up that week.

![Map of this topic. A black header node, MFA on AWS, points to six parts. What MFA is, two proofs instead of one. Device types, passkeys, apps and tokens. Turning it on, using the console and the CLI. Forcing MFA, with a deny policy. MFA on the CLI, with tokens and roles. And interview questions, what they really ask.](../images/aws-mfa/1796032582173-886837015.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What MFA Actually Is

> 💡 **In one line**
> 
> Multi factor authentication (MFA) makes a sign in need two different kinds of proof, usually something you know like a password and something you have like a phone or security key, so a stolen password alone cannot open the account.

Passwords leak through phishing, reuse and breaches of other companies. What you can control is whether a leaked password is enough. With MFA, the attacker also needs the physical device, and that is far harder to steal from someone sitting in Pune.

On AWS, MFA protects three kinds of sign in: the **root user** of the account, **IAM users** who sign in to the console, and people signing in through **IAM Identity Center**. It can also protect API calls, which is how you make the CLI respect MFA.

> A password proves someone knows a secret. MFA proves the right person is holding the right device right now.

---

## 2. The MFA Types AWS Supports

AWS IAM supports three families of MFA device. Each root user and each IAM user can register up to eight MFA devices, which means you can keep a backup instead of getting locked out when a phone breaks.

| MFA type | Examples | Console sign in | CLI and API | Phishing resistant |
|---|---|---|---|---|
| Passkeys and security keys (FIDO2) | YubiKey, a passkey on a phone or laptop | Yes | No | Yes |
| Virtual authenticator app (TOTP) | Google Authenticator, Microsoft Authenticator, Authy | Yes | Yes | No |
| Hardware TOTP token | A small key fob that shows a 6 digit code | Yes | Yes | No |

Passkeys and security keys are the strongest choice for console sign in, because they check the website address before answering and a fake login page cannot reuse the response. They do not work for CLI access, so engineers who use the CLI also register an authenticator app. IAM does not offer SMS codes as an MFA option.

> **Note**
> 
> AWS now requires MFA for root users across account types, so new accounts get a prompt to register a device. Treat that as the floor, not the goal. Every human who can sign in needs MFA, not just root.

---

## 3. How an MFA Sign In Works

The flow is the same whether you use a passkey or a 6 digit code. The difference is only in how the second proof is produced.

![Console sign in flow from top to bottom. The sign in page asks for account ID, user name and password. A decision checks if the password is correct. If not, access is denied in a grey box that notes the attacker stops here only if the password is safe. If yes, an MFA prompt in yellow asks for a passkey tap or a 6 digit code. A second decision checks if the second factor is valid. If not, access is denied and the leaked password is useless. If yes, a black box shows a console session marked as MFA authenticated.](../images/aws-mfa/1796032582835-681467509.png)

*Even when the password check passes, the session only starts after the second factor.*

A virtual authenticator app uses **TOTP**, time based one time passwords. During setup the app and AWS share a secret seed through a QR code. Every 30 seconds both sides compute a fresh 6 digit code from that seed and the current time. If the codes match, the factor is valid. That is why the clock on your phone matters: a phone with the wrong time produces wrong codes.

---

## 4. Turning On MFA and Finding Who Lacks It

#### Find the users without MFA

Advik started with the credential report, a CSV that lists every IAM user with password and MFA status. Column 4 is `password_enabled` and column 8 is `mfa_active`.

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text | base64 --decode > report.csv
awk -F, '$4=="true" && $8=="false" {print $1}' report.csv
```

*Generate the report, decode it, then print every user who can sign in to the console but has no MFA.*

```plaintext
intern-ritika
intern-sahil
ops-admin-2
finance-reports
...
```

The output above is shortened; on Advik's account the list had 23 names. To check the root user, use the account summary. A value of `1` means root has MFA.

```bash
aws iam get-account-summary --query 'SummaryMap.AccountMFAEnabled'
```

```plaintext
1
```

#### Register a virtual MFA device from the CLI

Most people use the console: IAM, Users, the user, Security credentials, Assign MFA device. The CLI does the same thing in two steps, which is handy for a scripted onboarding.

```bash
aws iam create-virtual-mfa-device \
  --virtual-mfa-device-name advik-phone \
  --bootstrap-method QRCodePNG \
  --outfile ./advik-qr.png
```

*Creates the device and writes a QR code image that you scan with the authenticator app. Delete the PNG after scanning, because it contains the secret seed.*

```plaintext
{
    "VirtualMFADevice": {
        "SerialNumber": "arn:aws:iam::123456789012:mfa/advik-phone"
    }
}
```

```bash
aws iam enable-mfa-device \
  --user-name advik \
  --serial-number arn:aws:iam::123456789012:mfa/advik-phone \
  --authentication-code1 482913 \
  --authentication-code2 150664
aws iam list-mfa-devices --user-name advik
```

*`enable-mfa-device` needs two consecutive codes from the app, which proves the app and AWS are in sync. It prints nothing on success.*

```plaintext
{
    "MFADevices": [
        {
            "UserName": "advik",
            "SerialNumber": "arn:aws:iam::123456789012:mfa/advik-phone",
            "EnableDate": "2026-11-30T09:02:41+00:00"
        }
    ]
}
```

---

## 5. Forcing MFA With a Policy

Asking 31 people to enable MFA is a request. A policy makes it a rule. The idea: allow a user to manage their own MFA device, and deny everything else when the request was not made with MFA. Advik attached this policy to every human group.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowViewAccountInfo",
      "Effect": "Allow",
      "Action": ["iam:ListVirtualMFADevices", "iam:GetAccountPasswordPolicy"],
      "Resource": "*"
    },
    {
      "Sid": "AllowCreateOwnVirtualMFA",
      "Effect": "Allow",
      "Action": "iam:CreateVirtualMFADevice",
      "Resource": "arn:aws:iam::*:mfa/*"
    },
    {
      "Sid": "AllowManageOwnUserMFA",
      "Effect": "Allow",
      "Action": [
        "iam:EnableMFADevice",
        "iam:ListMFADevices",
        "iam:ResyncMFADevice",
        "iam:GetUser",
        "iam:ChangePassword"
      ],
      "Resource": "arn:aws:iam::*:user/${aws:username}"
    },
    {
      "Sid": "DenyAllExceptListedIfNoMFA",
      "Effect": "Deny",
      "NotAction": [
        "iam:CreateVirtualMFADevice",
        "iam:EnableMFADevice",
        "iam:GetUser",
        "iam:ListMFADevices",
        "iam:ListVirtualMFADevices",
        "iam:ResyncMFADevice",
        "iam:ChangePassword",
        "iam:GetAccountPasswordPolicy",
        "sts:GetSessionToken"
      ],
      "Resource": "*",
      "Condition": {
        "BoolIfExists": {
          "aws:MultiFactorAuthPresent": "false"
        }
      }
    }
  ]
}
```

*force-mfa.json: a user without MFA can only set up MFA and change their password. Everything else is denied.*

- **${aws:username}:** a policy variable. Each user can only manage MFA on their own user, not on anyone else's.
- **NotAction with Deny:** denies every action except the listed ones. The listed ones are exactly what a user needs to set up MFA.
- **BoolIfExists with false:** the important part. Requests signed with a plain long term access key do not carry the `aws:MultiFactorAuthPresent` key at all. `BoolIfExists` treats a missing key as a match, so those requests are denied too. Plain `Bool` would skip missing keys and let raw access keys through.
- **sts:GetSessionToken:** left out of the deny so CLI users can still trade their key and an MFA code for MFA backed temporary credentials.

---

## 6. MFA for the CLI and for Roles

Console MFA does nothing for the CLI by itself. With the policy above, a developer's access key alone now gets *AccessDenied*, so CLI users need one of two patterns.

#### Pattern 1: a session token

```bash
aws sts get-session-token \
  --serial-number arn:aws:iam::123456789012:mfa/advik-phone \
  --token-code 739214 \
  --duration-seconds 43200
```

*Trades the long term key plus a current MFA code for credentials that last 12 hours.*

```plaintext
{
    "Credentials": {
        "AccessKeyId": "ASIAXZ3EXAMPLE7QK2M4",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "SessionToken": "IQoJb3JpZ2luX2VjEJr...(trimmed)",
        "Expiration": "2026-11-30T21:14:05+00:00"
    }
}
```

The key ID starts with `ASIA`, which marks temporary credentials. Long term user keys start with `AKIA`. Requests signed with these temporary credentials carry `aws:MultiFactorAuthPresent = true`, so the deny statement no longer matches.

![Flow in two rows. Top row: a long term access key starting with AKIA goes to get-session-token together with an MFA code, highlighted in yellow, which returns temporary credentials with an ASIA key and a token. Bottom row: the policy check sees that MFA present is true, highlighted in yellow, and the API call is allowed until expiry, shown in black.](../images/aws-mfa/1796032583844-921179372.png)

*The MFA code is checked once, and the temporary credentials carry that proof until they expire.*

#### Pattern 2: assume a role that demands MFA

The cleaner pattern is to keep admin rights in a role whose trust policy only lets people in with recent MFA. The AWS CLI handles the prompt for you.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::123456789012:root" },
      "Action": "sts:AssumeRole",
      "Condition": {
        "Bool": { "aws:MultiFactorAuthPresent": "true" },
        "NumericLessThan": { "aws:MultiFactorAuthAge": "3600" }
      }
    }
  ]
}
```

*Trust policy on the OpsAdmin role: anyone in this account with permission to assume it, but only with MFA used in the last hour.*

```plaintext
[profile ops-admin]
role_arn = arn:aws:iam::123456789012:role/OpsAdmin
source_profile = advik
mfa_serial = arn:aws:iam::123456789012:mfa/advik-phone
duration_seconds = 3600
```

*In ~/.aws/config. The mfa_serial line makes the CLI ask for a code before assuming the role.*

```bash
aws sts get-caller-identity --profile ops-admin
```

```plaintext
Enter MFA code for arn:aws:iam::123456789012:mfa/advik-phone: 604117
{
    "UserId": "AROAXZ3EXAMPLEROLEID:botocore-session-1764494045",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/OpsAdmin/botocore-session-1764494045"
}
```

---

## 7. Advik's Fix, Step by Step

1. **Contain:** terminate the 18 mining instances, reset the intern's password and deactivate any access keys the attacker could have created.
2. **Lock root:** register two security keys on the root user, one kept with the CTO and one in the office safe.
3. **Measure:** pull the credential report and list the 23 users without MFA.
4. **Enforce:** attach `force-mfa.json` to every human group, with a one day notice on Slack.
5. **Fix the CLI:** move admin rights into the `OpsAdmin` role that needs MFA, and share the `mfa_serial` profile setup.
6. **Keep checking:** run the credential report every Monday and post any name with `mfa_active` set to false.

Two months later a developer clicked a convincing phishing link and typed their AWS password into it. The attacker had the password and the account ID, and still could not get past the MFA prompt. The developer reported the email, the password was reset, and that month's bill had nothing unusual on it.

> 💡 **What changed**
> 
> The passwords were just as leakable as before. What changed was that a leaked password stopped being a key to the whole account. MFA turned a ₹4.2 lakh incident into a password reset.

---

## 8. Common Myths

**✅ Pros**

- Reality: MFA on every human login matters, because IAM users and admins get phished far more often than root.
- Reality: console MFA does not protect access keys; you need a policy condition or MFA protected roles for the CLI.
- Reality: registering a second device takes two minutes and avoids a long account recovery.
- Reality: passkeys and security keys resist fake login pages; 6 digit codes can be phished in real time.

**❌ Cons**

- Myth: MFA on the root user is enough for the whole account.
- Myth: once console MFA is on, the CLI is protected too.
- Myth: one MFA device per person is fine because phones rarely break.
- Myth: every type of MFA is equally strong against phishing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using Bool instead of BoolIfExists in the deny | Raw access keys skip the condition and keep working without MFA | Use BoolIfExists with false in the deny statement |
| Only one MFA device on root | A lost phone means a slow account recovery with AWS | Register two devices and store one safely |
| Keeping the QR code PNG | Anyone with the image can generate valid codes | Scan it, then delete the file |
| Phone clock set manually | TOTP codes never match and sign in fails | Set the phone to automatic network time |
| Forgetting sts:GetSessionToken in NotAction | CLI users cannot get MFA backed credentials at all | Keep it in the list of allowed actions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is MFA important on AWS? | Passwords leak; MFA adds a possession factor; real cost of a compromised account |
| Which MFA types does AWS support? | Passkeys and security keys, authenticator apps, hardware TOTP tokens; up to 8 per user |
| How do you enforce MFA for all users? | Deny with NotAction and BoolIfExists aws:MultiFactorAuthPresent false, attached to groups |
| How does MFA work with the CLI? | sts get-session-token or assume role with mfa_serial; ASIA temporary keys |
| Bool vs BoolIfExists here? | Long term keys do not send the key; BoolIfExists catches them, Bool does not |

#### A weak answer and a strong one

> I enable MFA on the root account and ask everyone to turn it on for their users.

> Root gets two FIDO2 security keys and is never used day to day. Every human group gets a deny policy with NotAction and BoolIfExists on aws:MultiFactorAuthPresent, so raw access keys and non MFA sessions can only set up MFA. Admin work goes through a role whose trust policy needs MFA in the last hour, and a weekly credential report check catches anyone who slips through. After a leaked intern password once cost us ₹4.2 lakh in GPU instances, this setup stopped the next phishing attempt cold.

---

## 11. Try This Today

This exercise uses IAM only, which has no charge.

- **Root:** sign in as root on a personal or free tier account and register a passkey or authenticator app, then add a second device.
- **A test user:** create an IAM user `mfa-lab` with console access and attach `force-mfa.json` plus `ReadOnlyAccess`.
- **See the block:** sign in as `mfa-lab` without MFA and try to open the EC2 console. You will see permission errors.
- **Fix it:** register an authenticator app for `mfa-lab`, sign out, sign back in with the code and confirm EC2 now loads.
- **Check:** run the credential report and confirm `mfa_active` is `true` for `mfa-lab`. Delete the user when done.

---

## 12. Key Takeaways

- MFA adds something you have to something you know, so a leaked password alone cannot open the account.
- AWS supports passkeys and security keys, authenticator apps and hardware TOTP tokens, up to 8 devices per user.
- The credential report and get-account-summary show exactly who still lacks MFA.
- A deny policy with NotAction and BoolIfExists on aws:MultiFactorAuthPresent turns MFA from a request into a rule.
- For the CLI, use sts get-session-token or a role with mfa_serial; passkeys only cover console sign in.
- Next up is **IAM Best Practices**, which brings MFA, roles, groups and access reviews together into one checklist you can apply to any AWS account.
