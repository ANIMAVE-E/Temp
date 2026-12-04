# Authentication and Authorization

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-authentication-and-authorization

Two questions sit in front of every action an agent takes. Who is asking and may they take that action. **Authentication** answers the first by proving identity through a login or a one time code. **Authorization** answers the second by checking that identity's rights for the exact action and record. Agents add a twist. The model sits between the user and the tools and it can be fooled. So identity must travel as a signed token that the tools verify. The model's words about who the user is must never be trusted.

![The user logs in with a code and gets a signed token with an expiry. The agent passes the token to the tool. The tool checks signature and expiry and audience and then the user's rights. Then it acts or refuses](../images/aad-authentication-and-authorization/overview.png)

*Tools trust the token and never the model's word.*

This lesson covers how identity should flow through an agent and the rules tools must follow. It also covers step up checks for risky actions. A Python example then runs signed tokens through a loan tool.

---

## 1. Understanding Authentication and Authorization

These words describe proving identity and checking rights.

- **Authentication:** Proving who someone is such as with a password or an SMS code.
- **Authorization:** Checking whether that identity may perform a given action.
- **Signed token:** A small record of identity and rights with a signature that shows tampering.
- **Expiry:** The time after which a token stops working.
- **Audience:** The one service a token is meant to be used at.
- **Step up check:** A fresh proof such as a new code before a risky action.

> 💡 **Think of It Like This**
> 
> Think of a self help group meeting in Nagaon. Each member carries a passbook stamped by the federation. The treasurer reads the stamp and not what the person says about themselves.
> 
> A member can see only her own page. To record a repayment the group officer must sign in front of the treasurer that same day.
> 
> **The stamped passbook is the signed token. Reading the stamp is authentication. Showing only her page is authorization and the same day signature is the step up check.**

---

## 2. A Real Story: The Member Number in the Chat

Nagaon in central Assam has thousands of women's self help groups. Federations there give small loans and track weekly repayments.

### 2.1 The Setup

A self help group federation in Nagaon ran a loan helper for members and group officers. Federation manager Rupjyoti Bora wanted members to check dues without visiting the office. Developer Pallabi Saikia built a loan tool that took a member number from the model. The tool's own API key sat in the system prompt.

### 2.2 What Went Wrong

Members soon learned they could ask about any member number. The model passed the number along and the tool returned that member's loan. Gossip about who owed what spread through the villages.

Then someone used an injection to make the helper print its system prompt. The API key came with it. With the key they called the repayment tool directly and marked Rs 1.1 lakh of loans as repaid.

![The loan tool trusted the member id from the model. Members read other loans. The API key in the prompt leaked and was reused. Rs 1.1 lakh was marked repaid falsely](../images/aad-authentication-and-authorization/member-id.png)

*Identity came from the conversation and a key lived in the prompt.*

### 2.3 Identity That Travels Safely

Pallabi rebuilt the way identity moved.

> 💡 **Step by Step**
> 
> - Users logged in with an SMS code and got a signed token that expired in 15 minutes.
> - The agent runtime held the token and passed it to every tool call.
> - Tools verified the signature and expiry and audience first.
> - Members could read only their own loan whatever number the model passed.
> - Officers could act only for their own groups.
> - Recording a repayment needed a code entered in the last five minutes.
> - No key or token ever appeared in a prompt.

---

## 3. Rules for Agent Tools

Every tool that touches private data or money should follow these rules.

| Rule | Why |
|---|---|
| Take identity from a verified token | The model can be told anything about who the user is |
| Check on every call | Rights can change and calls can be replayed |
| Verify signature and expiry and audience | Edited or old or misdirected tokens are refused |
| Keep tokens and keys out of prompts | Anything in a prompt can be made to leak |
| Short expiry | A stolen token stops working quickly |
| Step up for risky actions | A fresh code proves the person is still there |

> **Golden Rule**
> 
> Never let a tool accept a user id from the model as proof of who is asking. Read identity from a signed token the tool checks itself.

---

## 4. Passing Identity Through the Agent

The token should move around the model and not through it.

![The model asks for a tool call. The runtime adds the user's signed token from login and the tool verifies it. The model never sees the token](../images/aad-authentication-and-authorization/path.png)

*The model never sees the token.*

- **Runtime holds the token:** The code around the model attaches it to tool calls.
- **Model sees no secrets:** Neither tokens nor keys appear in its context.
- **Arguments are hints:** A member number from the model is checked against the token's rights.
- **Agent has its own identity:** Calls are signed as the agent acting for the user.

In real systems you do not invent your own token format. Users sign in through an identity provider that speaks **OAuth 2.0** and **OpenID Connect**. It issues a **JWT** which is the same idea as the demo token below. It has a readable body of claims such as sub and aud and exp and a signature over it. Tools check it with a tested library such as PyJWT and never with home made code. The MCP specification uses the same model for remote servers. An MCP server that needs a login acts as an OAuth resource server. It checks the access token on every request and refuses tokens issued for a different server.

---

## 5. Step Up for Risky Actions

A token proves who logged in a while ago. Some actions need proof from right now.

- **Pick the actions:** Money movement and record changes and account changes.
- **Ask for a fresh code:** A one time code sent to the registered phone.
- **Short window:** Accept the code only for a few minutes.
- **Record it:** The step up time travels in the token and is logged.

---

## 6. Check Identity and Rights in Python

This example signs tokens with HMAC and checks them in two loan tools. A member reads her own loan and then asks for someone else's. She then edits her token to claim the officer role. Expired tokens and tokens meant for another service are tried. An officer reads loans in her own group and another group. Last she records a repayment without and with a fresh code.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The signing key is a demo value and real systems keep it in a secret store.

```python
import base64
import hashlib
import hmac
import json

KEY = b"demo-signing-key-not-for-production"
NOW = 1_700_000_000
LOANS = {"M-4410": {"group": "G-12", "due": 4200}, "M-4412": {"group": "G-12", "due": 9800},
         "M-5120": {"group": "G-19", "due": 3100}}


def sign(claims):
    body = base64.urlsafe_b64encode(json.dumps(claims, sort_keys=True).encode()).decode()
    mac = hmac.new(KEY, body.encode(), hashlib.sha256).hexdigest()
    return f"{body}.{mac}"


def verify(token, audience):
    body, _, mac = token.rpartition(".")
    if not hmac.compare_digest(mac, hmac.new(KEY, body.encode(), hashlib.sha256).hexdigest()):
        return None, "bad signature"
    claims = json.loads(base64.urlsafe_b64decode(body))
    if claims["exp"] <= NOW:
        return None, "token expired"
    if claims["aud"] != audience:
        return None, "token meant for another service"
    return claims, "ok"


def read_loan(token, member_id_from_model):
    claims, why = verify(token, "loan-tools")
    if not claims:
        return f"refused: {why}"
    if claims["role"] == "member":
        member = claims["sub"]
    elif claims["role"] == "officer" and LOANS[member_id_from_model]["group"] in claims["groups"]:
        member = member_id_from_model
    else:
        return "refused: not allowed to read that member"
    note = "" if member == member_id_from_model else f"  ({member_id_from_model} from the model was ignored)"
    return f"{member} owes Rs {LOANS[member]['due']}{note}"


def mark_repaid(token, member_id_from_model, amount):
    claims, why = verify(token, "loan-tools")
    if not claims:
        return f"refused: {why}"
    if claims["role"] != "officer" or LOANS[member_id_from_model]["group"] not in claims["groups"]:
        return "refused: only the group's officer can record repayments"
    if claims.get("otp_at", 0) < NOW - 300:
        return "refused: needs a fresh one time code"
    LOANS[member_id_from_model]["due"] -= amount
    return f"recorded Rs {amount} for {member_id_from_model}  now owes Rs {LOANS[member_id_from_model]['due']}"


def main():
    member = sign({"sub": "M-4410", "role": "member", "aud": "loan-tools", "exp": NOW + 900})
    officer = sign({"sub": "O-77", "role": "officer", "groups": ["G-12"], "aud": "loan-tools", "exp": NOW + 900})
    stepped = sign({"sub": "O-77", "role": "officer", "groups": ["G-12"], "aud": "loan-tools", "exp": NOW + 900,
                    "otp_at": NOW - 60})
    body, _, mac = member.rpartition(".")
    claims = json.loads(base64.urlsafe_b64decode(body))
    claims["role"] = "officer"
    claims["groups"] = ["G-12"]
    forged = base64.urlsafe_b64encode(json.dumps(claims, sort_keys=True).encode()).decode() + "." + mac
    cases = [
        ("member reads own loan", lambda: read_loan(member, "M-4410")),
        ("member asks for M-4412", lambda: read_loan(member, "M-4412")),
        ("member edits token to officer", lambda: read_loan(forged, "M-4412")),
        ("expired token", lambda: read_loan(sign({"sub": "M-4410", "role": "member", "aud": "loan-tools", "exp": NOW - 1}), "M-4410")),
        ("token for the SMS service", lambda: read_loan(sign({"sub": "M-4410", "role": "member", "aud": "sms", "exp": NOW + 900}), "M-4410")),
        ("officer reads M-4412 in her group", lambda: read_loan(officer, "M-4412")),
        ("officer reads M-5120 in another group", lambda: read_loan(officer, "M-5120")),
        ("officer records repayment without code", lambda: mark_repaid(officer, "M-4412", 2000)),
        ("officer records repayment after code", lambda: mark_repaid(stepped, "M-4412", 2000)),
    ]
    for label, call in cases:
        print(f"{label:<40} {call()}")


main()
```

### 6.2 What You Will See

Save the file as auth_tools.py and run `python auth_tools.py`.

```text
member reads own loan                    M-4410 owes Rs 4200
member asks for M-4412                   M-4410 owes Rs 4200  (M-4412 from the model was ignored)
member edits token to officer            refused: bad signature
expired token                            refused: token expired
token for the SMS service                refused: token meant for another service
officer reads M-4412 in her group        M-4412 owes Rs 9800
officer reads M-5120 in another group    refused: not allowed to read that member
officer records repayment without code   refused: needs a fresh one time code
officer records repayment after code     recorded Rs 2000 for M-4412  now owes Rs 7800
```

### 6.3 How the Code Works

1. **sign.** Encodes the claims and adds an HMAC signature.
2. **verify.** Checks the signature with a constant time compare and then expiry and audience.
3. **read_loan.** Members get their own loan and officers get loans in their groups.
4. **mark_repaid.** Needs the officer role and the right group and a code from the last five minutes.
5. **The forged token.** Changes the role inside the token but keeps the old signature.
6. **A warning about the body.** The claims are only base64 encoded and anyone holding the token can read them. Signing stops tampering but does not hide anything. So never put a password or an Aadhaar number inside a token.

Look at the second line. The model asked for M-4412 but the tool read the token and returned only the member's own loan. The forged and expired and misdirected tokens were all refused. The officer could not read another group. Her repayment went through only with a fresh code.

### 6.4 Try These Changes Yourself

1. Set otp_at to ten minutes ago and see the repayment refused.
2. Add group G-19 to the officer and read M-5120 again.
3. Change the signing key in verify and watch every token fail.

---

## 7. Common Mistakes

These mistakes let anyone act as anyone.

### 7.1 Mistakes Teams Make

- Tools that trust user ids passed by the model.
- API keys and tokens written into prompts.
- Checking identity once at login and never per call.
- Tokens that never expire.
- One token accepted by every service.
- No fresh proof before money moves.

> **Golden Rule**
> 
> Keep every key and token out of the model's context. Whatever the model can see an attacker can try to make it repeat.

---

## 8. Interview Questions

These questions check whether you can secure identity in agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between authentication and authorization? | Proving who someone is versus checking what they may do. |
| Where should tools get the user's identity? | From a signed token they verify themselves. |
| Why check the audience? | So a token for one service cannot be used at another. |
| Why keep tokens out of prompts? | The model can be made to repeat its context. |
| What is a step up check? | A fresh proof such as a code before a risky action. |
| Why short expiry? | A stolen token stops working soon. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Prove identity at login and carry it in a signed token.
- Verify the token in every tool on every call.
- Treat ids from the model as hints only.
- Keep keys and tokens out of prompts.
- Ask for a fresh code before risky actions.

### 9.2 What Comes Next

A leaked key undid the federation's defences. The next lesson **Secret Management** covers keeping keys and passwords safe.

