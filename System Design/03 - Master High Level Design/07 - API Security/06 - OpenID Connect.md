# OpenID Connect

*Master High Level Design › API Security*

Source: https://algorithmxlr8.io/hld/openid-connect

A coaching institute in Ratlam runs an online platform for about 18,000 students preparing for engineering and medical entrance exams. Students wanted to sign in with their Google accounts instead of remembering another password. A developer added the feature in two days.

The implementation used plain OAuth. The app received a Google access token and called Google to read the email address. If the email matched a student the app logged them in. A few months later a free quiz app that many students had also used started collecting Google access tokens from its own users. It sent those tokens to the coaching platform and the platform happily logged in as each student. About 300 accounts were opened by strangers before the team noticed odd test attempts at three in the morning.

The mistake was common. OAuth tells an app what it may do with a user's data. It does not prove who just signed in to **this** app. The fix was **OpenID Connect**. The platform now receives an ID token that names its own client id as the audience. A token issued to the quiz app is rejected immediately.

![The student browser logs in and consents at Google which redirects back with a one time code then the browser sends the code to the coaching app server which exchanges the code with a PKCE verifier at Google and receives an ID token and access token then sets a session cookie in the browser](../images/openid-connect/flow.png)

*Login with a one time code and an ID token*

This topic explains **OpenID Connect**. You will learn why OAuth alone is not a login system and what OpenID Connect adds on top. You will also learn the code exchange flow and every claim inside an ID token. Finally you will see how to validate tokens and manage sessions and which flow fits each kind of app.

---

## 1. OAuth Is Not Login

OAuth 2.0 was designed to handle **delegated authorization**. A user lets one app call an API on their behalf. The access token says the holder may read the calendar or the contacts. It does not say who is holding it or which app should receive it.

| Question | OAuth 2.0 Access Token | OpenID Connect ID Token |
|---|---|---|
| What may this app do? | Yes | No |
| Who is the user? | Not defined | Yes in the sub claim |
| Which app was it issued to? | Not reliably | Yes in the aud claim |
| When did the user log in? | No | Yes in auth_time when requested |
| Standard format? | Any format | Always a signed JWT |

Using an access token as proof of login opens the door to **token substitution**. Any app that can get a token for the same provider can log in as that user on your site. That is exactly what happened in Ratlam.

> 💡 **Think of a Hostel Gate Pass**
> 
> A hostel warden signs a gate pass that lets a student go to the market. The pass says the bearer may leave until 8 PM. It does not show a photo and it does not say which hostel issued it.
> 
> A guard at a different hostel cannot use that pass to decide who someone is. A student from another hostel could wave the same kind of pass. The guard needs an identity card with a photo and the hostel name printed on it.
> 
> **The gate pass is an OAuth access token. The identity card made for your hostel is the OpenID Connect ID token.**

---

## 2. What OpenID Connect Adds

OpenID Connect is a thin identity layer on top of OAuth 2.0. It was finalised by the OpenID Foundation in 2014.

| Addition | Purpose |
|---|---|
| ID token | A signed JWT that says who logged in and for which app |
| openid scope | Asks the provider to act as an identity provider |
| UserInfo endpoint | Returns profile claims for a valid access token |
| Standard claims | Names such as sub and email and name and picture |
| Discovery document | A JSON file at a well known URL listing endpoints and keys |
| JWKS endpoint | Publishes the public keys used to sign ID tokens |

Because discovery is standard a library can configure itself from the provider URL alone. It reads the document at the well known openid configuration path and learns the login URL and token URL and key URL. Switching from Google to Microsoft Entra ID or Keycloak is mostly a configuration change.

---

## 3. The Authorization Code Flow With PKCE

The recommended flow for almost every app exchanges a one time **authorization code** and protects it with **PKCE**.

1. The app creates a random **code verifier** and its hash called the **code challenge**. It also creates a random **state** and **nonce**.
2. The browser is sent to the provider with the client id and scope openid email profile and the challenge and state and nonce.
3. The user logs in at the provider and agrees to share their identity.
4. The provider redirects back to the app with a short lived one time code and the same state.
5. The app checks the state and sends the code plus the original verifier to the provider's token endpoint.
6. The provider checks that the verifier matches the challenge and returns an ID token and an access token.
7. The app validates the ID token and creates its own session.

### 3.1 Why PKCE and State and Nonce

| Value | Stops |
|---|---|
| PKCE verifier | A stolen code being exchanged by an attacker |
| State | Cross site request forgery on the redirect |
| Nonce | Replay of an old ID token |

Tokens never pass through the browser address bar in this flow. Only the one time code does and it is useless without the verifier.

---

## 4. Inside the ID Token

The ID token is a JWT. Its payload carries claims about the login.

![The ID token claims are iss for the issuer accounts google com and sub for a stable user id and aud for our client id and exp and iat for expiry and issue time and nonce for the random value our app sent and email and email_verified for the student email and true and the token is signed by the provider with RS256](../images/openid-connect/token.png)

*Key claims inside an ID token*

| Claim | Meaning | Why It Matters |
|---|---|---|
| iss | Who issued the token | Must be the provider you trust |
| sub | Stable unique id of the user at that provider | Use it as the account link and not the email |
| aud | Client id the token was issued to | Blocks tokens made for other apps |
| exp | Expiry time | Old tokens are refused |
| iat | Issue time | Helps detect clock problems |
| nonce | Value sent by your app | Stops replay |
| email_verified | Whether the provider checked the email | Never link accounts on an unverified email |

Link accounts by the pair of **iss** and **sub**. Emails can change and some providers let users add addresses they do not own. The **JWT** topic explains how JWTs are built and signed.

---

## 5. Validating the ID Token

Every check below must pass before the app trusts the token.

![The ID token is received then the signature is checked with the provider keys and iss must be the expected provider and aud must be our client id and exp must not have passed and nonce must match the one we sent before the app creates its own session](../images/openid-connect/validate.png)

*Validate every claim before creating a session*

- **Signature:** fetch the provider keys from its JWKS URL and verify with the key named in the kid header. Cache keys and refresh when a new kid appears.
- **Algorithm:** accept only the expected algorithm such as RS256 and never none.
- **Issuer:** compare iss with the exact provider URL.
- **Audience:** aud must contain your client id.
- **Time:** exp in the future and iat not far in the future with a small clock allowance.
- **Nonce:** must equal the value stored for this login attempt.

Use a well tested library for these checks. Hand written JWT parsing is a common source of security bugs.

---

## 6. Scopes and Claims

Scopes ask for groups of claims.

| Scope | Claims Returned |
|---|---|
| openid | Required and returns sub |
| profile | Name and picture and locale |
| email | email and email_verified |
| phone | phone_number and phone_number_verified |
| address | Postal address |

Ask only for what you need. A coaching platform needs openid and email and perhaps profile. Asking for more makes the consent screen scary and stores personal data you must then protect. The **Data Masking and PII Protection** topic covers handling such data.

---

## 7. Sessions and Logout

The ID token proves a login happened. It is not meant to be the session itself.

- **Create your own session:** a secure HTTP only cookie or your own short lived token.
- **Keep provider tokens on the server:** do not put access or refresh tokens in local storage.
- **Refresh tokens:** let the app get new access tokens without a new login and must be stored safely.
- **Logout from your app:** clear your session.
- **Logout from the provider:** RP initiated logout sends the user to the provider's end session URL.
- **Back channel logout:** the provider calls your app when the user logs out elsewhere.

The **Session vs Token Based Authentication** topic compares the session options in detail.

---

## 8. Which Flow for Which App

The right flow depends on where the app runs.

| App Type | Recommended Flow | Notes |
|---|---|---|
| Server rendered web app | Code flow and PKCE | Client secret stays on the server |
| Single page app | Same as the web app | The old implicit flow is no longer recommended |
| Mobile app | Same flow in the system browser | Never use an embedded web view for login |
| Backend calling backend | Client credentials | No user so this is OAuth and not OpenID Connect |
| TV or device without keyboard | Device authorization flow | User finishes login on a phone |

The OAuth security best current practice from the IETF advises against the implicit flow and against sending passwords directly to apps. The **OAuth / OAuth2** topic covers these grant types.

---

## 9. A Worked Example

Here is the Ratlam platform after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 18,000 students and 2,000 sign ins a day at the evening peak.
> - **Before:** any valid Google access token was accepted. About 300 accounts were taken over through tokens from another app.
> - **Flow:** the standard code exchange with scopes openid and email.
> - **Validation:** Google key signature plus issuer and audience and expiry and nonce checks.
> - **Account link:** stored by iss plus sub. Email is shown only when the provider marks it as verified.
> - **Session:** an HTTP only cookie valid for 7 days with the provider tokens kept on the server.
> - **Key caching:** Google keys cached for 1 hour and refreshed when an unknown kid arrives.
> - **Test:** a token issued to the quiz app is rejected because its aud is the quiz app client id.
> - **Result:** no account takeover in the following year and sign in takes about 4 seconds end to end.

| Measure | Plain OAuth Login | OpenID Connect |
|---|---|---|
| Proof of who logged in | Email from an API call | Signed ID token |
| Tokens from other apps | Accepted | Rejected by aud check |
| Account takeovers | About 300 | None |
| Account link key | Email | iss plus sub |

---

## 10. Real World Examples

OpenID Connect is behind most sign in buttons you see.

| Provider or Product | Use |
|---|---|
| Sign in with Google | OpenID Connect provider for consumer apps |
| Microsoft Entra ID | Workforce sign in for company apps |
| Okta and Auth0 | Hosted identity platforms built on OpenID Connect |
| Keycloak | Open source identity provider for self hosting |
| Sign in with Apple | Uses OpenID Connect style ID tokens |

Enterprise **Single Sign-On (SSO)** often uses OpenID Connect for new apps and SAML for older ones.

---

## 11. Common Mistakes

These mistakes turn a login button into a security hole.

- **Using access tokens as login proof:** any app's token can log in.
- **Skipping the aud check:** tokens for other apps are accepted.
- **Linking by email:** unverified or changed emails hijack accounts.
- **Implicit flow in new apps:** tokens leak through URLs and history.
- **No state or nonce:** forgery and replay become possible.
- **Tokens in local storage:** any script injection can steal them.
- **Hand written JWT checks:** small mistakes such as accepting alg none.

---

## 12. Questions Interviewers Ask

OpenID Connect comes up in authentication design questions.

- **What is OpenID Connect?** An identity layer on OAuth 2.0 that adds a signed ID token.
- **Why is OAuth alone not enough for login?** Access tokens do not prove who logged in or for which app.
- **What is in an ID token?** iss and sub and aud and exp and iat and nonce plus profile claims.
- **Which claim stops token substitution?** aud which must equal your client id.
- **Why use PKCE?** A stolen code cannot be exchanged without the verifier.
- **What do state and nonce do?** State stops forgery on the redirect and nonce stops replay.
- **How do you link accounts?** By iss plus sub rather than email.
- **Which flow should a mobile app use?** The code exchange with a verifier opened in the system browser.

> **Golden Rule**
> 
> Use OpenID Connect for login and OAuth for API access. Validate every ID token claim with a trusted library and link accounts by issuer plus subject.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| OAuth | Delegated authorization |
| OpenID Connect | Identity layer with an ID token |
| ID token | Signed JWT about the login |
| aud | Must be our client id |
| sub | Stable user id at the provider |
| Account link | iss plus sub |
| Flow | Code exchange protected by PKCE |
| State | Stops forgery |
| Nonce | Stops replay |
| Discovery | Well known configuration and JWKS keys |
| Session | Our own cookie after validation |
| Implicit flow | No longer recommended |
