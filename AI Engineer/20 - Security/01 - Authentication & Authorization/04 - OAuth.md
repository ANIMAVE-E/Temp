# OAuth in MCP

*AI Engineer › Security › Authentication & Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/oauth

The previous lesson covered API keys. An API key is one static secret that a server trusts in full. This lesson covers OAuth the standard way to let a user give an app limited access to their data without ever sharing their password. It is also the method the MCP specification uses to protect remote MCP servers.

![A user granting limited access and a client receiving a scoped token](../images/oauth/1785830611340-339244685.png)

*This is exactly what OAuth enables: a user delegating limited scoped access to a client rather than sharing full credentials directly.*

---

## 1. Introduction

### 1.1 What is it?

OAuth 2.0 is an authorization framework. A user approves a client app and an authorization server gives that client an access token. The token says what the client may do (its scopes) and which server it is meant for (its audience). The client never sees the user's password. OAuth 2.1 is an IETF draft that collects the OAuth 2.0 best practices in one place. It makes PKCE mandatory and removes the old implicit and password grants. The MCP specification is built on OAuth 2.1.

### 1.2 Why does it exist?

Before OAuth an app that wanted your email or calendar asked for your password and stored it. That gave the app full access to everything and the only way to take it back was to change your password. OAuth exists so a user can hand out narrow access that expires on its own and can be revoked for one app without touching anything else. Note that OAuth is about authorization. Proving who the user is belongs to OpenID Connect which is a thin identity layer built on top of OAuth 2.0.

### 1.3 Why should you learn it?

Remote MCP servers that work with a user's own data such as their GitHub repositories or their Google Calendar are protected with OAuth in the MCP specification. MCP clients like Claude and VS Code run the same flow every time you add such a server. Knowing the flow helps you build a server that clients can connect to and helps you debug the 401 errors you will certainly see.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A valet key lets a parking attendant drive and park your car without giving them access to your trunk or glove compartment. OAuth gives a client this same kind of limited scoped access without handing over your full credentials.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI assistant that needs your calendar should never ask for your Google password. With OAuth you approve read only calendar access on Google's own sign in page. The assistant receives a token that can read events and nothing else. You can revoke that one grant any time from your Google account settings and every other app keeps working.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An API key from the previous lesson identifies an app. It does not say which user approved the access and it usually stays valid until someone deletes it. OAuth tokens are tied to one user and one client and a list of scopes and they expire within minutes or hours. That is exactly what user delegated access needs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Resource owner | The user who owns the data and approves access |
| Client | The app asking for access. In MCP this is the MCP client such as Claude or VS Code |
| Authorization server | The service that signs the user in and issues tokens such as Google or Auth0 or Keycloak |
| Resource server | The API that accepts tokens. In MCP this is the MCP server |
| Scope | A named permission inside a token such as calendar.read |
| Audience | The server a token was issued for. A server must reject tokens meant for anyone else |
| Authorization code | A one time code the browser hands back to the client after the user approves |
| PKCE | Proof Key for Code Exchange. A secret the client creates so a stolen authorization code is useless |
| Access token | A short lived credential the client sends as Authorization: Bearer on each request |
| Refresh token | A longer lived credential used only at the authorization server to get new access tokens |

### 3.2 Fundamental principles

An API key is a long lived shared secret with fixed access. An OAuth access token is short lived. It carries the scopes a user approved and an audience naming the one server it is for. If an API key leaks the attacker keeps full access until someone notices. If an access token leaks the attacker gets narrow access for a few minutes.

![API key as full static access compared with OAuth as scoped user delegated access](../images/oauth/1785830617667-824902209.png)

*This distinction is exactly why OAuth suits scenarios where a user needs fine control over what access they are granting unlike the all-or-nothing nature of a simple API key.*

### 3.3 Important components

- The authorization server signs users in and issues tokens. It can be a hosted identity provider or your own service.
- The MCP server is the resource server. It only validates tokens. It publishes Protected Resource Metadata (RFC 9728) at a /.well-known/oauth-protected-resource URL that names its authorization server.
- The MCP client is the OAuth client. It runs the authorization code flow with PKCE and sends the access token in the Authorization header of every HTTP request.
- The user is the resource owner who reads the consent screen and approves the scopes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The MCP client calls the server with no token. The server replies 401 with a WWW-Authenticate header that points to its protected resource metadata.
> - The client reads that metadata to find the authorization server and then reads the authorization server's own metadata to find its endpoints.
> - The client creates a PKCE code verifier and its hashed challenge. It opens the browser at the authorization endpoint with the scopes and the challenge and a resource parameter (RFC 8707) naming the MCP server.
> - The user signs in and approves. The browser is redirected back to the client with a one time authorization code.
> - The client sends the code and the original verifier to the token endpoint. It receives an access token and often a refresh token.
> - The client calls the MCP server with Authorization: Bearer and the token. The server checks the signature and issuer and audience and expiry and then the scope each tool needs.
> - When the access token expires the client uses the refresh token to get a new one without asking the user again.

### 4.2 Internal processing

Before step 3 the client also needs a client ID at that authorization server. It may be registered by hand or through Dynamic Client Registration (RFC 7591). Newer revisions of the MCP specification also let a client use a URL that hosts its own metadata as its client ID. Inside the MCP server the work is small. It reads the bearer token from the header. It checks the signature with the authorization server's public keys. It checks the issuer and the audience and the expiry. Then each tool checks the scope it needs. The server never sees or stores the user's password.

![A user approving an access request an authorization server issuing a token and a client using the token to call the server](../images/oauth/1785830619231-801335607.png)

*This flow is exactly the standard OAuth pattern letting a user grant scoped access without ever exposing their actual credentials to the client.*

### 4.3 Data flow

Access tokens usually live for a few minutes up to an hour so a leaked one stops working quickly. Refresh tokens live longer and are only ever sent to the authorization server never to the MCP server. OAuth 2.1 asks authorization servers to rotate refresh tokens for public clients like desktop apps. Each refresh returns a new refresh token and the old one stops working so a stolen copy is detected the first time both are used.

![An access token as short lived and a refresh token as longer lived](../images/oauth/1785830620753-477762388.png)

*This two-token design is exactly what balances security through short-lived access tokens with usability through longer-lived refresh tokens.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client presents its access token to the MCP server. The server validates the token itself (signature and issuer and expiry) and checks that the audience is this server. Each tool then checks that the token carries the scope it needs before doing any work.

![A client presenting an OAuth token to a server that validates the token and its scope](../images/oauth/1785830622280-35611599.png)

*This end-to-end view is exactly how OAuth fits within the broader authentication and authorization architecture covered throughout this module.*

### 5.2 Component interaction

- Authorization covered earlier in this module decides what an identity may do. OAuth scopes are one concrete way to carry that decision inside a token.
- API keys from the previous lesson remain the simpler choice for server to server calls where no user is involved.
- Tokens and client secrets are credentials too. The secrets management lesson later in this module covers how to store them safely.
- Bearer tokens travel in an HTTP header so they must only ever be sent over HTTPS. The secure communication lesson covers this.

### 5.3 Scalability considerations

Signed JWT access tokens can be checked locally with the authorization server's public keys. The server fetches those keys once from the JWKS endpoint and caches them so no network call is needed per request. Opaque tokens must be checked by calling the introspection endpoint (RFC 7662). That adds a network hop to every request unless the result is cached briefly. Local JWT checks scale better while introspection lets a revoked token stop working at once.

### 5.4 Where it fits in production

Production remote MCP servers that act for a specific user use OAuth. Local MCP servers started over stdio do not. The MCP specification says stdio servers should take credentials from their environment such as an API key in an environment variable because no HTTP layer exists to carry a token.

---

## 6. Examples

### 6.1 Beginner example

PKCE in a few lines. The client makes a random code verifier and sends only its SHA-256 hash (the code challenge) with the first browser request. Later it must show the original verifier to swap the authorization code for a token. Someone who steals the code from the redirect cannot finish the exchange because they never saw the verifier.

```python
import base64
import hashlib
import secrets

code_verifier = secrets.token_urlsafe(64)
digest = hashlib.sha256(code_verifier.encode("ascii")).digest()
code_challenge = base64.urlsafe_b64encode(digest).rstrip(b"=").decode("ascii")

print("verifier length:", len(code_verifier))
print("challenge length:", len(code_challenge))

def token_endpoint_check(stored_challenge, verifier_from_client):
    recomputed = hashlib.sha256(verifier_from_client.encode("ascii")).digest()
    recomputed = base64.urlsafe_b64encode(recomputed).rstrip(b"=").decode("ascii")
    return secrets.compare_digest(recomputed, stored_challenge)

print("real client:", token_endpoint_check(code_challenge, code_verifier))
print("attacker with stolen code:", token_endpoint_check(code_challenge, "guessed-value"))
```

```text
verifier length: 86
challenge length: 43
real client: True
attacker with stolen code: False
```

token_urlsafe(64) gives 86 characters which sits inside the 43 to 128 range that PKCE allows. The S256 method base64url encodes the hash and drops the padding so the challenge is always 43 characters.

### 6.2 Intermediate example

Validating a JWT access token the way an MCP server should. The example signs tokens with a local RSA key to stand in for the authorization server. It then checks a good token and a token without the needed scope and a token meant for a different API and an expired token and a forged token.

```python
import time

import jwt
from cryptography.hazmat.primitives.asymmetric import rsa

ISSUER = "https://auth.example.in"
MCP_SERVER = "https://mcp.example.in/mcp"

private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
public_key = private_key.public_key()

def issue_token(user, scopes, audience, lifetime=900):
    now = int(time.time())
    claims = {
        "iss": ISSUER,
        "sub": user,
        "aud": audience,
        "scope": " ".join(scopes),
        "iat": now,
        "exp": now + lifetime,
    }
    return jwt.encode(claims, private_key, algorithm="RS256")

def verify(token, required_scope):
    try:
        claims = jwt.decode(
            token,
            public_key,
            algorithms=["RS256"],
            audience=MCP_SERVER,
            issuer=ISSUER,
        )
    except jwt.InvalidTokenError as error:
        return f"401 rejected: {type(error).__name__}"
    if required_scope not in claims["scope"].split():
        return f"403 insufficient_scope: needs {required_scope}"
    return f"200 ok for {claims['sub']}"

good = issue_token("priya", ["calendar.read"], MCP_SERVER)
other_api = issue_token("priya", ["calendar.read"], "https://payments.example.in")
expired = issue_token("priya", ["calendar.read"], MCP_SERVER, lifetime=-60)

print(verify(good, "calendar.read"))
print(verify(good, "calendar.write"))
print(verify(other_api, "calendar.read"))
print(verify(expired, "calendar.read"))
forger_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
forged = jwt.encode(jwt.decode(good, options={"verify_signature": False}), forger_key, algorithm="RS256")
print(verify(forged, "calendar.read"))
```

```text
200 ok for priya
403 insufficient_scope: needs calendar.write
401 rejected: InvalidAudienceError
401 rejected: ExpiredSignatureError
401 rejected: InvalidSignatureError
```

The third line is the important one. The token is valid and signed by the right issuer but it was issued for a payments API. Without the audience check the MCP server would accept it. Note the status codes too. A missing or bad token gets 401 so the client knows to sign in again. A good token with too little scope gets 403 insufficient_scope so the client knows to ask the user for more.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A calendar MCP server signs users in through its own authorization server and accepts only tokens whose audience is its own URL. To read Google Calendar it holds a separate Google token for each user that it obtained through its own OAuth flow with the scope https://www.googleapis.com/auth/calendar.readonly. It never forwards the token it received from the MCP client to Google. The MCP specification forbids this token passthrough because the upstream API would then trust a token that was never issued for it and the audit trail would point at the wrong party.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete OAuth protected MCP server built with the MCP Python SDK 2.x. MCPServer takes a token verifier and AuthSettings. The SDK then returns 401 for requests without a valid token and publishes the protected resource metadata for you. The signing key is generated locally here so the file is self contained. In production you only verify with the authorization server's public keys.

```python
import jwt
from cryptography.hazmat.primitives.asymmetric import rsa
from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from mcp.server.mcpserver import MCPServer

ISSUER = "https://auth.example.in"
MCP_URL = "https://mcp.example.in/mcp"

signing_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
PUBLIC_KEY = signing_key.public_key()


class JWTVerifier:
    async def verify_token(self, token: str) -> AccessToken | None:
        try:
            claims = jwt.decode(
                token,
                PUBLIC_KEY,
                algorithms=["RS256"],
                audience=MCP_URL,
                issuer=ISSUER,
            )
        except jwt.InvalidTokenError:
            return None
        return AccessToken(
            token=token,
            client_id=claims.get("client_id", "unknown"),
            scopes=claims.get("scope", "").split(),
            expires_at=claims["exp"],
            resource=MCP_URL,
            subject=claims["sub"],
        )


mcp = MCPServer(
    "calendar",
    token_verifier=JWTVerifier(),
    auth=AuthSettings(
        issuer_url=ISSUER,
        resource_server_url=MCP_URL,
        required_scopes=["calendar.read"],
        validate_token_resource=True,
    ),
)


@mcp.tool()
def todays_meetings() -> list[str]:
    token = get_access_token()
    user = token.subject if token else "unknown"
    return [f"10:00 stand-up for {user}", "15:30 design review"]


@mcp.tool()
def create_meeting(title: str) -> str:
    token = get_access_token()
    if token is None or "calendar.write" not in token.scopes:
        raise PermissionError("This token does not carry calendar.write")
    return f"Created {title}"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8000)
```

### 7.2 Code explanation

- JWTVerifier implements the SDK's TokenVerifier protocol. verify_token returns an AccessToken when the signature and issuer and audience and expiry are all good and None otherwise. None makes the SDK answer 401.
- AuthSettings names the authorization server (issuer_url) and this server's own URL (resource_server_url). required_scopes rejects any token without calendar.read before a tool runs. validate_token_resource=True makes the SDK refuse a token whose resource is not this server.
- Inside a tool get_access_token() returns the verified token so create_meeting can demand the extra calendar.write scope only for the write action.
- In production replace the local key with jwt.PyJWKClient pointed at the authorization server's JWKS URL. It downloads and caches the public keys and picks the right one by the token's kid header.
- Running the file starts the server on port 8000. A POST to /mcp without a token and a GET for the metadata return the following.

```text
POST /mcp with no token
401 WWW-Authenticate: Bearer error="invalid_token", error_description="Authentication required", resource_metadata="https://mcp.example.in/.well-known/oauth-protected-resource/mcp"

GET /.well-known/oauth-protected-resource/mcp
200 {"resource":"https://mcp.example.in/mcp","authorization_servers":["https://auth.example.in"],"scopes_supported":["calendar.read"],"bearer_methods_supported":["header"]}
```

### 7.3 Best coding practices

- Check signature and issuer and audience and expiry on every token. Skipping the audience check is the most common real flaw.
- Check the scope inside each tool that needs it not only once at the door.
- Return 401 for a missing or invalid token and 403 with insufficient_scope when the token is fine but lacks a scope.
- Never forward a client's token to an upstream API. Get a separate token for that API.
- Use an established library such as PyJWT or Authlib and your SDK's auth support rather than writing the protocol yourself.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyJWT for decoding and verifying JWT access tokens with PyJWKClient for fetching signing keys.
- Authlib for full OAuth 2.0 and OpenID Connect clients and servers in Python.
- The MCP Python SDK auth modules: TokenVerifier and AuthSettings on the server side and OAuthClientProvider on the client side which runs discovery and PKCE and token refresh for you.
- oauthlib and requests-oauthlib for older codebases built on the requests library.

### 8.2 Frameworks

Hosted identity providers such as Auth0 and Okta and Microsoft Entra ID and Google Identity and the open source Keycloak give you a ready authorization server. They handle sign in and consent screens and token signing and key rotation so your MCP server only has to validate tokens.

### 8.3 Tools

jwt.io decodes a token so you can read its claims during development. Never paste a production token into an online tool. The MCP Inspector can connect to a protected server and walk through the OAuth flow which makes it easy to see where discovery or token exchange fails.

### 8.4 When to use each

Use OAuth when a remote server acts for a specific user and that user should approve and revoke access. Use an API key for simple server to server calls with no user involved. Use credentials from environment variables for local stdio servers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users grant narrow access that they can revoke for one app at a time without sharing their password.
- Short lived access tokens limit the damage from a leak compared with a long lived API key.
- Audience bound tokens cannot be replayed against a different server.

### 9.2 Drawbacks

- The flow has many steps and needs a browser and a redirect so it is harder to build and debug than an API key.
- Token refresh and expiry and key rotation add moving parts that can fail in production.
- Headless jobs with no user cannot use the interactive flow and need a different grant such as client credentials.

### 9.3 Trade-offs

OAuth gives up simplicity in return for access that is scoped and time limited and tied to a real user's approval.

### 9.4 Common mistakes

- Validating that a token is signed but not checking its audience or its scope.
- Using the OpenID Connect ID token as an access token. ID tokens are meant for the client to learn who the user is not for calling APIs.
- Passing the client's token straight through to an upstream API.
- Writing token parsing and PKCE by hand instead of using a tested library.

---

## 10. Best Practices

### 10.1 Industry standards

The MCP specification sets the baseline for remote servers: OAuth 2.1 with PKCE for clients and Protected Resource Metadata (RFC 9728) for servers and audience bound tokens through resource indicators (RFC 8707). Authorization servers publish their endpoints through RFC 8414 metadata or OpenID Connect discovery.

### 10.2 Optimization techniques

Ask for the smallest set of scopes a feature needs and request extra scopes only when the user first uses a feature that needs them. Users approve narrow requests more readily and a leaked token does less harm.

### 10.3 Performance recommendations

Cache the authorization server's public keys and refresh them only when a token arrives with an unknown key ID. If you use introspection cache each result for a few seconds to a minute so one busy user does not cause a flood of introspection calls.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- The MCP specification's authorization section is built on OAuth 2.1. Remote MCP servers act as OAuth resource servers and clients must use PKCE.
- Google APIs use OAuth 2.0 with fine grained scopes. https://www.googleapis.com/auth/calendar.readonly lets an app read a calendar but not change it.
- Sign in with Google and Sign in with Microsoft use OpenID Connect which adds identity on top of OAuth 2.0.
- GitHub OAuth apps and GitHub Apps let tools act on a user's repositories with scoped tokens that the user can revoke from their settings.
- AI assistants that support remote MCP connectors such as Claude open the server's sign in page through this flow when a user adds a connector that needs one.

### 11.2 Production architecture

A typical setup has a hosted identity provider as the authorization server and the MCP server as a pure resource server that validates JWTs with cached public keys. Each tool checks its own scope. Any upstream API is called with a separate token that the server holds for that user.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small calendar MCP server that accepts only valid OAuth tokens issued for it and that needs a stronger scope for writes than for reads.

### 12.2 Step-by-step implementation

1. Generate an RSA key pair and write a helper that issues JWTs with iss and sub and aud and scope and exp.
2. Implement a TokenVerifier that checks signature and issuer and audience and expiry and returns an AccessToken.
3. Create an MCPServer with AuthSettings and one read tool and one write tool that checks for calendar.write.
4. Test five tokens: a good one and one without calendar.write and one for another audience and an expired one and a forged one. Confirm 200 and 403 and 401 in the right places.

### 12.3 Production-ready approach

A production ready version points PyJWKClient at a real identity provider's JWKS URL. It turns on validate_token_resource and logs every rejection with the reason but never the token itself. Client side it relies on the SDK's OAuthClientProvider for discovery and PKCE and refresh.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is checking the signature but not the audience. Any token from the same identity provider would then work on your server including tokens issued for completely different apps.

### 13.2 Debugging techniques

When a client keeps getting 401 decode the token locally and compare its aud and iss and exp with what the server expects. Clock skew between machines can make a fresh token look expired so allow a small leeway of under a minute. When the client never reaches the sign in page check that the WWW-Authenticate header and the metadata URL are reachable.

### 13.3 Monitoring

Track 401 and 403 rates per client and the time left on tokens when they are used. A sudden jump in 401s often means a key rotation the server did not pick up.

### 13.4 Logging

Log the subject and client ID and scopes and the reason for every rejection. Never log the raw access token or refresh token since anyone who reads the logs could reuse them.

### 13.5 Security

Accept tokens only over HTTPS. Verify audience and scope every time. Keep access tokens short lived and never pass a client's token through to another service.

### 13.6 Cost optimization

A hosted identity provider is usually cheaper than building and securing your own authorization server. Local JWT validation also avoids paying for a network call on every request.

---

## 14. Summary

### 14.1 Key takeaways

- OAuth lets a user grant scoped and revocable access without sharing their password.
- In MCP the server is a resource server that validates tokens and the client runs the authorization code flow with PKCE.
- Always check signature and issuer and audience and expiry and then the scope each tool needs.

### 14.2 Important points to remember

- Use OAuth for remote servers that act for a user and API keys or environment variables for the simpler cases.
- Never pass a client's token through to an upstream API.
- Later lessons in this module cover access control and secrets management for the tokens and keys you now hold.

### 14.3 Quick revision

OAuth lets a user approve narrow access for an app through an authorization server. The app gets a short lived access token with scopes and an audience and a refresh token to renew it. An MCP server validates every token and checks scopes per tool. It never sees the user's password and never forwards tokens upstream.

