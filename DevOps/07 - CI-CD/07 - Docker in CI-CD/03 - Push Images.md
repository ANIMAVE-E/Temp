# Push Images

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-push-images

Vanya was one of three DevOps engineers at a logistics SaaS company in Pune. The platform had 22 microservices, and every one of them was built in GitHub Actions and pushed to Amazon ECR. The pushes used an IAM user called `ci-pusher` whose access key had been pasted into 22 repositories as secrets two years ago. Nobody remembered who created it.

One Monday the security team rotated that key after an audit. By 11 AM, 40 pipeline runs had failed with `no basic auth credentials`, and releases were blocked for three hours while Vanya updated secrets repo by repo. Worse, the `shipment-api` pipeline had a push script that ended in `|| true`. Its push failed quietly, the deploy step ran anyway, and it rolled out the old `latest` image that another branch had pushed the night before. Drivers in Nashik saw yesterday's route plans for 25 minutes. Vanya decided that pushing an image had to become boring, safe and traceable.

![Map of this topic. In the centre is Push Images. Around it are six parts: what a push sends, the layers, config and manifest. Logging in with tokens and credential helpers. The push command with its output, errors and flags. Pushing from CI with OIDC and no stored keys. Digests, the receipt of a push. And interview questions, what they really ask.](../images/ci-cd-push-images/1796033786656-361947621.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pushing an Image Really Means

> 💡 **In one line**
> 
> Pushing an image means uploading its layers, its config and its manifest to a container registry under a repository name and tag, so any machine with permission can later pull exactly the same bytes by that tag or by the digest the registry returns.

An image is not one file. It is a set of compressed **layers**, a small JSON **config** with settings like the entrypoint and environment, and a **manifest** that lists them all by their sha256 hashes. A push sends these pieces to a **registry**, which stores them inside a **repository** such as `shipment-api`. The **tag** is just a movable label that points at one manifest.

The registry host is part of the image name. Docker reads everything before the first slash as the registry, if it contains a dot or a colon or is localhost. With no host, it assumes Docker Hub.

| Registry | Image name looks like | Typical CI login |
|---|---|---|
| Docker Hub | docker.io/acme/shipment-api:1.4.0 | Access token with docker login |
| GitHub Container Registry | ghcr.io/acme/shipment-api:1.4.0 | GITHUB_TOKEN with packages: write |
| Amazon ECR | 123456789012.dkr.ecr.ap-south-1.amazonaws.com/shipment-api:1.4.0 | aws ecr get-login-password, 12 hour token |
| Google Artifact Registry | asia-south1-docker.pkg.dev/acme-prod/apps/shipment-api:1.4.0 | Workload Identity Federation or gcloud auth |
| Azure Container Registry | acmeprod.azurecr.io/shipment-api:1.4.0 | az acr login or a service principal |
| GitLab Container Registry | registry.gitlab.com/acme/shipment-api:1.4.0 | CI_REGISTRY_USER and CI_REGISTRY_PASSWORD |

---

## 2. How a Push Works Under the Hood

A push follows the OCI Distribution API, the same protocol every major registry speaks. The client never blindly uploads everything.

![Flow of a push in two rows. Top row: docker push of repo tag sha-3f9a1c2, then auth where the registry checks the token, then a layer check asking whether each blob already exists, highlighted in yellow. Bottom row: upload of only the missing layers, then a manifest PUT so the tag points to it, then the digest returned, the sha256 of the manifest, shown as the final outcome.](../images/ci-cd-push-images/1796033787861-945034193.png)

*Layers the registry already has are skipped, which is why the second push of a service is much faster than the first.*

1. The client gets a bearer token from the registry using your stored credentials.
2. For every layer it asks the registry whether that blob already exists, using a HEAD request on its digest.
3. Missing layers are uploaded, usually in chunks. Shared base layers are often already there.
4. The config blob is uploaded, then the manifest is PUT under the tag you chose.
5. The registry replies with the manifest digest. That digest is the true identity of what you pushed.

---

## 3. Logging In Without Leaking Secrets

Every registry needs credentials before it accepts a push. Always pass them on standard input so they never appear in shell history or process lists.

```bash
echo "$DOCKERHUB_TOKEN" | docker login --username acmeci --password-stdin
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.ap-south-1.amazonaws.com
```

*The first line logs in to Docker Hub with an access token. The second asks ECR for a temporary password and pipes it straight into docker login. For ECR the username is always the literal word AWS.*

On a fresh Ubuntu runner with no credential helper, the output looks like this:

```plaintext
WARNING! Your credentials are stored unencrypted in '/home/runner/.docker/config.json'.
Configure a credential helper to remove this warning. See
https://docs.docker.com/go/credential-store/

Login Succeeded
```

That warning matters on shared machines like a self hosted Jenkins agent. The token sits base64 encoded in `~/.docker/config.json`, which is readable, not encrypted. On long lived agents, use a credential helper such as `docker-credential-ecr-login` for ECR, or run `docker logout` at the end of the job. On ephemeral GitHub hosted runners the machine is destroyed after the job, so the risk is smaller.

> **Note**
> 
> An ECR token from get-login-password is valid for 12 hours. A Jenkins agent that logged in at 9 AM will start failing pushes with no basic auth credentials around 9 PM. Log in at the start of every job, not once per machine.

---

## 4. The Push Command and Its Output

```bash
docker tag shipment-api:dev 123456789012.dkr.ecr.ap-south-1.amazonaws.com/shipment-api:sha-3f9a1c2
docker push 123456789012.dkr.ecr.ap-south-1.amazonaws.com/shipment-api:sha-3f9a1c2
```

*The local image gets a full name that includes the registry, then it is pushed.*

On a GitHub hosted Ubuntu runner the output looks like this; layer IDs, sizes and the digest will differ:

```plaintext
The push refers to repository [123456789012.dkr.ecr.ap-south-1.amazonaws.com/shipment-api]
7c2b8e41f0a9: Pushed
1d5f3a92c6e0: Pushed
9b4e0c7d2a18: Layer already exists
4f8a1c3e9d27: Layer already exists
3e7b9f1a5c04: Layer already exists
sha-3f9a1c2: digest: sha256:8c41e0b7d2f95a3c6e18b0f4d7a92e5c1b3f8d60a4e7c9b2f15d8a3e6c0b7f49 size: 1782
```

Only two layers were uploaded: the code layer and the dependencies layer that changed. The three base layers were already in the repository. The last line is the most important line in the log: the digest of what is now stored.

| Error you see | What it really means | Fix |
|---|---|---|
| no basic auth credentials | Not logged in, or the ECR token expired | Run the login step in the same job, before the push |
| denied: requested access to the resource is denied | Logged in, but no permission on that repository or namespace | Check the repo name and the IAM or token scopes |
| name unknown: The repository with name 'shipment-api' does not exist | ECR does not create repositories on push by default | Create it with Terraform or aws ecr create-repository |
| tag invalid: The image tag 'sha-3f9a1c2' already exists ... cannot be overwritten because the repository is immutable | The repository has tag immutability on | Good protection; push a new tag instead |
| unauthorized: authentication required | Docker Hub or GHCR token missing or wrong | Use an access token, not an account password |

Two more flags are useful. `docker push --all-tags` (or `-a`) pushes every local tag of a repository in one go. `docker push -q` prints only the final name, which keeps CI logs short.

---

## 5. Pushing From GitHub Actions With OIDC

Long lived access keys in repository secrets were the root of Vanya's Monday. The modern way is **OpenID Connect**: GitHub gives each job a signed token, and AWS STS swaps it for short lived credentials of an IAM role that trusts only your repository.

![Flow of a push from CI in two rows. Top row: the GitHub Actions job asks for an OIDC token, then AWS STS, highlighted in yellow, trusts GitHub and gives a role, then ECR login with a 12 hour token. Bottom row: build and push with a tag of sha plus the commit, then the digest output handed to the deploy job as the final outcome.](../images/ci-cd-push-images/1796033788892-137791580.png)

*No password or access key is stored anywhere. Credentials live for the length of the job.*

```yaml
name: build-and-push
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
env:
  AWS_REGION: ap-south-1
  ECR_REPOSITORY: shipment-api
jobs:
  push:
    runs-on: ubuntu-24.04
    outputs:
      digest: ${{ steps.build.outputs.digest }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ${{ env.AWS_REGION }}
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - id: build
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          platforms: linux/amd64
          tags: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:sha-${{ github.sha }}
      - run: echo "Pushed ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}@${{ steps.build.outputs.digest }}"
```

*.github/workflows/push.yml*

- **id-token: write:** lets the job request an OIDC token. Without it, configure-aws-credentials cannot assume the role.
- **role-to-assume:** an IAM role whose trust policy allows only `repo:acme/shipment-api:ref:refs/heads/main` to assume it.
- **amazon-ecr-login:** runs the ECR login for you and outputs the registry host.
- **build-push-action with push: true:** builds and pushes in one step, and outputs the digest.
- **outputs.digest:** passes the exact digest to a later deploy job, so deploy never guesses.

The role itself needs only push permissions on one repository. This is the whole policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "ecr:GetAuthorizationToken",
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:PutImage",
        "ecr:BatchGetImage"
      ],
      "Resource": "arn:aws:ecr:ap-south-1:123456789012:repository/shipment-api"
    }
  ]
}
```

*GetAuthorizationToken must use Resource *, the rest are scoped to one repository.*

---

## 6. Pushing From Jenkins or GitLab With a Script

Not every team runs GitHub Actions. The same steps work as a plain script in a Jenkins stage or a GitLab job. The first line after the shebang is the part beginners skip.

```bash
#!/usr/bin/env bash
set -euo pipefail

REGISTRY="123456789012.dkr.ecr.ap-south-1.amazonaws.com"
IMAGE="${REGISTRY}/shipment-api"
TAG="sha-${GIT_COMMIT:0:7}"

aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin "${REGISTRY}"

docker build --pull -t "${IMAGE}:${TAG}" .
docker push "${IMAGE}:${TAG}"

DIGEST=$(docker inspect --format '{{index .RepoDigests 0}}' "${IMAGE}:${TAG}")
echo "pushed ${DIGEST}"
```

*push.sh, run from a Jenkins stage. Jenkins sets GIT_COMMIT for Git checkouts.*

- **set -e:** stops the script on the first failed command, so a failed push can never be followed by a deploy.
- **pipefail:** makes the login pipeline fail if `aws` fails, not only if `docker login` fails.
- **RepoDigests:** after a push, Docker records the registry digest locally, so the script can print it.

```plaintext
pushed 123456789012.dkr.ecr.ap-south-1.amazonaws.com/shipment-api@sha256:8c41e0b7d2f95a3c6e18b0f4d7a92e5c1b3f8d60a4e7c9b2f15d8a3e6c0b7f49
```

---

## 7. Vanya's Pipeline, Fixed Properly

Two weeks after that Monday, Vanya rolled out one shared workflow for all 22 services. Here is what changed.

1. **Delete the old key:** the `ci-pusher` IAM user and all 22 repository secrets were removed.
2. **Add OIDC:** one IAM role per service, trusting only that repository and the main branch.
3. **Create repositories in Terraform:** with tag immutability on and scan on push enabled.
4. **Push unique tags:** every image is pushed as `sha-` plus the commit, never only `latest`.
5. **Fail loudly:** no `|| true` anywhere; a failed push fails the job.
6. **Deploy the digest:** the deploy job reads `needs.push.outputs.digest` and rolls out `shipment-api@sha256:...`.

> 💡 **What changed**
> 
> The registry and Docker stayed the same. What changed was that credentials now expire on their own, every push has a unique tag that cannot be overwritten, and the deploy step receives the exact digest that was pushed. The next key rotation took zero minutes because there was no key.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker skips layers the registry already has, so most pushes upload only a few MB.
- Reality: tags are movable labels; only the digest identifies the exact image you pushed.
- Reality: OIDC gives short lived credentials, so there is nothing to rotate or leak.
- Reality: a push that fails must stop the pipeline, or deploy may ship something old.

**❌ Cons**

- Myth: every push uploads the whole image again.
- Myth: once you push a tag, it always means the same image.
- Myth: storing a registry password as a CI secret is safe enough forever.
- Myth: a failed push is harmless if the build passed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing only latest | Two branches overwrite each other and deploy picks the wrong one | Push a unique tag per commit, add latest only if you need it |
| Using docker login -p password | The secret shows in history and process lists | Use --password-stdin |
| Logging in to ECR once per agent | Pushes fail after 12 hours | Log in at the start of every job |
| Ending the push with \|\| true | A failed push is hidden and an old image is deployed | Let the step fail, use set -euo pipefail |
| One admin key for every repo | A leak exposes every registry and one rotation breaks all pipelines | OIDC roles scoped to one repository |
| Forgetting the registry in the tag | docker push tries Docker Hub and gets denied | Tag with the full registry host first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens during docker push? | Auth token, layer existence checks, upload of missing blobs, manifest PUT, digest returned |
| Why is the second push faster? | Registries keep layers by digest, so shared and unchanged layers are skipped |
| How do you authenticate CI to ECR safely? | OIDC to an IAM role, short lived token, least privilege on one repository |
| Tag versus digest? | Tag is a movable pointer; digest is the sha256 of the manifest and never changes |
| Push fails with no basic auth credentials. Why? | Missing login step or an expired 12 hour ECR token |

#### A weak answer and a strong one

> I run docker login with the username and password and then docker push, and the image goes to Docker Hub.

> Our pipeline gets short lived AWS credentials through OIDC, logs in to ECR with get-login-password, and pushes a tag made from the commit SHA. Docker uploads only the layers the registry is missing, then puts the manifest and gets a digest back. We pass that digest to the deploy job and our ECR repositories have tag immutability on, so a tag can never point at a different image later.

The strong answer covers security, the mechanism and traceability, and it shows the candidate has actually run this in a real pipeline.

---

## 11. Try This Today

You can practise the full push flow for free in about 20 minutes, with no cloud account.

- **Start a local registry:** `docker run -d -p 5000:5000 --name registry registry:3`
- **Tag and push:** `docker pull alpine:3.20`, then `docker tag alpine:3.20 localhost:5000/lab/alpine:v1` and `docker push localhost:5000/lab/alpine:v1`. Note the digest.
- **See layer reuse:** tag the same image as `localhost:5000/lab/alpine:v2` and push again. Every layer says Layer already exists.
- **Check the catalog:** `curl http://localhost:5000/v2/_catalog` and `curl http://localhost:5000/v2/lab/alpine/tags/list`.
- **Then try GHCR:** in a public GitHub repo, push to `ghcr.io` with `GITHUB_TOKEN` and `permissions: packages: write`.

---

## 12. Key Takeaways

- A push uploads layers, config and manifest, and the registry returns the manifest digest.
- Registries skip layers they already hold, so pushes after the first one are small.
- Pass credentials with --password-stdin, and in CI prefer OIDC over stored keys.
- ECR tokens last 12 hours and repositories are not created on push by default.
- Push a unique tag per commit, fail the job on any push error, and hand the digest to deploy.
- Next up is **Pull Images**, which covers how servers, Kubernetes nodes and CI runners download images safely, quickly and without hitting rate limits.
