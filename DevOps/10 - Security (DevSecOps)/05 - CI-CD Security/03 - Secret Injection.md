# Secret Injection

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secret-injection

Parth was the only DevOps engineer at a direct to consumer fashion brand in Noida, looking after three services that handled about 9,000 orders a day. One Monday a security researcher emailed: the payments service image was public on Docker Hub, and `docker history` showed a live payment gateway API key and a private npm token in plain text. The repository had been created months earlier with public visibility, and nobody noticed.

The image had been pulled 1,340 times. The key was set with `ENV` in the Dockerfile, and the npm token was passed as a build `ARG`, so both were baked into the image layers forever. Rotating them meant rebuilding and redeploying every service that had them inside, and checkout payments were down for 35 minutes while new images rolled out. The founder asked one question in the incident call: how do we make sure a secret is never inside an image again?

![Map of this topic. A black header node reads Secret Injection and points to a dashed box with six parts. Where secrets leak, code, layers and logs. Build time secrets, BuildKit secret mounts. Injection methods, CI, vaults and operators. Runtime in Kubernetes, External Secrets and files. Injecting in CI, fetch, mask and scope. Interview questions, what they really ask.](../images/security-devsecops-secret-injection/1796026586493-85187223.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Injection Is

> 💡 **In one line**
> 
> Secret injection means a secret lives only in a secret manager and is handed to the build step or the running app at the moment it is needed, never written into code, pipeline files, image layers or logs.

The previous topic gave each pipeline its own short lived identity. This one is about what that identity fetches: database passwords, payment gateway keys, npm tokens, TLS keys. The rule is simple. The secret has exactly one home, and everything else holds only a *reference* to it, such as `prod/payments/db`.

When the reference is all that lives in Git, the Dockerfile and the Kubernetes manifests, you can make those files public without leaking anything, and rotating a secret becomes a change in one place.

> Git should know a secret's name, never its value.

---

## 2. Where Secrets Leak

| Leak point | How it happens | Why it is bad |
|---|---|---|
| Pipeline YAML | A key pasted into env: in the workflow file | It lives in Git history even after you delete it |
| Dockerfile ENV | ENV GATEWAY_API_KEY=... | Anyone who pulls the image can read it |
| Docker build ARG | ARG NPM_TOKEN then RUN npm ci | Build args used in RUN are recorded in image history |
| Build logs | set -x, printenv, or a debug step | Logs are kept for months and read by many people |
| Artifacts | A .env file zipped into the build output | Downloadable by anyone with read access |
| Command line flags | --password=secret on a command | Visible to other users through ps and in shell history |

Here is what the researcher saw. This is the kind of output you get from `docker history` on an image built with `ENV` and `ARG` secrets; the values below are fake.

```bash
docker history --no-trunc --format '{{.CreatedBy}}' payments:1.4.1 | grep -iE 'key|token'
```

```plaintext
ENV GATEWAY_API_KEY=pg_live_7Hq2Xk9Lm4RtV8bN3cZ1
RUN |1 NPM_TOKEN=npm_4fGh8Kq2Lp9Zx7Vb3Nm1Rt6Yc0Wd5Ea2Sj8 /bin/sh -c npm ci # buildkit
```

Deleting the line in a later layer does not help. Every layer is still in the image, and tools like `dive` or a plain `docker save` can open them.

---

## 3. Ways to Inject a Secret

| Method | Where it fits | Watch out for |
|---|---|---|
| CI platform secrets | Small teams, tokens for the pipeline itself | Copies drift from the real source; rotation is manual |
| Fetch from a secret manager in the job | AWS Secrets Manager, Azure Key Vault, GCP Secret Manager, Vault | Needs an identity, ideally OIDC |
| BuildKit secret mount | Private package tokens during docker build | Only for build time; nothing reaches the final image |
| External Secrets Operator | Apps on Kubernetes reading from a cloud secret manager | Kubernetes Secrets are only base64 encoded; enable etcd encryption and RBAC |
| Secrets Store CSI Driver | Mount secrets as files without a Kubernetes Secret | App must read files, and sync needs extra setup |
| Platform native references | ECS task definition secrets, App Runner, Cloud Run | Grant the task role read access to just those secrets |

![Secret flow in a CI job from top to bottom. A secret manager in yellow, the single source of truth. The CI job authenticates with an OIDC role and no stored key. It fetches the secret at runtime into a masked environment variable or temp file. One step uses it and never echoes or saves it. At the bottom in black, the job ends and the runner and secret are destroyed.](../images/security-devsecops-secret-injection/1796026591817-145288232.png)

*The secret exists on the runner only for the steps that need it, and the runner itself is thrown away.*

---

## 4. Injecting Secrets in a CI Job

Parth's migration job needs the production database password. Instead of copying it into GitHub secrets, the job assumes an OIDC role and reads it from AWS Secrets Manager.

```yaml
      - uses: aws-actions/configure-aws-credentials@a03048d87541d1d9fcf2ecf528a4a65ba9bd7838
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gh-payments-prod-migrate
          aws-region: ap-south-1
      - uses: aws-actions/aws-secretsmanager-get-secrets@1d6311ab61b4856de027ff508aac818ddc1e141b
        with:
          secret-ids: |
            DB,prod/payments/db
          parse-json-secrets: true
      - name: Run migrations
        run: ./scripts/migrate.sh
```

*The secret `prod/payments/db` is JSON with host, username and password keys. With `parse-json-secrets` and the alias `DB`, they become `DB_HOST`, `DB_USERNAME` and `DB_PASSWORD`, and the action masks the values in logs.*

```bash
#!/usr/bin/env bash
set -euo pipefail

export PGPASSWORD="$DB_PASSWORD"
psql "host=$DB_HOST user=$DB_USERNAME dbname=payments sslmode=require" -f migrations/latest.sql
unset PGPASSWORD
```

*The password goes in through `PGPASSWORD`, not a command line flag, so it never shows in `ps`. The script passes shellcheck.*

If a step accidentally prints the value, the log shows asterisks. On a GitHub hosted runner the line looks like this.

```plaintext
Connecting as payments_app with password ***
```

> **Note**
> 
> Masking is a safety net, not a wall. If a step base64 encodes or splits the secret, the new string is not masked. Register derived values yourself with `echo "::add-mask::$VALUE"`, and never run `set -x` or `printenv` in jobs that hold secrets.

Two more habits matter. Scope secrets to the step that needs them with a step level `env:`, not the whole job. And keep production secrets in a GitHub environment with required reviewers, so they are released only to approved deploy jobs.

---

## 5. Secrets at Build Time: BuildKit Secret Mounts

Builds often need a token to download private packages. BuildKit, the default builder in current Docker releases, can mount a secret as a file for a single `RUN` instruction. It is never written to any layer.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
USER 1000
CMD ["node", "dist/server.js"]
```

*The `.npmrc` with the token exists only while `npm ci` runs. The multi stage build keeps build tools out of the final image too. Passes hadolint.*

```bash
docker build --secret id=npmrc,src="$HOME/.npmrc" -t payments:1.4.2 .
```

*`id` must match the Dockerfile. In CI, write the token to a file under `$RUNNER_TEMP`, build, then delete the file.*

Run the same `docker history` check on the new image and the grep returns nothing. That check is worth adding to the pipeline as a cheap guard, alongside a secret scanner such as Trivy or gitleaks.

---

## 6. Secrets at Runtime in Kubernetes

The running app needs the gateway key too. Parth installed the External Secrets Operator, which reads from AWS Secrets Manager using an IAM role for the operator's service account and keeps a normal Kubernetes Secret in sync.

![Runtime secret flow from top to bottom. AWS Secrets Manager in yellow holding prod/payments/gateway. The External Secrets Operator syncs it every hour. A Kubernetes Secret in the payments namespace. A read only volume at /var/run/secrets/payments. At the bottom in black, the app reads the file, with no rebuild needed to rotate.](../images/security-devsecops-secret-injection/1796026592431-362630656.png)

*The image never contains the key. Rotation happens in Secrets Manager and flows down to the pods.*

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: payments-gateway
  namespace: payments
spec:
  refreshInterval: 1h
  secretStoreRef:
    name: aws-secrets-manager
    kind: ClusterSecretStore
  target:
    name: payments-gateway
  data:
    - secretKey: api-key
      remoteRef:
        key: prod/payments/gateway
        property: api_key
```

*Only a reference to the secret is in Git. The operator creates the Kubernetes Secret `payments-gateway` with one key, `api-key`.*

```yaml
      containers:
        - name: payments
          image: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/payments:1.4.2
          volumeMounts:
            - name: gateway
              mountPath: /var/run/secrets/payments
              readOnly: true
      volumes:
        - name: gateway
          secret:
            secretName: payments-gateway
```

*Part of the Deployment. The full manifest passes kubeconform in strict mode.*

```bash
kubectl get externalsecret -n payments
kubectl exec -n payments deploy/payments -- ls /var/run/secrets/payments
```

```plaintext
NAME               STORETYPE            STORE                 REFRESH INTERVAL   STATUS         READY
payments-gateway   ClusterSecretStore   aws-secrets-manager   1h                 SecretSynced   True
api-key
```

Why a file and not an environment variable? Environment variables are inherited by child processes, show up in crash dumps and debug endpoints, and never change while the process runs. A mounted Secret file is updated by the kubelet after the Secret changes, so an app that re-reads it can pick up a rotated key without a restart. Volumes mounted with `subPath` do not get these updates.

---

## 7. Parth's Fix, Step by Step

1. **Contain:** rotated the gateway key and npm token, made the Docker Hub repository private, then moved images to Amazon ECR with tag immutability.
2. **Move secrets to one home:** stored all six production secrets in AWS Secrets Manager under `prod/payments/`.
3. **Clean the Dockerfile:** removed every `ENV` and `ARG` secret and used a BuildKit secret mount for npm.
4. **Fix CI:** fetched secrets at runtime through the OIDC role, scoped to the steps that need them.
5. **Fix runtime:** installed External Secrets Operator and mounted the key as a read only file.
6. **Guard it:** added gitleaks on pull requests and a `docker history` grep that fails the build if it finds key or token patterns.

Three months later the payment provider asked every merchant to rotate keys after an incident on its side. Parth updated one value in Secrets Manager, waited for the next sync, and ran a rolling restart. No rebuild, no downtime, and the whole thing took 20 minutes on a Tuesday afternoon.

> 💡 **The real win**
> 
> The leak was bad, but the 35 minute outage came from secrets being baked into images. Once images held only references, rotation stopped being an emergency and became a routine change.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a private registry still shares images with every CI job, laptop and contractor that can pull them.
- Reality: build args used in RUN appear in image history; use secret mounts instead.
- Reality: Kubernetes Secrets are base64 encoded, not encrypted, unless you enable encryption at rest.
- Reality: log masking misses transformed values, so do not print secrets at all.

**❌ Cons**

- Myth: a secret in a private image is safe.
- Myth: ARG is safe because it is not ENV.
- Myth: a Kubernetes Secret is encrypted by default.
- Myth: CI masking means printing secrets is harmless.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secrets in Dockerfile ENV or ARG | Anyone who pulls the image reads them | BuildKit secret mounts at build, injection at runtime |
| Deleting a leaked secret from Git | It stays in history and forks | Rotate the secret first, then clean history if needed |
| Job wide env for a secret | Every step, including third party actions, can read it | Step level env for the one step that needs it |
| Passing passwords as flags | Visible in ps and shell history | Use environment variables or files the tool reads |
| Mounting a Secret with subPath | Rotated values never reach the pod | Mount the whole volume, or restart on change |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass a secret to a Docker build? | BuildKit --mount=type=secret, never ARG or ENV, multi stage builds |
| How do your pods get secrets? | Secret manager as source, External Secrets or CSI driver, mounted files, RBAC |
| Environment variable or file? | Files can be rotated in place and leak less; env vars leak to children and dumps |
| Does masking protect secrets in CI logs? | Partly; transformed values slip through, so never print them |
| A key leaked in a public image. First step? | Rotate the key immediately, then remove the image and fix the build |

#### A weak answer and a strong one

> We put secrets in environment variables in the Dockerfile so the app can read them.

> Secrets live only in AWS Secrets Manager. CI fetches them at runtime through an OIDC role and scopes them to one step. Builds use BuildKit secret mounts, so nothing reaches a layer, and a pipeline check greps image history to prove it. On Kubernetes, External Secrets Operator syncs them into Secrets that we mount as read only files, so rotating a key needs no rebuild.

The strong answer covers build time, CI and runtime separately and shows how rotation works, which is usually the follow up question.

---

## 10. Try This Today

See the difference between a baked secret and a mounted one in about 15 minutes with Docker Desktop or Docker Engine on any laptop.

- **Bake one:** build a tiny Alpine image with `ARG TOKEN` and `RUN echo done`, pass `--build-arg TOKEN=fake123`, then run `docker history --no-trunc` and find it.
- **Mount one:** rebuild with `RUN --mount=type=secret,id=token wc -c /run/secrets/token` and `--secret id=token,src=token.txt`. Check history again; it is gone.
- **Test masking:** in a free GitHub repo add a secret, then in a workflow print it plain and base64 encoded. Compare which one shows as `***`.
- **Scan:** run `gitleaks detect` on one of your old repositories and see what turns up.

---

## 11. Key Takeaways

- A secret should have one home, a secret manager, and everything else should hold only its name.
- Never put secrets in Dockerfile ENV or ARG; use BuildKit secret mounts for build time needs.
- In CI, fetch secrets at runtime with an OIDC identity and scope them to the step that needs them.
- On Kubernetes, sync secrets with External Secrets Operator or the CSI driver and mount them as files.
- Masking is a safety net; the real rule is never to print, save or bake a secret.
- Next up is **Dependency Scanning**, which moves from protecting the pipeline's secrets to checking the third party code it pulls into every build.
