# Development

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-development

Tara was a backend engineer at a grocery delivery startup in Pune. Fourteen developers shared one development server, a single virtual machine called dev-box. To try a change, someone would SSH in, run `git pull`, rebuild the Node.js orders service and restart it. It took about 25 minutes, and only one person could do it at a time, so Slack had a queue every afternoon.

One Monday a teammate pulled a branch with a half finished database migration. The migration dropped a column, the orders service crashed, and the shared dev database was left broken. Nobody could test anything for three hours, which meant roughly 42 engineer hours lost before lunch. While fixing it, Tara noticed something worse: the dev database was a copy of production from six months earlier, full of real customer names and phone numbers. And dev-box was billed at about ₹31,000 a month, running all night and every weekend with nobody using it.

Tara's lead asked for a proper development environment by the end of the sprint. This lesson walks through what Tara built.

![Map of this topic. In the centre is Development. Around it are six parts: what it is, the first shared place code runs. Auto deploy, every merge with no tickets. Three kinds, local, shared and preview. Previews per PR, one namespace each. Dev config, small, noisy and with fake data. And interview questions, what they really ask.](../images/ci-cd-development/1796024436246-450023704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Development Environment Is

> 💡 **In one line**
> 
> The development environment is the first shared, deployed copy of your application, updated automatically with every merged change, where developers check that their code works together with everyone else's before it moves on to staging and production.

Your laptop is where you write code. The development environment, usually called **dev**, is where that code first runs on real infrastructure next to the code of the rest of the team. It has the same kind of containers, the same Kubernetes or VM setup and the same network shape as later environments, but smaller and cheaper.

In a typical pipeline the order is development, then staging, then production. Dev sits at the fast end: changes land many times a day, breaking it is expected, and resetting it should be boring.

> Dev is allowed to break. It is not allowed to stay broken.

---

## 2. Local, Shared and Preview Environments

When people say "dev" they can mean three different things. Knowing which one you mean avoids a lot of confusion in design meetings.

| Kind | Where it runs | Who uses it | Good for | Weak at |
|---|---|---|---|---|
| Local | Your laptop with Docker Compose or a tool like kind | One developer | Fast edit and run loops | Does not match the cluster or network setup |
| Shared dev | A namespace or VM in a dev cloud account | The whole team | Checking merged code works together | One bad merge blocks everyone |
| Preview (ephemeral) | A short lived namespace per pull request | The PR author and reviewers | Testing a change before merge | Costs grow if cleanup fails |

Most teams end up with all three. Local is for writing code, preview environments are for reviewing a pull request, and shared dev is the integration point after merge.

---

## 3. How a Change Reaches Development

The first rule of a healthy dev environment is that nobody deploys to it by hand. Every merge to the main branch builds an image and deploys it automatically.

![Flow from top to bottom. Merge to main, after a pull request is approved. CI build and tests, with unit tests, lint and an image build. Image pushed, tagged with the commit SHA. kubectl apply -k with the development overlay, highlighted in yellow. Development is live, about 6 minutes after merge.](../images/ci-cd-development/1796024437253-129212262.png)

*No tickets, no queue. The pipeline deploys every merge to dev.*

Here is the GitHub Actions workflow Tara wrote. The tests run in a separate CI workflow that must pass before merge, so this one only builds and deploys.

```yaml
name: deploy-development
on:
  push:
    branches: [main]
permissions:
  contents: read
  packages: write
concurrency:
  group: deploy-development
  cancel-in-progress: true
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment:
      name: development
      url: https://orders.dev.example.com
    env:
      IMAGE: ghcr.io/example-org/orders-api:${{ github.sha }}
    steps:
      - uses: actions/checkout@v4
      - name: Build and push image
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          echo "$GH_TOKEN" | docker login ghcr.io -u "${{ github.actor }}" --password-stdin
          docker build -t "$IMAGE" .
          docker push "$IMAGE"
      - name: Write kubeconfig
        env:
          KUBECONFIG_DATA: ${{ secrets.DEV_KUBECONFIG }}
        run: |
          mkdir -p ~/.kube
          printf '%s' "$KUBECONFIG_DATA" > ~/.kube/config
      - name: Deploy to development
        working-directory: k8s/overlays/development
        run: |
          kustomize edit set image orders-api="$IMAGE"
          kubectl apply -k .
          kubectl rollout status deployment/orders-api -n development --timeout=180s
```

*.github/workflows/deploy-development.yml*

- **on: push to main:** every merged pull request triggers a deploy. No human picks the moment.
- **concurrency:** if two merges land a minute apart, the older run is cancelled and only the newest commit is deployed.
- **environment: development:** GitHub records each deploy against the development environment and shows its URL on the commit. Secrets scoped to that environment are only visible to this job.
- **Image tag = commit SHA:** you can always tell exactly which commit is running in dev. Never deploy a floating tag like `latest`.
- **kubectl rollout status:** the job fails if the new pods do not become ready in 180 seconds, so a broken merge shows up as a red pipeline, not a silent outage.

When the deploy finishes, the last step prints the rollout result. This is what a healthy run shows in the GitHub Actions log:

```plaintext
deployment.apps/orders-api configured
Waiting for deployment "orders-api" rollout to finish: 0 of 1 updated replicas are available...
deployment "orders-api" successfully rolled out
```

---

## 4. Development Config: Small, Noisy and Safe

Dev should run the same container image that will later go to staging and production. What changes is configuration. Kustomize overlays are a clean way to keep one base and a small set of dev specific changes.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: development
resources:
  - ../../base
patches:
  - path: dev-patch.yaml
configMapGenerator:
  - name: orders-api-config
    behavior: merge
    literals:
      - LOG_LEVEL=debug
      - PAYMENTS_MODE=sandbox
      - FEATURE_FLAGS=all-on
images:
  - name: orders-api
    newName: ghcr.io/example-org/orders-api
    newTag: dev-latest
```

*k8s/overlays/development/kustomization.yaml*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
spec:
  replicas: 1
  template:
    spec:
      containers:
        - name: orders-api
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*k8s/overlays/development/dev-patch.yaml: one replica and small requests instead of the base's three replicas and 1 GiB*

The pipeline's `kustomize edit set image` step replaces `dev-latest` with the commit SHA before applying, so the placeholder tag never reaches the cluster. You can see exactly what dev will receive by rendering the overlay locally, without touching any cluster:

```bash
kubectl kustomize k8s/overlays/development | grep -E 'LOG_LEVEL|PAYMENTS_MODE|replicas|cpu|memory'
```

```plaintext
  LOG_LEVEL: debug
  PAYMENTS_MODE: sandbox
  replicas: 1
            memory: 512Mi
            cpu: 100m
            memory: 256Mi
```

Three dev habits are worth copying. Logs are at `debug` so problems are easy to trace. Payments and SMS point at sandbox or test modes, so nobody charges a real card or messages a real customer. And new features behind flags are switched on, so half built work gets exercised early.

---

## 5. Preview Environments for Every Pull Request

A shared dev environment only sees code after it is merged. Preview environments go one step earlier: each pull request gets its own short lived copy of the app, so reviewers can click around the change before it touches main.

![Lifecycle of a preview environment in two rows. First row: PR opened, pull request 123. Namespace created, pr-123 on the dev cluster. App deployed, using the image built from the PR head SHA, highlighted in yellow. Second row: team reviews the change at pr-123.dev.example.com. PR closed, and the namespace is deleted, shown as the final outcome.](../images/ci-cd-development/1796024438546-793538760.png)

*A preview lives exactly as long as its pull request.*

```yaml
name: preview-environment
on:
  pull_request:
    types: [opened, synchronize, reopened, closed]
permissions:
  contents: read
  packages: write
concurrency:
  group: preview-${{ github.event.pull_request.number }}
  cancel-in-progress: true
env:
  NS: pr-${{ github.event.pull_request.number }}
jobs:
  deploy:
    if: github.event.action != 'closed'
    runs-on: ubuntu-latest
    environment:
      name: preview
      url: https://pr-${{ github.event.pull_request.number }}.dev.example.com
    env:
      IMAGE: ghcr.io/example-org/orders-api:${{ github.event.pull_request.head.sha }}
    steps:
      - uses: actions/checkout@v4
      - name: Build and push image
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          echo "$GH_TOKEN" | docker login ghcr.io -u "${{ github.actor }}" --password-stdin
          docker build -t "$IMAGE" .
          docker push "$IMAGE"
      - name: Write kubeconfig
        env:
          KUBECONFIG_DATA: ${{ secrets.DEV_KUBECONFIG }}
        run: |
          mkdir -p ~/.kube
          printf '%s' "$KUBECONFIG_DATA" > ~/.kube/config
      - name: Deploy preview
        working-directory: k8s/overlays/preview
        run: |
          kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
          kubectl label namespace "$NS" preview=true --overwrite
          sed -i "s/PREVIEW_HOST/${NS}.dev.example.com/" ingress-patch.yaml
          kustomize edit set namespace "$NS"
          kustomize edit set image orders-api="$IMAGE"
          kubectl apply -k .
  cleanup:
    if: github.event.action == 'closed'
    runs-on: ubuntu-latest
    steps:
      - name: Write kubeconfig
        env:
          KUBECONFIG_DATA: ${{ secrets.DEV_KUBECONFIG }}
        run: |
          mkdir -p ~/.kube
          printf '%s' "$KUBECONFIG_DATA" > ~/.kube/config
      - name: Delete preview namespace
        run: kubectl delete namespace "$NS" --ignore-not-found
```

*.github/workflows/preview.yml*

- **create namespace with --dry-run piped to apply:** a common trick to make namespace creation safe to repeat. A plain `kubectl create` fails the second time a PR is updated.
- **The preview=true label:** lets a nightly job find and delete any preview namespace whose cleanup was missed.
- **The cleanup job:** runs when the PR is merged or closed and deletes the whole namespace, which removes every object inside it.
- **Wildcard DNS:** a single `*.dev.example.com` record and a wildcard TLS certificate let every preview get its own URL without a DNS change.

---

## 6. Data, Secrets and Cost in Development

#### Fake data, never a production copy

Tara deleted the old production copy and wrote a seed file with 500 fake customers and 2,000 fake orders, generated with names like "Test User 017" and phone numbers from a reserved test range. A small script resets dev to that known state whenever someone breaks it.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="${1:-development}"
POD=$(kubectl get pod -n "$NS" -l app=orders-db -o jsonpath='{.items[0].metadata.name}')

kubectl exec -n "$NS" "$POD" -- psql -U orders -d orders \
  -c "TRUNCATE orders, customers RESTART IDENTITY CASCADE;"
kubectl exec -i -n "$NS" "$POD" -- psql -U orders -d orders < seed/dev-seed.sql

echo "Reset ${NS}: fake customers and orders loaded"
```

*scripts/reset-dev-data.sh: takes a namespace, so it also works for pr-123 previews*

Running `./scripts/reset-dev-data.sh development` prints psql's status for each statement. Against Tara's seed file the output looks like this:

```plaintext
TRUNCATE TABLE
INSERT 0 500
INSERT 0 2000
Reset development: fake customers and orders loaded
```

> 💡 **Why fake data matters**
> 
> Dev has the weakest access controls of any environment. Many people can read its database, its logs are verbose and its debug pages are often open. Under India's Digital Personal Data Protection Act, real customer data sitting in such a place is a genuine liability. Seeded fake data removes the risk and makes tests repeatable.

#### Secrets stay separate

Dev gets its own database password, its own sandbox payment keys and its own kubeconfig. Store them as environment scoped secrets in your CI system or in a secret manager, never in the repository. A leaked dev key should be annoying, not dangerous.

#### Turn it off at night

Nobody tests at 3 AM, so dev does not need to run then. A scheduled workflow scales every deployment to zero at 9 PM IST and back to one replica at 8 AM on weekdays. GitHub cron runs in UTC, so 15:30 UTC is 9 PM IST and 02:30 UTC is 8 AM IST.

```yaml
name: dev-office-hours
on:
  schedule:
    - cron: "30 15 * * *"
    - cron: "30 2 * * 1-5"
permissions:
  contents: read
jobs:
  scale:
    runs-on: ubuntu-latest
    steps:
      - name: Write kubeconfig
        env:
          KUBECONFIG_DATA: ${{ secrets.DEV_KUBECONFIG }}
        run: |
          mkdir -p ~/.kube
          printf '%s' "$KUBECONFIG_DATA" > ~/.kube/config
      - name: Scale development
        env:
          SCHEDULE: ${{ github.event.schedule }}
        run: |
          REPLICAS=1
          if [ "$SCHEDULE" = "30 15 * * *" ]; then REPLICAS=0; fi
          kubectl scale deployment --all --replicas="$REPLICAS" -n development
          kubectl get deployments -n development
```

*.github/workflows/dev-office-hours.yml*

Scaling pods to zero only saves money when the cluster also removes the empty nodes. On EKS that is the job of the Cluster Autoscaler or Karpenter; on GKE and AKS the built in cluster autoscaler does it.

---

## 7. Tara's Fix, Step by Step

Here is what Tara actually shipped over the two week sprint, in order.

1. **Move dev into Kubernetes:** a `development` namespace on a small EKS cluster replaced dev-box.
2. **Write the overlay:** one replica, small requests, debug logs, sandbox payments and all feature flags on.
3. **Automate deploys:** the deploy-development workflow ran on every merge. Average time from merge to live dropped from 25 minutes to about 6.
4. **Add previews:** each pull request got a `pr-N` namespace, so half finished migrations broke only their own copy.
5. **Replace the data:** the production copy was deleted and the seed script loaded fake customers in under a minute.
6. **Cut the bill:** night and weekend scale down, with the autoscaler removing idle nodes, brought dev from about ₹31,000 to about ₹17,000 a month even with previews included.

Three weeks later, a teammate merged a change that broke order creation in dev. The deploy pipeline went red within six minutes, the author reverted it, and the next merge fixed dev automatically. Nobody posted in the Slack queue, because there was no queue any more.

---

## 8. Common Myths

**✅ Pros**

- Reality: dev is shared infrastructure, so it needs automation, separate secrets and a reset path.
- Reality: dev should run the same image as production and differ only in configuration and size.
- Reality: fake seeded data is safer and makes bugs easier to reproduce.
- Reality: preview environments catch problems before merge, so shared dev breaks far less often.

**❌ Cons**

- Myth: dev does not matter, so manual deploys over SSH are fine.
- Myth: dev can use a different build or base image as long as it works.
- Myth: a copy of production data makes dev testing more realistic and worth the risk.
- Myth: preview environments are only for frontend teams.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying to dev by hand | Queues, forgotten steps, no record of what is running | Deploy automatically on every merge to main |
| Using the latest tag | Nobody knows which commit is in dev | Tag images with the commit SHA |
| Copying production data into dev | Real customer data leaks through weak dev access | Seed fake data with a reset script |
| Building a separate dev image | Bugs appear only in staging or production | Build once, change only config per environment |
| Previews with no cleanup | Dozens of forgotten namespaces and a growing bill | Delete on PR close and sweep by label nightly |
| Real payment or SMS keys in dev | Test runs charge cards or message customers | Point dev at sandbox and test modes |

---

## 10. Interview Questions on This Topic

Environment questions come up in most DevOps and platform interviews, often as part of a "walk me through your pipeline" discussion.

| Question | What a strong answer includes |
|---|---|
| What is a development environment for? | First shared deployed copy, integration of merged code, fast feedback before staging |
| How do changes get to dev? | Automatic deploy on merge, image tagged with commit SHA, rollout check |
| How is dev different from production? | Same image, smaller size, debug config, sandbox integrations, fake data |
| What are preview environments? | Short lived per PR copies, created on open, deleted on close, wildcard DNS |
| How do you keep dev costs down? | Small requests, scale to zero off hours, autoscaler removes idle nodes, preview cleanup |

#### A weak answer and a strong one

> Development is where developers test their code before it goes to production.

> Dev is the first shared environment after merge. In my last team every merge to main built one image tagged with the commit SHA and a GitHub Actions job applied a Kustomize overlay to a development namespace, so dev was live about six minutes after merge. Dev ran the same image as production with one replica, debug logs, sandbox payments and seeded fake data. Each pull request also got its own preview namespace that was deleted when the PR closed, and we scaled dev to zero at night, which nearly halved its cost.

---

## 11. Try This Today

Build a tiny development environment on your own machine in about 45 minutes, for free.

- **Create a cluster:** install `kind` and run `kind create cluster --name dev`, then `kubectl create namespace development`.
- **Write a base and an overlay:** a Deployment for `nginx` with 3 replicas in `base`, and a `development` overlay that patches it to 1 replica and adds a ConfigMap with `LOG_LEVEL=debug`.
- **Render before you apply:** run `kubectl kustomize overlays/development` and check the replica count and config in the output.
- **Apply and verify:** run `kubectl apply -k overlays/development` and `kubectl get pods -n development`.

---

## 12. Key Takeaways

- The development environment is the first shared, deployed copy of your app, and it is allowed to break but should be quick to fix.
- Deploy to dev automatically on every merge, with images tagged by commit SHA and a rollout check that fails the pipeline.
- Dev runs the same image as production; only configuration, size and integrations change, ideally through overlays.
- Preview environments give each pull request its own copy and protect shared dev from half finished work.
- Use seeded fake data, separate secrets, sandbox integrations and off hours scale down.
- Next up is **Staging**, which covers the production like environment where a release gets its final checks before real users see it.
