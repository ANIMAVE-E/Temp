# Multi Factor Authentication

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-multi-factor-authentication

Imagine an attacker who successfully phishes a company admin's Google account password. Without anything else standing in the way that single stolen password would hand over full access to the entire GCP organization.

Multi factor authentication stops this exact scenario. Even with the correct password the attacker still needs a second factor such as a physical security key or a phone that they simply do not have.

This topic covers how multi factor authentication works inside GCP and why it is one of the single highest impact security controls a team can turn on.

![A correct password alone is never enough since the second factor check still has to pass before access is granted](../images/gcp-multi-factor-authentication/1786798219202-349483762.png)

*A correct password alone is never enough since the second factor check still has to pass before access is granted*

---

## 1. Core Concepts

A handful of core ideas explain why multi factor authentication is so much stronger than a password alone.

### 1.1 What counts as an authentication factor

An authentication factor is something you know such as a password something you have such as a phone or security key or something you are such as a fingerprint with real multi factor authentication combining at least two different categories.

### 1.2 Why a physical security key is the strongest option

A hardware security key based on the FIDO standard cannot be phished the way a text message code can since it cryptographically verifies the exact website requesting authentication before it responds at all.

### 1.3 Authenticator apps versus text message codes

An authenticator app generates a rotating code locally on the device while a text message code travels over the phone network which is vulnerable to a sim swap attack that an authenticator app is not exposed to.

### 1.4 Enforcing multi factor authentication at the organization level

An administrator can require every user in the organization to enroll in multi factor authentication rather than leaving it as an optional setting each individual user might forget to turn on.

### 1.5 Phishing resistant factors versus standard factors

A phishing resistant factor like a security key cannot be tricked into approving a fake login page while a standard code based factor can sometimes be relayed by a sophisticated real time phishing attack.

### 1.6 How a fingerprint or face unlock fits in

A biometric check on a phone or laptop usually unlocks a locally stored cryptographic key rather than being sent anywhere itself which means it works alongside the security key model rather than replacing it.

### 1.7 Push notification based approval

A push notification approach sends a prompt directly to an enrolled phone asking the user to approve or deny the sign in which is more convenient than typing a code though still weaker than a hardware security key.

### 1.8 The advanced protection program for high risk users

Google offers an even stricter enrollment tier aimed at high risk users such as journalists and executives requiring only hardware security keys and adding extra restrictions on third party app access.

| Factor Type | Phishing Resistant |
|---|---|
| Hardware security key | Yes |
| Authenticator app code | No |
| Text message code | No |

---

## 2. How It Works

Rolling out mandatory multi factor authentication across an organization follows a repeatable process.

> 💡 **Rolling out organization wide multi factor authentication**
> 
> Choose which factor types will be allowed such as security keys and authenticator apps.Communicate the upcoming requirement to every user with enough lead time to enroll.Enable enforcement for a small pilot group first to catch any workflow issues.Roll enforcement out to the full organization once the pilot looks clean.Monitor enrollment completion and follow up with anyone who has not yet enrolled.

### 2.1 Why a grace period matters during rollout

Giving users a short grace period to enroll before enforcement fully kicks in avoids suddenly locking out people who simply have not gotten around to setting up a second factor yet.

### 2.2 How enrollment reminders reach users

During the grace period a user typically sees a reminder banner every time they sign in nudging them to complete enrollment before the deadline arrives.

### 2.3 Self service enrollment versus administrator enrollment

Most organizations let each user enroll their own factor through a guided self service flow though an administrator can also pre enroll a factor for a user directly when needed.

---

## 3. Architecture

Multi factor authentication sits directly in front of every sign in attempt regardless of which GCP surface a user is trying to reach.

![Every sign in attempt passes through a second factor challenge before reaching the GCP console](../images/gcp-multi-factor-authentication/1786798219695-613856942.png)

*Every sign in attempt passes through a second factor challenge before reaching the GCP console*

### 3.1 Coverage across console CLI and API access

Multi factor authentication protects the initial sign in session which then backs every downstream surface including the console the CLI and API access performed under that same authenticated session.

### 3.2 The tradeoff behind remembering a trusted device

Allowing a device to skip the second factor challenge for a period of time improves convenience but also means a compromised trusted device becomes a bigger risk than it would be without that setting.

### 3.3 How long an authenticated session stays valid

Once a session passes the second factor check it remains valid for a configurable duration after which the user has to sign in and pass the second factor challenge again.

### 3.4 How third party apps fit into the picture

A third party application connecting through OAuth still relies on the underlying Google sign in which already enforces multi factor authentication so the protection extends naturally to connected apps too.

### 3.5 How single sign on relates to multi factor authentication

A company using single sign on through an external identity provider can still require multi factor authentication either at that external provider or layered on top of it depending on how the integration is configured.

---

## 4. Key Features

- Supports hardware security keys authenticator apps and backup codes
- Can be enforced organization wide by an administrator
- Protects every sign in surface tied to the same authenticated session
- Backup codes provide a safety net if a primary factor is temporarily unavailable

### 4.1 Backup codes as a recovery safety net

A set of one time backup codes generated in advance lets a user regain access if their primary second factor device is lost or unavailable without needing to fully disable multi factor authentication.

### 4.2 Enrolling more than one factor at once

A user can enroll a security key as their primary factor while also keeping an authenticator app enrolled as a backup so losing one device does not immediately lock them out.

---

## 5. Hands-on / CLI

Multi factor authentication enrollment itself happens through the Google Admin console rather than the gcloud CLI but several related settings can still be managed and inspected from the command line.

### 5.1 Checking whether an organization policy touches authentication

```bash
# Lists organization policies that may relate to authentication requirements
gcloud resource-manager org-policies list --organization=ORG_ID
```

### 5.2 Listing users through the Admin SDK API

```bash
# Lists users in the domain whose 2 step verification enrollment can then be checked
gcloud alpha admin directory users list --domain=example.com
```

### 5.3 Pulling recent login audit events

```bash
# Reads recent login events from Cloud Logging for review
gcloud logging read "protoPayload.methodName=google.login.LoginService.loginSuccess" --limit=20
```

### 5.4 Checking related context aware access levels

```bash
# Lists access levels that may combine with multi factor authentication
gcloud access-context-manager levels list --policy=POLICY_ID
```

### 5.5 Pulling failed second factor attempts

```bash
# Reads recent failed login attempts which can indicate a phishing attempt
gcloud logging read "protoPayload.methodName=google.login.LoginService.loginFailure" --limit=20
```

### 5.6 Exporting an enrollment status report

```bash
# Exports 2 step verification enrollment status for every user in the domain
gcloud alpha admin reports activities list \
  --application-name=login \
  --user-key=all
```

---

## 6. IAM & Security

Multi factor authentication is widely regarded as one of the single most effective security controls any organization can turn on.

### 6.1 Why this stops credential stuffing attacks cold

A credential stuffing attack relies entirely on a stolen password working on its own so requiring a second factor the attacker does not possess makes the stolen password alone worthless.

### 6.2 Prioritizing enforcement for privileged accounts first

A team rolling this out gradually should enforce it first for accounts holding Owner or Organization Administrator roles since those accounts represent the highest impact if ever compromised.

- Require phishing resistant security keys for the most privileged accounts specifically
- Never allow an account with broad IAM access to skip enforcement

### 6.3 Why service accounts do not use multi factor authentication

Multi factor authentication protects human sign in specifically while service accounts rely on the key and impersonation based patterns covered earlier in this module instead since there is no human present to complete a second factor challenge.

### 6.4 Safely recovering when a user loses their factor

An administrator recovery process should verify identity through a separate trusted channel before resetting a lost factor since that reset step itself becomes a new potential attack path if handled carelessly.

### 6.5 Applying the same requirement to vendor and contractor accounts

An external contractor or vendor account with access to the organization should be held to the exact same multi factor authentication requirement as an employee account since it carries the same real risk.

---

## 7. Networking

Multi factor authentication has no direct networking configuration of its own but pairs naturally with network based access controls.

### 7.1 Pairing with context aware access rules

A team can combine multi factor authentication with context aware access rules requiring both a second factor and a connection coming from a managed network before access is granted.

### 7.2 Why a corporate VPN is not a substitute

Being connected to a corporate VPN proves network location but nothing about who is really behind the keyboard so multi factor authentication remains necessary even for users already inside a trusted network.

---

## 8. Scaling & Availability

Multi factor authentication enforcement scales automatically to every user in an organization once turned on at the org level.

### 8.1 Supporting enrollment at scale across a large workforce

A large company rolling this out typically staggers enforcement across departments over a few weeks so a help desk is not overwhelmed handling enrollment questions all at once.

### 8.2 Handling factor cleanup during employee offboarding

When an employee leaves their enrolled factors need to be removed alongside their account access so a departing employee's old phone or security key cannot be used to sign in later.

### 8.3 Keeping a spare security key available

A team should keep a small stock of spare security keys ready so a lost or damaged key does not leave someone unable to work while waiting on a replacement to arrive.

---

## 9. Pricing & Cost Optimization

Multi factor authentication itself is free to enable though hardware security keys carry a small one time purchase cost per device.

### 9.1 The cost a single prevented breach can offset

The one time cost of purchasing security keys for an entire team is tiny compared to the cost of even one serious account compromise that leads to a real security incident.

### 9.2 Authenticator apps as a zero cost option

A team not ready to purchase hardware security keys can still get most of the protection benefit from free authenticator apps installed on phones employees already carry.

### 9.3 The support cost of a poorly planned rollout

A rollout without spare keys or a clear recovery process tends to generate a wave of help desk tickets from locked out users which costs far more staff time than planning for spares up front.

---

## 10. Monitoring & Troubleshooting

Tracking enrollment completion and watching for suspicious sign in attempts are the two main ongoing monitoring tasks around multi factor authentication.

### 10.1 Tracking who has and has not enrolled

The Admin console provides a report showing exactly which users have completed enrollment letting a team follow up directly with anyone still missing before enforcement begins.

- Review failed second factor attempts for signs of an ongoing phishing campaign
- Watch for a spike in backup code usage which can indicate lost devices across a team

> **Common beginner mistake**
> 
> Enabling multi factor authentication without first generating and safely storing backup codes is a common early mistake that leads to a real lockout when a device is lost.

### 10.2 Spotting a suspicious push notification prompt

A user receiving a push notification approval prompt they did not trigger themselves should always deny it and change their password since it usually means an attacker already has the correct password.

---

## 11. Real-World Use Cases

Financial and healthcare companies handling regulated data almost universally require phishing resistant security keys for every administrator account as a compliance baseline.

Technology companies that suffered a past credential stuffing incident commonly respond by mandating multi factor authentication organization wide within weeks of the incident.

Startups adopting security best practices early often require multi factor authentication from day one for every employee rather than retrofitting it later once the team has grown much larger.

Managed service providers handling infrastructure for many client organizations commonly mandate security keys for their own staff since a single compromised support engineer account could otherwise expose every client they support.

Open source projects with maintainer accounts holding publish access to widely used packages increasingly require hardware security keys after several well known supply chain incidents traced back to a stolen maintainer password.

---

## 12. Common Mistakes

A few mistakes repeat often when teams roll out multi factor authentication.

- Allowing text message codes as the only factor option when phishing resistant keys are available
- Rolling out enforcement to the entire organization at once without a pilot group
- Never generating backup codes leaving no recovery path if a device is lost
- Leaving a small set of legacy accounts exempted from enforcement indefinitely
- Treating vendor and contractor accounts as lower priority than employee accounts

Multi factor authentication turns a single stolen password from a full account takeover into a dead end which makes it one of the highest value security controls available for very little cost.

Treating enforcement as a one time project rather than an ongoing practice covering every new hire and every new vendor is what keeps the protection consistent as an organization keeps growing.
