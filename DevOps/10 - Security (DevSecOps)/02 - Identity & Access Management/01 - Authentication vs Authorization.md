# Authentication vs Authorization

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-authentication-vs-authorization

Siya was the only platform engineer at a healthtech startup in Hyderabad that stored lab reports for about 2.3 lakh patients. On a Tuesday morning an email arrived from a security researcher. The researcher had logged in to the patient app with their own account, opened their own blood test report, and then changed the number at the end of the URL from 58213 to 58214. The app happily showed a stranger's thyroid report. A small script later pulled 1,840 reports before the researcher stopped and wrote in.

The API team was confused. Every endpoint checked the JWT, and the logs showed that every one of those 1,840 requests carried a valid token. That was exactly the problem. The code proved *who* the caller was and then never asked whether that caller was allowed to read *that* report. To make it worse, a second bug was hiding nearby: whenever the API returned 403, the mobile app treated it like an expired session and logged the user out, so about 300 confused support tickets a week were blamed on "random logouts". Both bugs came from the same mix up between two words that sound alike.

![Map of this topic. A black header node labelled Authentication vs Authorization points to six parts. Two questions, identity then permission. In the cloud, AWS and Kubernetes. 401 or 403, the right error. Siya's incident, leaked lab reports. Methods and models, tokens, RBAC and ABAC. And interview questions, what they really ask.](../images/security-devsecops-authentication-vs-authorization/1796025972378-342131231.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Questions, Always in This Order

> 💡 **In one line**
> 
> Authentication proves who a caller is, using something like a password, key, token or certificate, and authorization then decides what that proven identity is allowed to do on a specific resource.

People shorten them to **AuthN** (authentication) and **AuthZ** (authorization). The order never changes. A system cannot decide what you may do until it knows who you are, so authentication always runs first. Passing it only gets you to the second check, not through it.

Think of an office building in Hitec City. The desk checks your ID card and lets you into the lobby. That is authentication. Your card opens the fourth floor but not the server room. That is authorization.

> Authentication answers "who are you?". Authorization answers "are you allowed to do this, to this thing, right now?"

---

## 2. Where a DevOps Engineer Meets Both

These two checks are not only an application developer's concern. You hit them every day across your tools, and the error you see tells you which one failed.

| System | Authentication uses | Authorization uses | Typical failure message |
|---|---|---|---|
| SSH to a Linux server | SSH key or password | File permissions, sudoers | Permission denied (publickey) for AuthN |
| AWS CLI and APIs | Access keys or temporary STS credentials | IAM policies | AccessDenied ... is not authorized to perform |
| Kubernetes API | Client certificate, token or OIDC | RBAC Roles and RoleBindings | Unauthorized vs Forbidden |
| Web APIs | Session cookie, JWT, OAuth token | Role and ownership checks in code | HTTP 401 vs HTTP 403 |
| GitHub and CI tools | Personal access token or OIDC token | Repository and org permissions | Bad credentials vs Resource not accessible |

The fix is completely different for each. A failed authentication means the credential is missing, wrong or expired. A failed authorization means the credential is fine and a permission needs to change, or the request should not be happening at all.

---

## 3. How a Request Passes Both Gates

Every protected request goes through two gates. If the first one fails, the second one never runs.

![Decision flow from top to bottom. A request arrives for GET /v1/reports/58213. It reaches the authentication gate, highlighted in yellow, which asks whether the token is valid. If no, the response is 401 Unauthorized and the client should log in again. If yes, the request reaches the authorization gate, also yellow, which asks whether this identity may read this report. If no, the response is 403 Forbidden, known but not allowed. If yes, the response is 200 OK and the report is returned, shown in black.](../images/security-devsecops-authentication-vs-authorization/1796025973204-916109143.png)

*Authentication can only send you to 401. Authorization can only send you to 403.*

- **Authentication gate:** checks the credential itself: signature, expiry, issuer, audience, revocation. The output is an identity, such as user ID 7781 with role patient.
- **Authorization gate:** takes that identity plus the action and the resource, then applies rules. Reading report 58213 is allowed only if the report belongs to user 7781, or the caller is a doctor at the same clinic.
- **The resource matters:** Siya's API only asked "is this a valid user?". The right question was "is this user allowed to read *this* report?"

---

## 4. Reading 401 and 403 Correctly

HTTP has a status code for each failure, and the names are famously confusing. **401 Unauthorized** actually means unauthenticated: the server does not know who you are, and it should send a `WWW-Authenticate` header saying how to authenticate. **403 Forbidden** means the server knows who you are and still refuses. Logging in again will not help with a 403.

#### No token or a bad token

```bash
curl -i https://api.example.com/v1/reports/58213
```

*A request with no Authorization header at all.*

```plaintext
HTTP/2 401
content-type: application/json
www-authenticate: Bearer realm="reports-api", error="invalid_token"

{"error":"missing or invalid token"}
```

#### A valid token, but someone else's report

```bash
curl -i -H "Authorization: Bearer $TOKEN" https://api.example.com/v1/reports/58214
```

*The same patient asking for a report that belongs to another patient, after Siya's fix.*

```plaintext
HTTP/2 403
content-type: application/json

{"error":"not allowed to read this report"}
```

> **Note**
> 
> Some APIs return 404 instead of 403 for objects the caller may not see, so attackers cannot even confirm the ID exists. That is a valid design choice. What is never valid is returning 200 with somebody else's data.

Siya's logout bug came from the client side. The app treated every 401 and 403 the same way and cleared the session. The right client behaviour is simple: on 401, refresh the token or send the user to login; on 403, show "you do not have access" and keep the session.

---

## 5. Authentication Methods and Authorization Models

Both sides have several common designs. You will see these names again across this module.

| Side | Method or model | How it works | Where you see it |
|---|---|---|---|
| AuthN | Password plus MFA | Something you know plus something you have | Cloud consoles, VPN, admin panels |
| AuthN | SSH keys | Server checks a signature made with your private key | Linux servers, Git over SSH |
| AuthN | Tokens (JWT, OAuth access tokens) | Signed, short lived token sent with each request | APIs, mobile apps |
| AuthN | OpenID Connect (OIDC) | Identity provider signs an ID token after login | SSO, Kubernetes, GitHub Actions to cloud |
| AuthN | Mutual TLS | Both sides present certificates | Service meshes, Kubernetes components |
| AuthZ | RBAC | Permissions attached to roles, roles given to users | Kubernetes, most admin panels |
| AuthZ | ABAC | Rules on attributes like team, tag, time | AWS IAM conditions and tags |
| AuthZ | Ownership checks | Resource owner ID must match caller ID | Per object access in your own API |

One classic trap: **OAuth 2.0** is an authorization framework. It lets an app get a token to act on your behalf, for example reading your Google Calendar. **OpenID Connect** is a thin identity layer on top of OAuth 2.0 that adds an ID token, and that is what turns it into authentication. "Login with Google" is OIDC.

---

## 6. Seeing Both Checks in AWS and Kubernetes

Good platforms let you ask each question separately. In AWS, `aws sts get-caller-identity` answers "who am I?" and needs no IAM permission at all, so it works even when everything else is denied. The output below is from a lab account; your account ID and names will differ.

```bash
aws sts get-caller-identity
aws iam list-users
```

```plaintext
{
    "UserId": "AIDA4EXAMPLE7QKZ2BXYZ",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/siya"
}

An error occurred (AccessDenied) when calling the ListUsers operation: User: arn:aws:iam::123456789012:user/siya is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::123456789012:user/ because no identity-based policy allows the iam:ListUsers action
```

The first call proves authentication worked. The second proves authorization did not. If the keys themselves were wrong, even the first call would fail with `InvalidClientTokenId`, and with old temporary credentials you would see `ExpiredToken`.

Kubernetes runs every API request through a fixed chain: authentication, then authorization, then admission control. Kubernetes has no user objects of its own; it trusts certificates, tokens or an OIDC provider for identity, and RBAC usually handles permissions.

![Kubernetes request flow in two rows. Top row from left to right: kubectl get pods sends a request to the API server. Authentication, in yellow, checks a client certificate, token or OIDC. Authorization, in yellow, checks RBAC rules. Bottom row: admission control applies policies on the object, then the request runs and is read from or saved in etcd, shown in black.](../images/security-devsecops-authentication-vs-authorization/1796025973918-96187549.png)

*Admission control only sees requests that already passed both identity and permission checks.*

```bash
kubectl auth whoami
kubectl auth can-i delete pods -n payments
kubectl auth can-i list secrets -n payments --as=system:serviceaccount:payments:reporter
```

*`whoami` shows what authentication decided. `can-i` asks the authorization layer, optionally pretending to be another identity.*

```plaintext
ATTRIBUTE   VALUE
Username    kubernetes-admin
Groups      [kubeadm:cluster-admins system:authenticated]
yes
no
```

---

## 7. Siya's Fix, Done Properly

Siya did not touch the login flow at all, because authentication was already working. The fix was an authorization check on every object, written once and used by every handler.

```python
import os

import jwt
from jwt import InvalidTokenError

SECRET = os.environ["JWT_SECRET"]


class AuthError(Exception):
    def __init__(self, status, message):
        super().__init__(message)
        self.status = status


def authenticate(header):
    if not header or not header.startswith("Bearer "):
        raise AuthError(401, "missing token")
    try:
        return jwt.decode(header[7:], SECRET, algorithms=["HS256"], audience="reports-api")
    except InvalidTokenError:
        raise AuthError(401, "invalid or expired token")


def authorize_report(claims, report):
    if report["patient_id"] == claims["sub"]:
        return
    if claims.get("role") == "doctor" and report["clinic_id"] == claims.get("clinic_id"):
        return
    raise AuthError(403, "not allowed to read this report")
```

*auth.py with PyJWT. authenticate only proves identity and can only raise 401. authorize_report only checks permission on one object and can only raise 403.*

1. **Confirm the scope:** search the access logs for callers who read reports they did not own; that showed only the researcher's 1,840 requests.
2. **Ship the object check:** every report, prescription and invoice handler now calls an authorize function after loading the record.
3. **Fix the status codes:** 401 only for missing, invalid or expired tokens; 403 for everything that is a permission decision.
4. **Fix the client:** the mobile app refreshes the token on 401 and shows an access message on 403 instead of logging out.
5. **Add tests:** for each endpoint, one test with no token (401), one with another user's token (403) and one with the owner's token (200).
6. **Report it:** the incident went to the leadership team and the legal side handled notification duties under India's data protection rules.

> 💡 **What changed**
> 
> The JWT library, the login page and the tokens stayed exactly as they were. Siya added the missing second question. Within a month the "random logout" tickets dropped from about 300 a week to under 20, and a follow up test by the same researcher found nothing.

---

## 8. Common Myths

**✅ Pros**

- Reality: a valid login only proves identity; every action still needs its own permission check.
- Reality: 401 means unauthenticated and 403 means authenticated but refused.
- Reality: OAuth 2.0 is for delegated authorization; OIDC adds the authentication part.
- Reality: MFA makes authentication stronger but grants nothing by itself.

**❌ Cons**

- Myth: if a user is logged in, they can be trusted with any record they ask for.
- Myth: 401 Unauthorized is the code for missing permissions.
- Myth: "Login with OAuth" and OAuth 2.0 itself are both authentication.
- Myth: turning on MFA fixes access control problems.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only that a token is valid | Any user can read any object by changing an ID | Check ownership or role on every object |
| Returning 401 for permission failures | Clients log users out for no reason | Use 403, or 404 to hide the object |
| Doing authorization only in the frontend | Attackers call the API directly and skip it | Enforce every rule on the server |
| Trusting a role sent in the request body | Anyone can send role=admin | Read roles from the verified token or a database |
| Debugging AccessDenied by rotating keys | Wastes time, the keys were never the problem | Run sts get-caller-identity first, then fix the policy |

---

## 10. Interview Questions on This Topic

This is a favourite opener for security and DevOps interviews because it shows quickly whether a candidate has debugged real access problems.

| Question | What a strong answer includes |
|---|---|
| Authentication vs authorization? | Identity first, then permission on a specific resource and action |
| 401 vs 403? | 401 is unauthenticated with WWW-Authenticate; 403 is known but refused |
| Is OAuth 2.0 authentication? | No, it is delegated authorization; OIDC adds an ID token for login |
| What is an IDOR or BOLA bug? | Valid user reads another user's object because ownership is not checked |
| How does Kubernetes handle a request? | Authentication, then authorization such as RBAC, then admission control |

#### A weak answer and a strong one

> Authentication is login and authorization is access. They are kind of the same thing, both are about security.

> Authentication proves who the caller is, through a password with MFA, a key or a signed token. Authorization then decides whether that identity can do this action on this resource, through RBAC, IAM policies or ownership checks. A failed authentication should return 401, a failed authorization 403. I have seen an API that checked JWTs perfectly but never checked report ownership, so any patient could read any report by changing the ID. The fix was an object level check, not a better login.

The strong answer keeps the two ideas apart, names real mechanisms for each, connects them to status codes and ends with a real failure. That is what interviewers want to hear.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing.

- **Watch a 401:** run `curl -i https://httpbin.org/bearer` and look for the 401 status and the `WWW-Authenticate` header. Run it again with `-H "Authorization: Bearer test"` and see it pass.
- **Ask AWS who you are:** in AWS CloudShell on a free tier account, run `aws sts get-caller-identity`, then try a call your user cannot make and read the AccessDenied message.
- **Ask Kubernetes:** create a local cluster with `kind create cluster`, then run `kubectl auth whoami` and `kubectl auth can-i list secrets --as=system:serviceaccount:default:default`.
- **Write it down:** for each failure you saw, note whether it was an authentication or an authorization failure and how you could tell.

---

## 12. Key Takeaways

- Authentication proves identity; authorization decides what that identity may do on a specific resource.
- Authentication always runs first, and passing it grants nothing on its own.
- 401 means unauthenticated, 403 means authenticated but refused, and clients must treat them differently.
- Object level checks stop the most common access bug: a valid user reading someone else's data.
- aws sts get-caller-identity, kubectl auth whoami and kubectl auth can-i let you test each question separately.
- Next up is **IAM**, which shows how clouds like AWS manage identities, credentials and permissions for both questions in one place.
