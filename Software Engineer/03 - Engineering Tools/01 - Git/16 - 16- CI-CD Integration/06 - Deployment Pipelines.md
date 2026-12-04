# Deployment Pipelines

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/deployment-pipelines

A deployment pipeline moves one artifact through environments. Each stage raises confidence and the artifact never changes.

---

## 1. One Artifact Several Stages

![One artifact promoted through environments with an approval](../images/deployment-pipelines/1785586506894-766828216.png)

```yaml
jobs:
  deploy-dev:
    environment: dev
    steps: [ ./deploy.sh dev $IMAGE ]

  deploy-staging:
    needs: deploy-dev
    environment: staging

  deploy-production:
    needs: deploy-staging
    environment: production        # with a required reviewer
```

---

## 2. Promotion Not Rebuilding

```bash
docker tag registry/app:v2.1.0 registry/app:production
# not: docker build for each environment
```

Configuration differs between environments and the binary does not. Anything else means you tested something you did not ship.

---

## 3. A Real-Life Analogy

A product moving through inspection stages.

The same physical item is checked more carefully at each stage. Making a new one for the final inspection would defeat the purpose.

---

## 4. Approval Gates

```yaml
environment:
  name: production
  # required reviewers configured in the repository settings
```

Automatic to staging and a human decision for production is the usual shape. The gate is also where a change window or a freeze is enforced.

---

## 5. Configuration Comes From the Environment

```bash
DATABASE_URL=$PROD_DATABASE_URL ./app
```

If configuration is baked into the artifact, you need a different artifact per environment and the whole model falls apart.

---

## 6. Health Checks and Rollback

```bash
./deploy.sh production "$IMAGE"
./wait-for-healthy.sh || ./rollback.sh

kubectl rollout status deployment/app --timeout=5m
kubectl rollout undo deployment/app
```

A deploy that does not verify the result is not finished. Automatic rollback on a failed health check is what makes frequent deploys safe.

---

## 7. Record What Went Where

```bash
gh api repos/:owner/:repo/deployments
git tag -a deployed/production/2026-08-01 -m "Deployed v2.1.0"
```

During an incident, the first question is what is running. Having a definite answer saves ten minutes at exactly the wrong moment.

---

