# OpenID Connect

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openid-connect

Dev was a platform engineer at a payroll software company in Bengaluru. The company ran three OpenShift 4.16 clusters, dev, staging and prod, used by about 140 engineers. Logins went through an LDAP provider against Active Directory, which worked, but it only ever asked for a password.

Then a finance employee fell for a phishing mail, and the attacker used that AD password to read payroll reports for 40 minutes before anyone noticed. No cluster was touched, but the security team gave every team 30 days to put multi factor authentication in front of anything that reached production. The company already ran Keycloak as its single sign on, with OTP codes for every staff account. Dev had to make all three clusters log in through it, and bring Keycloak groups along so nobody edited RBAC by hand. The protocol that does this is OpenID Connect.

![Map of this topic. A black header node reads OpenID Connect and points to a dashed box with six parts. Issuer and ID token, the core ideas. Claims to users, names and groups. The login flow, redirect, code and token. Provider differences, Keycloak, Entra ID and Okta. The OpenID provider, its secret, CA and OAuth YAML. And Dev's MFA deadline, 3 clusters and 140 people.](../images/openshift-openid-connect/1796025005864-310555815.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenID Connect Means in OpenShift

> 💡 **In one line**
> 
> OpenID Connect, or OIDC, is an identity layer on top of OAuth 2.0, and the OpenShift `OpenID` identity provider uses it to send people to your company's single sign on, receive a signed ID token about who they are, and turn its claims into OpenShift users and groups.

Because the login happens on the provider's own page, OpenShift gets everything that page enforces for free: MFA, passkeys, conditional access, account locks. A few words come up again and again.

- **Issuer:** the base URL of the provider, such as `https://sso.example.in/realms/staff`. It must use https.
- **Client:** OpenShift's registration at the provider, with a client ID and a client secret.
- **ID token:** a signed JSON Web Token that says who logged in, for which client, and until when.
- **Claims:** the fields inside the ID token, such as `sub`, `preferred_username`, `email` and `groups`.
- **Discovery document:** the JSON at `/.well-known/openid-configuration` under the issuer, listing every endpoint OpenShift needs.

---

## 2. How the Login Flow Works

OpenShift uses the authorization code flow, the same one most web apps use for *Sign in with* buttons.

![OIDC login flow in two rows. First row: the user clicks corp-sso on the login page, the OAuth server redirects to the issuer, highlighted in yellow, and Keycloak asks for a password plus an OTP code. Second row: Keycloak sends a code back to the oauth2callback path, the OAuth server does the code exchange and checks the ID token, highlighted in yellow, and finally the user and groups are updated and a token is issued, shown in black.](../images/openshift-openid-connect/1796025006782-785859375.png)

*The password and the OTP code only ever reach Keycloak. OpenShift sees a signed ID token.*

1. The OAuth server reads the discovery document from the issuer and redirects the browser to its authorization endpoint with the client ID.
2. The user signs in on Keycloak, including the OTP step.
3. Keycloak redirects back to `/oauth2callback/corp-sso` with a one time code.
4. The OAuth server swaps the code for tokens at the token endpoint, using the client secret.
5. It checks the ID token signature against the provider's published keys, and checks that the issuer and audience match, then maps the claims to a user and groups.

---

## 3. Preparing the Provider Side

Before touching OpenShift, Dev checked that the issuer was reachable and correct. Anyone can read the discovery document; no login is needed.

```bash
curl -s https://sso.example.in/realms/staff/.well-known/openid-configuration \
  | jq '{issuer, authorization_endpoint, token_endpoint, jwks_uri}'
```

```plaintext
{
  "issuer": "https://sso.example.in/realms/staff",
  "authorization_endpoint": "https://sso.example.in/realms/staff/protocol/openid-connect/auth",
  "token_endpoint": "https://sso.example.in/realms/staff/protocol/openid-connect/token",
  "jwks_uri": "https://sso.example.in/realms/staff/protocol/openid-connect/certs"
}
```

The `issuer` value in this output must match the YAML exactly, character for character, including the absence of a trailing slash. Then Dev created one client per cluster in Keycloak.

| Keycloak setting | Value for the prod cluster | Why |
|---|---|---|
| Client ID | openshift-prod | Goes into clientID; becomes the aud claim |
| Client authentication | On | OpenShift is a confidential client with a secret |
| Standard flow | Enabled | This is the authorization code flow |
| Valid redirect URIs | https://oauth-openshift.apps.prod.example.in/oauth2callback/corp-sso | Must end with the provider name from the YAML |
| Group Membership mapper | Claim name groups, full group path off | Puts plain group names into the ID token |

---

## 4. Configuring the OpenID Provider

The client secret goes into a secret with the key `clientSecret`, and the CA that signed Keycloak's certificate goes into a config map with the key `ca.crt`. Both live in `openshift-config`. If your provider uses a publicly trusted certificate, you can skip the CA.

```bash
oc create secret generic keycloak-client-secret \
  --from-literal=clientSecret='paste-the-client-secret-here' \
  -n openshift-config

oc create configmap sso-ca-bundle \
  --from-file=ca.crt=./sso-root-ca.crt \
  -n openshift-config
```

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: corp-sso
      mappingMethod: claim
      type: OpenID
      openID:
        issuer: https://sso.example.in/realms/staff
        clientID: openshift-prod
        clientSecret:
          name: keycloak-client-secret
        ca:
          name: sso-ca-bundle
        extraScopes:
          - email
          - profile
        claims:
          preferredUsername:
            - preferred_username
          name:
            - name
          email:
            - email
          groups:
            - groups
    - name: break-glass
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret
  tokenConfig:
    accessTokenMaxAgeSeconds: 28800
```

*oauth-cluster.yaml for prod. Dev and staging use the same shape with their own client IDs.*

- **issuer:** OpenShift finds every endpoint from here. It must be https and must match the discovery document.
- **extraScopes:** `openid` is always requested; email and profile ask for the claims used below.
- **claims:** ordered lists. OpenShift takes the first claim in each list that has a value.
- **claims.groups:** the claim that carries group names. OpenShift creates the groups and updates membership at each login.
- **tokenConfig:** OpenShift's own token still lasts 8 hours, independent of the provider's session.

```bash
oc apply -f oauth-cluster.yaml
oc get clusteroperator authentication
```

```plaintext
oauth.config.openshift.io/cluster configured
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.16.21   True        True          False      15s     OAuthServerDeploymentProgressing: deployment/oauth-openshift.openshift-authentication: 1/3 pods have been updated to the latest generation
```

> **Note**
> 
> A wrong issuer, an unreachable provider or a missing CA shows up as DEGRADED True on this operator, with the reason in the MESSAGE column. Check it before telling anyone to log in.

---

## 5. Claims, Users and Groups

This is what Dev's ID token contained after a login, decoded from the middle part of the JWT. Your values will differ.

```json
{
  "iss": "https://sso.example.in/realms/staff",
  "aud": "openshift-prod",
  "sub": "6b1f2c8e-93d4-4a7b-b0e5-2f81c9a4d371",
  "exp": 1796023800,
  "iat": 1796023500,
  "preferred_username": "dev.sharma",
  "name": "Dev Sharma",
  "email": "dev.sharma@example.in",
  "email_verified": true,
  "groups": [
    "ocp-platform-admins",
    "ocp-payroll-devs"
  ]
}
```

![Claim mapping from top to bottom. The ID token claims, signed by the issuer, are highlighted in yellow and split three ways. The sub claim becomes the identity. The preferred_username claim becomes the user name. The groups claim updates OpenShift groups, and those groups lead to RoleBindings that give access per group, shown in black.](../images/openshift-openid-connect/1796025007715-60387317.png)

*Each claim has one job. Groups are the one that saves you from editing RBAC by hand.*

```bash
oc get identity
oc get groups
```

```plaintext
NAME                                            IDP NAME   IDP USER NAME                          USER NAME    USER UID
corp-sso:6b1f2c8e-93d4-4a7b-b0e5-2f81c9a4d371   corp-sso   6b1f2c8e-93d4-4a7b-b0e5-2f81c9a4d371   dev.sharma   0c5d8e2a-41f7-4b96-9a3e-7d2c6f1b8e04
NAME                  USERS
ocp-payroll-devs      dev.sharma, kavya.n, sameer.j
ocp-platform-admins   dev.sharma
```

The identity uses `sub`, which the provider promises never to change, while the username comes from `preferred_username`. With groups arriving automatically, RBAC becomes a one time job per group.

```bash
oc adm policy add-role-to-group edit ocp-payroll-devs -n payroll
oc adm policy add-cluster-role-to-group cluster-admin ocp-platform-admins
```

> 💡 **Groups update at login, not in real time**
> 
> OpenShift reads the groups claim only when someone logs in. Remove a person from a Keycloak group and their OpenShift membership changes at their next login. For a leaver, disable the account in Keycloak and delete their OpenShift tokens, because a live 8 hour token does not go back to Keycloak to ask.

---

## 6. How Common Providers Differ

| Provider | Issuer looks like | Watch out for |
|---|---|---|
| Keycloak and Red Hat build of Keycloak | https://host/realms/REALM | Groups need a Group Membership mapper; turn off full group path |
| Microsoft Entra ID | https://login.microsoftonline.com/TENANT_ID/v2.0 | The groups claim carries group object IDs, not names, unless configured otherwise |
| Okta | https://ORG.okta.com or an authorization server path | Groups need a groups claim on the authorization server |
| Google | https://accounts.google.com | No groups claim, so it gives login only |

For Google, OpenShift also has a dedicated `Google` provider type with a `hostedDomain` field that limits logins to your company domain. Newer OpenShift releases can also hand authentication straight to an external OIDC provider without the built in OAuth server; that is a different, cluster level setup, so check the documentation for your exact version before choosing it.

---

## 7. Dev's Rollout, Step by Step

1. Created three Keycloak clients, one per cluster, each with its own redirect URI and a groups mapper.
2. Rolled out the OpenID provider on dev first, next to the existing LDAP and break glass providers.
3. Logged in, decoded a token, and checked `oc get identity` and `oc get groups`.
4. Bound roles to the Keycloak groups in every project, then asked 10 volunteers to switch for two days.
5. Repeated on staging and prod, then removed the LDAP provider and deleted old LDAP users and identities.
6. Set Keycloak to require OTP for the three OpenShift clients, so no cluster login skips MFA.

The whole move took 11 working days, well inside the 30 day deadline. Every login to prod now asked for an OTP code. When a new team needed access, the team lead added people to a Keycloak group and their access appeared on their next login, with no ticket for Dev. The security team closed the finding and used Dev's setup as the template for the other internal tools.

---

## 8. Common Myths

**✅ Pros**

- Reality: OIDC is built on OAuth 2.0 and adds a signed ID token that says who the user is.
- Reality: MFA happens on the provider's page, so OpenShift inherits it with no extra setup.
- Reality: groups come through the groups claim and update at each login.
- Reality: OpenShift checks the ID token signature, issuer and audience before trusting it.

**❌ Cons**

- Myth: OIDC and OAuth 2.0 are the same thing with different names.
- Myth: OpenShift needs a plugin to support MFA.
- Myth: OIDC logins cannot carry group membership.
- Myth: any JSON the provider sends back is trusted blindly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Issuer with a trailing slash or wrong realm | Discovery or token checks fail and the operator degrades | Copy issuer exactly from the discovery document |
| Redirect URI not matching the provider name | The provider refuses the login with an invalid redirect error | End it with /oauth2callback/ plus the exact name |
| Not setting preferredUsername | Users can end up named after opaque IDs | Map preferred_username, with email as a fallback |
| Keycloak groups with full path on | Groups arrive as /staff/ocp-devs and RoleBindings miss | Turn off full group path in the mapper |
| Using Entra group IDs as if they were names | RoleBindings point at names that never appear | Bind to the IDs or configure Entra to send names |
| One client shared by all clusters | A leaked secret opens every cluster | One client and secret per cluster |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does OIDC add to OAuth 2.0? | A signed ID token with identity claims, plus discovery and standard scopes |
| How does OpenShift validate an OIDC login? | Code exchange with client secret, signature check against JWKS, issuer and audience match |
| How do groups reach OpenShift with OIDC? | groups claim in the provider config, updated at each login, then RoleBindings on those groups |
| How would you enforce MFA for cluster logins? | Make the OIDC provider require MFA for the OpenShift client, remove password only providers |
| A user was removed from a group but still has access. Why? | Groups update at login; existing tokens last until expiry, so delete tokens |

#### A weak answer and a strong one

> OIDC is single sign on. We connect OpenShift to Okta so users do not need another password.

> OIDC sits on OAuth 2.0 and gives a signed ID token. I register one confidential client per cluster, set the issuer, client ID and secret in an OpenID provider, and map preferred_username and groups. OpenShift checks the token's signature, issuer and audience, creates the user from sub, and updates groups at each login, so RBAC follows the provider. MFA comes from the provider's own policy for that client.

The strong answer names the token checks, the claim mapping and how MFA and groups actually arrive.

---

## 11. Try This Today

You can see real ID tokens on your laptop in 20 minutes, for free.

- **Run Keycloak:** `docker run -d --name kc -p 8080:8080 -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak:26.0.7 start-dev`, then open http://localhost:8080.
- **Set it up:** create a realm `lab`, a confidential client `openshift-lab` with Direct access grants on for this test, a user `dev`, a group, and a Group Membership mapper named groups.
- **Get and decode a token:** export the client secret and password as variables, then run the script below and read every claim.
- **Go further:** on OpenShift Local, run Keycloak behind an edge route so the issuer is https, and add it as an OpenID provider.

```bash
TOKEN_JSON=$(curl -s -X POST http://localhost:8080/realms/lab/protocol/openid-connect/token \
  -d grant_type=password -d client_id=openshift-lab -d client_secret="$CLIENT_SECRET" \
  -d username=dev -d password="$LAB_PASSWORD" -d scope=openid)
echo "$TOKEN_JSON" | jq -r .id_token | python3 -c 'import sys, json, base64
p = sys.stdin.read().strip().split(".")[1]
print(json.dumps(json.loads(base64.urlsafe_b64decode(p + "=" * (-len(p) % 4))), indent=2))'
```

*Lab only. The password grant is for testing claims; OpenShift itself uses the authorization code flow.*

---

## 12. Key Takeaways

- OpenID Connect adds a signed ID token to OAuth 2.0, and the OpenShift OpenID provider uses it to log people in through your company's SSO.
- Logins inherit everything the provider enforces, including MFA, which is often the main reason to switch.
- The issuer must be https and match the discovery document exactly; the redirect URI ends with /oauth2callback/ plus the provider name.
- sub becomes the identity, preferred_username the user name, and the groups claim updates OpenShift groups at each login.
- Use one client per cluster, bind roles to groups, and delete tokens when someone leaves.
- Next up is **HTPasswd**, which covers the simple file based provider that is perfect for labs and break glass admin accounts.
