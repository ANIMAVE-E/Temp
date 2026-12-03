# OAuth configuration

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oauth-configuration

Vanya was a platform engineer at a health insurance company in Pune. The company ran its claims and policy apps on a single OpenShift 4.16 cluster used by about 420 developers and testers. One Monday the internal security team shared their audit report, and two findings had Vanya's name on them. A tester's laptop had been left in a cab with a live `oc` session, and that session token stayed valid for a full 24 hours. The second finding was the login page itself, which listed three options called *htpasswd_provider*, *ldap* and *github*, so new joiners kept picking the wrong one and raising tickets.

The audit gave the team 14 days. The rules were clear: tokens must expire within 8 hours, an idle session must die after 30 minutes, the login page must show the company name and one obvious sign in button, and the default `kubeadmin` user must be gone. Vanya opened a terminal and realised every single one of these lives in one place, the cluster OAuth configuration. This lesson walks through that configuration the way Vanya learned it.

![Map of this topic. A black header node reads OAuth configuration and points to a dashed box with six parts. The OAuth server, the oauth-openshift pods. OAuth clients, console, oc and your apps. The cluster resource, oauth.config.openshift.io. Login page templates, your own branding. Token lifetimes, max age and idle timeout. And Vanya's audit fix, 8 hour tokens and a 30 minute idle timeout.](../images/openshift-oauth-configuration/1796023848061-602904737.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OAuth Configuration Means in OpenShift

> 💡 **In one line**
> 
> OAuth configuration is the single cluster wide resource named `cluster` of kind `OAuth` that tells the built in OpenShift OAuth server which identity providers to trust, how long access tokens live, and which login pages to show.

Plain Kubernetes has no login screen. It expects you to bring a certificate or a token from somewhere else. OpenShift ships its own **OAuth server**. When anyone logs in through the web console or `oc login`, the OAuth server checks who they are with an identity provider, then issues an **access token**. The API server accepts that token on every request until it expires.

You already met identity providers, users and groups in earlier topics. This topic is about the container that holds them all, plus the settings around them: token lifetime, idle timeout, OAuth clients and login templates. Get this resource wrong and nobody can log in. Get it right and most login related audit findings disappear.

---

## 2. Where the OAuth Server Lives

The OAuth server runs as pods in the `openshift-authentication` namespace, managed by the **authentication** cluster operator. You never deploy it yourself. You only change its configuration, and the operator does the rest.

![Login flow in two rows. First row: a developer runs oc login, the API server points to the OAuth server, and the OAuth server is reached through the oauth-openshift route, highlighted in yellow. Second row: the identity provider checks the password, a token is issued with the sha256 tilde prefix and an expiry, highlighted in yellow, and every oc request then carries the bearer token, shown in black.](../images/openshift-oauth-configuration/1796023851063-296903558.png)

*The API server never sees your password. It only ever sees the token the OAuth server issued.*

These read only commands show the moving parts. The output is from an OpenShift 4.16 cluster with three control plane nodes; your names and ages will differ.

```bash
oc get clusteroperator authentication
oc get pods -n openshift-authentication
oc get route oauth-openshift -n openshift-authentication -o jsonpath='{.spec.host}{"\n"}'
```

*Check the operator health, the OAuth server pods and the hostname users are sent to.*

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.16.21   True        False         False      3d4h
NAME                               READY   STATUS    RESTARTS   AGE
oauth-openshift-6c9f7d8b5d-4kz2q   1/1     Running   0          3d4h
oauth-openshift-6c9f7d8b5d-9tmxw   1/1     Running   0          3d4h
oauth-openshift-6c9f7d8b5d-wq7rn   1/1     Running   0          3d4h
oauth-openshift.apps.prod.example.in
```

Clients find the OAuth server through a well known address that the API server publishes. You can read it without logging in.

```bash
curl -sk https://api.prod.example.in:6443/.well-known/oauth-authorization-server | jq '{issuer, authorization_endpoint, token_endpoint}'
```

```plaintext
{
  "issuer": "https://oauth-openshift.apps.prod.example.in",
  "authorization_endpoint": "https://oauth-openshift.apps.prod.example.in/oauth/authorize",
  "token_endpoint": "https://oauth-openshift.apps.prod.example.in/oauth/token"
}
```

---

## 3. The OAuth Cluster Resource, Field by Field

There is exactly one OAuth configuration object, and it is always named `cluster`. Read it first before changing anything.

```bash
oc get oauth cluster -o yaml
```

Here is the version Vanya ended up with. It has one company single sign on provider, one small HTPasswd provider kept only for emergencies, the token rules from the audit and three custom templates.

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
        clientID: openshift-prod
        clientSecret:
          name: corp-sso-client-secret
        issuer: https://sso.example.in/realms/staff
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
    accessTokenInactivityTimeout: 1800s
  templates:
    login:
      name: login-template
    providerSelection:
      name: providers-template
    error:
      name: error-template
```

*oauth-cluster.yaml: the whole login story of the cluster in one resource.*

| Field | What it controls | Default if you leave it out |
|---|---|---|
| spec.identityProviders | Every login option shown to users, each with a unique name | Empty, so only kubeadmin can log in |
| identityProviders[].mappingMethod | How a login maps to an OpenShift user: claim, lookup, generate or add | claim |
| identityProviders[].type | HTPasswd, LDAP, OpenID, GitHub, GitLab, Google, Keystone, RequestHeader, BasicAuth | Required, no default |
| tokenConfig.accessTokenMaxAgeSeconds | Hard lifetime of every new access token | 86400 seconds, which is 24 hours |
| tokenConfig.accessTokenInactivityTimeout | Token dies if unused for this long, minimum 300s | Not set, so no idle timeout |
| templates.login | Secret in openshift-config with your login.html | Built in OpenShift login page |
| templates.providerSelection | Secret with providers.html, the provider chooser page | Built in chooser |
| templates.error | Secret with errors.html | Built in error page |

> **Note**
> 
> Secrets referenced from this resource, like `corp-sso-client-secret`, `htpass-secret` and the template secrets, must live in the `openshift-config` namespace. A secret in any other namespace is simply not found, and the operator reports it as degraded.

---

## 4. Token Lifetime and Idle Timeout

This is what fixed the cab incident. `accessTokenMaxAgeSeconds: 28800` means a token is dead 8 hours after login, no matter what. `accessTokenInactivityTimeout: 1800s` means a token also dies if nobody uses it for 30 minutes. A laptop left in a cab is now useless to whoever finds it within half an hour.

You can apply just the token part with a merge patch instead of editing the full file.

```bash
oc patch oauth cluster --type merge -p '{"spec":{"tokenConfig":{"accessTokenMaxAgeSeconds":28800,"accessTokenInactivityTimeout":"1800s"}}}'
```

*Max age is a plain number of seconds. The idle timeout is a duration string, so it needs the s suffix.*

Any user can look at their own tokens. Admins can see everyone's with `oc get oauthaccesstokens`.

```bash
oc whoami -t | cut -c1-12
oc get useroauthaccesstokens
```

*Print the start of the current token, then list your own tokens.*

```plaintext
sha256~Xq3Lk
NAME                                                 CLIENT NAME                    CREATED                EXPIRES                         REDIRECT URI                                                          SCOPES
sha256~1bP0r4mQvZk8yTn2hWc5dLs9eXa7uJf3gHi6oKt0wYq   openshift-challenging-client   2026-11-30T04:12:09Z   2026-11-30 12:12:09 +0000 UTC   https://oauth-openshift.apps.prod.example.in/oauth/token/implicit   user:full
sha256~8kWm2nQx5vRt7yBc1zLp4sDf6gHj9aKe0uIo3qNv7Ty   console                        2026-11-30T05:40:51Z   2026-11-30 13:40:51 +0000 UTC   https://console-openshift-console.apps.prod.example.in/auth/callback   user:full
```

Notice the 8 hour gap between CREATED and EXPIRES. To kill a session right away, run `oc logout` on that machine, which deletes the token on the server, or delete the token object by name.

> 💡 **Old tokens keep their old rules**
> 
> A token stores its own lifetime when it is created. Changing tokenConfig only affects tokens issued after the change. To force everyone onto the new rules today, an admin has to delete existing tokens, which logs everyone out.

---

## 5. OAuth Clients: Who Is Asking for a Token

Every token is issued to an **OAuth client**. OpenShift creates a few for itself. You can add your own for internal tools that want users to sign in with their OpenShift identity.

```bash
oc get oauthclients console openshift-browser-client openshift-challenging-client \
  -o custom-columns=NAME:.metadata.name,CHALLENGE:.respondWithChallenges,REDIRECT:.redirectURIs[0]
```

*List the three built in clients you will deal with most, with the fields that matter.*

```plaintext
NAME                           CHALLENGE   REDIRECT
console                        <none>      https://console-openshift-console.apps.prod.example.in/auth/callback
openshift-browser-client       <none>      https://oauth-openshift.apps.prod.example.in/oauth/token/display
openshift-challenging-client   true        https://oauth-openshift.apps.prod.example.in/oauth/token/implicit
```

- **console:** the web console. Tokens from browser logins belong to this client.
- **openshift-challenging-client:** used by `oc login -u name`, where the CLI answers a password challenge.
- **openshift-browser-client:** used by the *Copy login command* page, which displays a token you can paste into `oc login --token`.

Vanya's team also had a small claims dashboard that needed OpenShift logins. A custom OAuthClient gave it shorter tokens than the cluster default.

```yaml
apiVersion: oauth.openshift.io/v1
kind: OAuthClient
metadata:
  name: claims-dashboard
secret: replace-with-a-long-random-value
redirectURIs:
  - https://claims-dashboard.apps.prod.example.in/oauth/callback
grantMethod: prompt
accessTokenMaxAgeSeconds: 3600
accessTokenInactivityTimeoutSeconds: 900
```

*oauthclient-claims-dashboard.yaml. Per client values override tokenConfig for tokens issued to this client.*

`grantMethod: prompt` asks users to approve the scopes the first time. `auto` skips that screen and is only right for apps you fully trust. You can also tighten a built in client, for example `oc patch oauthclient console --type merge -p '{"accessTokenInactivityTimeoutSeconds":900}'` gives the web console a stricter 15 minute idle timeout.

---

## 6. Custom Login Pages

The confusing provider list was the second finding. Two changes fixed it. First, provider names became human: `corp-sso` instead of `ldap`. Second, the team replaced the default pages with branded templates.

```bash
oc adm create-login-template > login.html
oc adm create-provider-selection-template > providers.html
oc adm create-error-template > errors.html
oc create secret generic login-template --from-file=login.html -n openshift-config
oc create secret generic providers-template --from-file=providers.html -n openshift-config
oc create secret generic error-template --from-file=errors.html -n openshift-config
```

*Generate the starting templates, edit them, then store each one in its own secret in openshift-config.*

The generated files are Go templates with placeholders for the form, the error message and the list of providers. Change the logo, the colours and the help text, but keep the placeholders, or the login form stops working. The key names inside the secrets must stay exactly `login.html`, `providers.html` and `errors.html`.

---

## 7. Applying Changes Safely

Every change to the OAuth resource triggers a rollout of the OAuth server pods. If the new configuration is broken, new logins fail across the whole cluster.

![Rollout flow from top to bottom. You edit the oauth cluster resource, highlighted in yellow. The authentication operator notices the change. New OAuth server pods, oauth-openshift, roll out one by one. From there two results: new logins get the new token rules, shown in black, and old tokens keep their old expiry, shown in grey.](../images/openshift-oauth-configuration/1796023853407-243037689.png)

*The operator does the rollout. Your job is to watch it finish cleanly.*

1. **Save the current state:** `oc get oauth cluster -o yaml > oauth-before.yaml` so you can compare.
2. **Create secrets first:** client secrets, htpasswd data and templates go into `openshift-config` before the OAuth resource refers to them.
3. **Apply the change:** `oc apply -f oauth-cluster.yaml` or a targeted `oc patch`.
4. **Watch the operator:** `oc get co authentication -w` until PROGRESSING goes back to False and DEGRADED stays False.
5. **Test from a fresh terminal:** log in with each provider before closing your admin session.
6. **Remove kubeadmin last:** only after a real user has cluster-admin, run `oc delete secret kubeadmin -n kube-system`.

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.16.21   True        True          False      12s     OAuthServerDeploymentProgressing: deployment/oauth-openshift.openshift-authentication: observed generation is 7, desired generation is 8.
authentication   4.16.21   True        False         False      2m41s
```

When Vanya applied the final file on a Thursday evening, the rollout took under three minutes. The next morning the login page showed the company logo with one *Sign in with Corp SSO* button and a small *Emergency access* link. Tokens showed 8 hour expiry, idle sessions died after 30 minutes, and `kubeadmin` was gone. The audit closed both findings four days early.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift runs its own OAuth server; the API server only validates the tokens it issues.
- Reality: tokenConfig changes apply to new tokens; old tokens live out their original lifetime.
- Reality: several identity providers can sit side by side in one OAuth resource.
- Reality: kubeadmin is meant for first setup only and should be removed once real admins exist.

**❌ Cons**

- Myth: OpenShift logins work exactly like plain Kubernetes with kubeconfig certificates.
- Myth: lowering the token lifetime logs everyone out immediately.
- Myth: you have to pick one identity provider for the whole cluster.
- Myth: kubeadmin is a normal account you should keep for daily work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting referenced secrets in the wrong namespace | Operator degrades and the provider vanishes from the login page | Keep them in openshift-config |
| Writing the idle timeout as a number | The API rejects the patch because it expects a duration | Use a string like 1800s |
| Using oc edit and replacing the whole providers list | An existing provider disappears and its users are locked out | Read the resource first and keep every provider you still need |
| Deleting kubeadmin before testing a new admin | No one can log in as cluster-admin | Grant cluster-admin to a real user and test it first |
| Removing placeholders from login.html | The login form renders but cannot submit | Edit styles and text only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does login work in OpenShift? | Built in OAuth server, identity providers, access tokens the API server validates |
| Where is OAuth configured? | The OAuth resource named cluster, secrets in openshift-config, authentication operator |
| How do you shorten session lifetime? | accessTokenMaxAgeSeconds and accessTokenInactivityTimeout, per client overrides, only new tokens affected |
| What is an OAuthClient? | The app asking for a token, built in console and CLI clients, custom clients with redirect URIs |
| Logins broke after a change. What now? | oc get co authentication, oauth-openshift pod logs, check secrets, revert the resource |

#### A weak answer and a strong one

> I would change the session time in the console settings so users get logged out faster.

> Tokens come from the built in OAuth server, so I would set accessTokenMaxAgeSeconds and accessTokenInactivityTimeout in the OAuth resource named cluster, then watch the authentication operator roll out new oauth-openshift pods. Existing tokens keep their old expiry, so if the audit needs it today I would also delete old tokens. On my last cluster we moved from 24 hour tokens to 8 hours with a 30 minute idle timeout.

The strong answer names the real resource, knows the operator does the rollout and catches the detail about existing tokens, which is what interviewers listen for.

---

## 11. Try This Today

Use Red Hat OpenShift Local, which is free with a Red Hat developer account and gives you kubeadmin on your own laptop. It needs about 4 CPUs and 11 GB of free memory.

- **Start it:** `crc setup` then `crc start`, and log in with the kubeadmin password it prints.
- **Read:** `oc get oauth cluster -o yaml` and `oc get oauthclients`, and note what is already set.
- **Change tokens:** patch tokenConfig to 3600 seconds and a 300s idle timeout, then watch `oc get co authentication -w`.
- **Prove it:** log in again as the developer user and run `oc get useroauthaccesstokens` to see a one hour expiry.
- **Brand it:** generate a login template, change the heading text, store it in openshift-config and point templates.login at it.

---

## 12. Key Takeaways

- OpenShift has its own OAuth server in openshift-authentication, run by the authentication operator.
- One resource, the OAuth object named cluster, holds identity providers, token rules and login templates.
- accessTokenMaxAgeSeconds sets the hard token lifetime and accessTokenInactivityTimeout kills idle sessions.
- Token rule changes only apply to new tokens, and OAuthClients can override them per app.
- Referenced secrets live in openshift-config, and every change should be followed by watching the operator.
- Next up is **ConfigMaps**, which starts the Secrets and Configuration module by showing how to keep app settings out of your container images.
