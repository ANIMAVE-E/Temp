# GitOps Basics

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/gitops-basics

GitOps makes a Git repository the definition of what should be running. An agent in the cluster continuously makes reality match it.

---

## 1. The Repository Is the Source of Truth

![An agent watching the repository and reconciling the cluster](../images/gitops-basics/1785586812986-420096710.png)

```bash
# the repository holds the desired state
clusters/production/deployment.yaml

# Argo CD or Flux watches it and applies any difference
```

Nobody runs `kubectl apply`. Changing production means merging a pull request.

---

## 2. Pull Not Push

```bash
# push model: CI has cluster credentials and deploys
# pull model: the cluster reads the repository itself
```

The agent runs inside the cluster and pulls, so CI never needs production credentials. That is a real security improvement over the push model.

---

## 3. A Real-Life Analogy

A thermostat.

You set the target and it keeps adjusting until the room matches. You do not turn the heating on and off yourself.

---

## 4. Drift Correction

```bash
kubectl scale deployment/app --replicas=10        # manual change
# the agent notices and puts it back to what the repository says
```

Manual changes are reverted automatically. That is either exactly what you want or extremely annoying during an incident, and it is worth agreeing in advance.

---

## 5. Rollback Is a Revert

```bash
git revert <the commit>
git push
# the agent reconciles the cluster back
```

The deployment history is the Git history. That makes it reviewable, auditable and revertable with tools everyone already knows.

---

## 6. Separate the Config Repository

```bash
github.com/company/app             # application source
github.com/company/app-config      # deployment manifests
```

Keeping them apart means a config change does not rebuild the application, and the config repository can have different permissions.

CI updates the image tag in the config repository, which triggers the deploy.

---

## 7. Secrets

```bash
# Sealed Secrets: encrypted, safe to commit
kubeseal < secret.yaml > sealed-secret.yaml

# or External Secrets, which reads from a secrets manager
```

Plain Kubernetes secrets are base64, not encryption. Committing one is committing the credential.

---

