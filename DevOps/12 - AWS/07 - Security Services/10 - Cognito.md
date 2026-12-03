# Cognito

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cognito

Anvi ran platform engineering at a grocery delivery startup in Jaipur with about 2.6 lakh customers. Login was home grown: a Node.js service that stored bcrypt hashes in PostgreSQL and signed JWTs with a secret that had not been rotated in three years. It worked, so nobody touched it. Then one Saturday night the login API took 41,000 requests in 20 minutes from a few hundred IP addresses, each trying an email and password pair leaked from some other website.

By morning, 140 accounts had been taken over and about ₹3.4 lakh of wallet balance had been spent on orders shipped to unfamiliar addresses. The fix list was long: rate limiting, MFA, breached password checks, token revocation, a proper forgot password flow and SMS OTP that met India's DLT rules. Anvi estimated three months of work for a team that had none to spare. The CTO asked a simpler question: "Why are we building login ourselves at all?"

![Map of this topic. A black header node, Amazon Cognito, points to six parts. What it is, managed sign in. Tokens and APIs, JWTs and authorizers. Two pool types, user and identity. Triggers and migration, Lambda hooks. How sign in works, code flow with PKCE. And interview questions, what they ask.](../images/aws-cognito/1796023566128-981448532.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon Cognito Actually Is

> 💡 **In one line**
> 
> Amazon Cognito is an AWS managed identity service that stores your app's users, handles sign up, sign in, MFA and password resets, issues standard OAuth 2.0 and OpenID Connect tokens, and can exchange those tokens for temporary AWS credentials.

Cognito is **customer identity**: the people who use your app. It is not how your engineers log in to the AWS console; that is IAM Identity Center. Mixing the two up is a common interview slip.

Instead of writing password storage, lockouts and token signing yourself, you point your app at Cognito. It gives you a hosted sign in page called **managed login**, an API and SDKs if you want your own screens, and JWTs your backend can verify without calling Cognito on every request.

User pools come in three feature plans. **Lite** covers basic sign up and sign in. **Essentials**, the default for new pools, adds the newer managed login, passwordless sign in with email OTP, SMS OTP or passkeys, and access token customisation. **Plus** adds threat protection, such as detecting compromised credentials and risky sign ins, which is exactly what Anvi needed against credential stuffing.

---

## 2. User Pools and Identity Pools

Cognito has two parts with confusingly similar names. Most apps need only the first.

|  | User pool | Identity pool |
|---|---|---|
| Answers | Who is this user? | What AWS resources can this user touch? |
| Gives you | ID, access and refresh tokens (JWTs) | Temporary AWS credentials from STS |
| Typical use | Sign in for web and mobile apps, protecting APIs | Letting an app upload straight to S3 or call AWS services |
| Users come from | Its own directory, Google, Apple, Facebook, SAML or OIDC | A user pool, social providers, SAML, or guests |
| CLI namespace | `aws cognito-idp` | `aws cognito-identity` |

> User pool for login. Identity pool only when the client must talk to AWS directly.

---

## 3. How Sign In Works

For web and mobile apps the recommended flow is the OAuth 2.0 **authorization code grant with PKCE**. The app never sees a password when it uses managed login, and a stolen authorization code is useless without the secret verifier the app generated.

![Sign in flow in two rows. Top row: the app redirects to /oauth2/authorize. Managed login, highlighted in yellow, takes a password, an OTP or a passkey. A code is returned to the callback URL. Bottom row: the app calls /oauth2/token with the code plus the PKCE verifier. Tokens are issued, ID, access and refresh, highlighted in yellow. API Gateway checks the JWT, shown in black.](../images/aws-cognito/1796023566949-697642396.png)

*The authorization code flow with PKCE, the right default for browser and mobile apps.*

- **ID token:** who the user is: `sub`, email, name and other attributes. Your frontend reads it to show the profile.
- **Access token:** what the user may do: scopes and `cognito:groups`. Send it to your API in the `Authorization` header.
- **Refresh token:** gets new ID and access tokens without a fresh login. It lasts 30 days by default, while ID and access tokens last one hour by default.

Every token is signed with keys Cognito publishes at `https://cognito-idp.<region>.amazonaws.com/<userPoolId>/.well-known/jwks.json`. Your API checks the signature, issuer, expiry and client ID locally, with no network call per request.

---

## 4. Creating a User Pool With the CLI

These three commands create a pool where users sign in with email, an app client for a single page app and a domain for managed login.

```bash
aws cognito-idp create-user-pool \
  --pool-name freshkart-customers \
  --username-attributes email \
  --auto-verified-attributes email \
  --policies 'PasswordPolicy={MinimumLength=10,RequireUppercase=true,RequireLowercase=true,RequireNumbers=true,RequireSymbols=false}' \
  --user-pool-tier ESSENTIALS \
  --deletion-protection ACTIVE \
  --query 'UserPool.[Id,Arn]' \
  --output text
```

*Email is the username and is verified by a code at sign up. Deletion protection stops an accidental delete of every user.*

The output in the Mumbai Region looks like this; your pool ID and account will differ.

```plaintext
ap-south-1_Xk3P9qLmT	arn:aws:cognito-idp:ap-south-1:111122223333:userpool/ap-south-1_Xk3P9qLmT
```

```bash
aws cognito-idp create-user-pool-client \
  --user-pool-id ap-south-1_Xk3P9qLmT \
  --client-name web-spa \
  --no-generate-secret \
  --allowed-o-auth-flows code \
  --allowed-o-auth-flows-user-pool-client \
  --allowed-o-auth-scopes openid email profile \
  --callback-urls https://app.freshkart.in/callback \
  --logout-urls https://app.freshkart.in/ \
  --supported-identity-providers COGNITO \
  --explicit-auth-flows ALLOW_USER_SRP_AUTH ALLOW_REFRESH_TOKEN_AUTH \
  --prevent-user-existence-errors ENABLED \
  --enable-token-revocation

aws cognito-idp create-user-pool-domain \
  --domain freshkart-login \
  --user-pool-id ap-south-1_Xk3P9qLmT \
  --managed-login-version 2
```

*A browser app cannot keep a secret, so the client has none and relies on PKCE. Managed login version 2 is the newer branded login page.*

Managed login is now live at `https://freshkart-login.auth.ap-south-1.amazoncognito.com`. `--prevent-user-existence-errors ENABLED` makes a wrong email and a wrong password return the same error, so attackers cannot use your login form to discover which emails have accounts.

> **Note**
> 
> Cognito's built in email sender is limited to a small number of messages per day and is meant for testing. For production, connect Amazon SES. For SMS OTP to Indian numbers, your sender ID and templates must be registered on the DLT platform, or the operators will drop the messages.

---

## 5. Tokens and Protecting Your API

This is the decoded payload of an access token from the pool above. Your values will differ.

```plaintext
{
  "sub": "4f1c2a9e-8b3d-4e6f-a7c1-2d5e9b0f3a68",
  "cognito:groups": ["customers"],
  "iss": "https://cognito-idp.ap-south-1.amazonaws.com/ap-south-1_Xk3P9qLmT",
  "client_id": "5r8kq2m7ntv1c4hj9ab3e6dlso",
  "token_use": "access",
  "scope": "openid email profile",
  "auth_time": 1796011920,
  "iat": 1796011920,
  "exp": 1796015520,
  "username": "4f1c2a9e-8b3d-4e6f-a7c1-2d5e9b0f3a68"
}
```

Notice `exp` is exactly 3,600 seconds after `iat`, the default one hour life. An access token carries `client_id` rather than `aud`; an ID token carries `aud`. Verifiers that only check `aud` will reject access tokens.

You rarely verify tokens by hand. An API Gateway HTTP API has a built in JWT authorizer that does it for every request. This Terraform creates the pool, the client and the authorizer.

```hcl
resource "aws_cognito_user_pool" "customers" {
  name                     = "freshkart-customers"
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  deletion_protection      = "ACTIVE"

  password_policy {
    minimum_length    = 10
    require_uppercase = true
    require_lowercase = true
    require_numbers   = true
    require_symbols   = false
  }
}

resource "aws_cognito_user_pool_client" "web" {
  name                                 = "web-spa"
  user_pool_id                         = aws_cognito_user_pool.customers.id
  generate_secret                      = false
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  callback_urls                        = ["https://app.freshkart.in/callback"]
  supported_identity_providers         = ["COGNITO"]
  explicit_auth_flows                  = ["ALLOW_USER_SRP_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
  prevent_user_existence_errors        = "ENABLED"
}

resource "aws_apigatewayv2_api" "orders" {
  name          = "orders-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.orders.id
  name             = "cognito-jwt"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [aws_cognito_user_pool_client.web.id]
    issuer   = "https://${aws_cognito_user_pool.customers.endpoint}"
  }
}
```

*For a REST API, the equivalent is a Cognito user pool authorizer. An Application Load Balancer can also authenticate users with Cognito before traffic reaches your app.*

---

## 6. Identity Pools and Lambda Triggers

Sometimes the client must call AWS directly, for example to upload a delivery photo straight to S3 instead of streaming it through your API. That is the identity pool's job.

![Identity pool flow in two rows. Top row: the user pool signs the user in. The ID token proves who they are. The identity pool, highlighted in yellow, maps the user to an IAM role. Bottom row: AWS STS issues temporary credentials. The app does a direct S3 upload, limited to only their own folder, shown in black.](../images/aws-cognito/1796023567949-206059633.png)

*The user pool proves identity. The identity pool turns that identity into short lived AWS permissions.*

The IAM role can use the policy variable `${cognito-identity.amazonaws.com:sub}` in an S3 resource path, so each user can only write under a folder named after their own identity ID.

#### Lambda triggers

Triggers let you run your own code at points in the user's life cycle: pre sign up to block disposable emails, post confirmation to create a profile row, pre token generation to add claims, custom message to change email text, and **user migration** to move users from an old system. Triggers are called synchronously and must answer within 5 seconds.

Anvi used the migration trigger so nobody had to reset a password. When a user signs in and is not yet in the pool, Cognito passes the email and password to this function, which checks them against the old service.

```python
import json
import os
import urllib.error
import urllib.request

LEGACY_URL = os.environ["LEGACY_AUTH_URL"]


def legacy_login(email, password):
    body = json.dumps({"email": email, "password": password}).encode()
    req = urllib.request.Request(LEGACY_URL, data=body, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=3) as resp:
            return json.load(resp)
    except urllib.error.HTTPError:
        return None


def handler(event, context):
    if event["triggerSource"] == "UserMigration_Authentication":
        user = legacy_login(event["userName"], event["request"]["password"])
        if user:
            event["response"]["userAttributes"] = {
                "email": user["email"],
                "email_verified": "true",
                "name": user["name"],
            }
            event["response"]["finalUserStatus"] = "CONFIRMED"
            event["response"]["messageAction"] = "SUPPRESS"
            return event
    raise Exception("Bad credentials")
```

*On success the user is created in Cognito with the same password, and the old system is never asked again. For SDK based sign in, the app client must allow ALLOW_USER_PASSWORD_AUTH while migration runs, because Cognito needs the plain password to pass on.*

> 💡 **Where Cognito stops**
> 
> Cognito proves who a user is and what groups or scopes they have. Deciding whether user 4f1c can cancel order 9182 is still your application's job. Never treat a valid token as permission to touch every record.

---

## 7. Anvi's Login, Rebuilt Properly

The three month plan became five weeks, and most of that time went into testing.

1. **Create the pool:** email as username, Essentials plan, deletion protection on, SES for email.
2. **Migrate quietly:** the user migration trigger moved 1.9 lakh active users on their next login, with no password resets.
3. **Switch the apps:** web and mobile moved to managed login with the code flow and PKCE.
4. **Protect the API:** the HTTP API JWT authorizer replaced the old shared secret check.
5. **Stop credential stuffing:** the pool moved to the Plus plan for threat protection, with TOTP MFA optional and required for wallet top ups above ₹5,000.
6. **Retire the old service:** after 90 days, the remaining inactive users were imported in bulk and asked to reset on next login.

Two months later a similar wave of 30,000 login attempts hit the site. Cognito flagged the sign ins that used leaked passwords and blocked them, no wallet was touched, and Anvi found out from a Monday report instead of a Sunday phone call.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cognito is for your app's customers; engineers use IAM Identity Center.
- Reality: tokens are verified locally with the published JWKS keys.
- Reality: managed login can be branded, or you can build your own screens with the API.
- Reality: most apps never need an identity pool; it exists for direct AWS access.

**❌ Cons**

- Myth: Cognito is how employees sign in to the AWS console.
- Myth: every API request must call Cognito to check the token.
- Myth: the hosted login page cannot match your brand.
- Myth: you always need both a user pool and an identity pool.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Client secret in a browser or mobile app | Anyone can read the secret from the bundle | Use a public client with PKCE |
| Using the implicit grant | Tokens appear in the URL and browser history | Use the authorization code grant with PKCE |
| Sending the ID token to APIs | Scopes are missing and checks break | Send the access token; read the ID token in the frontend |
| Default email sender in production | Verification mails stop after the daily limit | Connect Amazon SES |
| Choosing username attributes casually | They cannot be changed after the pool is created | Decide email or phone sign in before launch |
| Slow trigger code | Sign in fails when a trigger passes 5 seconds | Keep triggers small and set short HTTP timeouts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| User pool vs identity pool? | Authentication and JWTs vs temporary AWS credentials through STS |
| ID token vs access token? | Identity claims for the client vs scopes and groups for APIs |
| Which OAuth flow for a SPA? | Authorization code grant with PKCE, public client, no secret |
| How does an API verify a token? | Signature via JWKS, issuer, expiry, client ID, token_use |
| How do you migrate existing users? | User migration Lambda trigger, or bulk CSV import with password reset |
| How do you stop credential stuffing? | Plus plan threat protection, MFA, existence error prevention, WAF rate rules |

#### A weak answer and a strong one

> Cognito is the AWS service for login. It gives you a token after the user signs in.

> Cognito user pools handle customer sign up, sign in and MFA, and issue OIDC tokens. For a web app I use managed login with the authorization code flow and PKCE, send the access token to an HTTP API with a JWT authorizer, and verify issuer, expiry and client ID against the JWKS keys. If the app must upload directly to S3, an identity pool trades the token for scoped STS credentials. When we moved off a home grown login, a user migration trigger let 1.9 lakh users keep their passwords.

The strong answer names the flow, knows which token goes where, separates the two pool types and ends with real work. Expect a follow up on refresh tokens and revocation.

---

## 11. Try This Today

Cognito has a monthly free tier of active users that easily covers a lab. Plan about 40 minutes.

- **Create:** a user pool with the first CLI command in this lesson, then the app client and domain with a callback of `http://localhost:3000/callback`.
- **Sign up:** open the managed login page for your domain with `/oauth2/authorize?client_id=...&response_type=code&scope=openid+email&redirect_uri=...` and create an account.
- **Exchange:** copy the `code` from the redirect and swap it for tokens with a POST to `/oauth2/token`; since this test URL sent no `code_challenge`, no verifier is needed.
- **Inspect:** decode the ID and access tokens and compare `aud`, `client_id` and `token_use`.
- **Clean up:** turn off deletion protection, then delete the domain and the user pool.

---

## 12. Key Takeaways

- Amazon Cognito manages customer sign up, sign in, MFA and tokens so you do not build login yourself.
- User pools issue ID, access and refresh tokens; identity pools exchange them for temporary AWS credentials.
- Browser and mobile apps should use the authorization code flow with PKCE and a client without a secret.
- APIs verify JWTs locally against the pool's JWKS keys, and API Gateway can do it for you.
- Lambda triggers, especially user migration, let you move from an old login system without forcing password resets.
- Next up is **Organizations**, which groups many AWS accounts under one management account with central billing and guardrails.
