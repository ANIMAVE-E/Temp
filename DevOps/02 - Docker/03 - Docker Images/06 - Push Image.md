# Push Image

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-push-image

Prisha was the DevOps lead at a lending startup in Gurugram with about 4 lakh borrowers. One Saturday at 6:30 AM, an AWS billing alarm woke Prisha up: estimated charges for the month had jumped by ₹3.4 lakh overnight. Someone had launched 40 GPU instances in a region the company had never used.

The trail led back to a `docker push`. Late on Friday, a developer wanted to test the payments service on a personal laptop at home, so they pushed the image to their own Docker Hub account. The repository was public. The Dockerfile had a `COPY . .` line, and the project folder contained a `.env` file with an AWS access key. Automated bots scan public images for secrets, and it took them under three hours to find it. The push itself worked perfectly. Everything around it was wrong.

![Map of this topic. A black header node reads Push Image and points to a dashed box with six parts in two rows. Top row: what a push does, local image to registry, in yellow; log in and name, registry host in the tag; inside a push, blobs then the manifest. Bottom row: pushing from CI, buildx and OIDC, in yellow; locking it down, private and immutable; interview questions, what they really ask, in grey.](../images/docker-push-image/1796022725803-862525822.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker push Actually Does

> 💡 **In one line**
> 
> docker push uploads a local image to a registry under the exact name and tag you give it, sending only the layers the registry does not already have, and then publishes a manifest that anyone with pull access can download.

A push is the opposite of a pull, with one big difference. Docker pulls for you automatically when you run a container, but it never pushes on its own. Every push is a deliberate act, which also means every leaked image started with someone typing a command.

Where an image goes is decided entirely by its name. If the name has no registry host, Docker assumes Docker Hub. That is why naming and tagging come before pushing, and why getting them wrong sends images to places you did not mean.

> Pulling is about trust. Pushing is about responsibility, because whatever you push, someone else will run.

---

## 2. Log In and Name the Image for Its Registry

Every registry needs you to log in before you can push. The command differs a little for each one.

| Registry | Login command | Image name looks like |
|---|---|---|
| Docker Hub | docker login | prisha/payments-api:1.4.2 |
| GitHub Container Registry | echo $TOKEN \| docker login ghcr.io -u USER --password-stdin | ghcr.io/my-org/payments-api:1.4.2 |
| Amazon ECR | aws ecr get-login-password \| docker login --username AWS --password-stdin HOST | 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2 |
| Google Artifact Registry | gcloud auth configure-docker asia-south1-docker.pkg.dev | asia-south1-docker.pkg.dev/my-project/apps/payments-api:1.4.2 |
| Azure Container Registry | az acr login --name myregistry | myregistry.azurecr.io/payments-api:1.4.2 |

```bash
aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin 123456789012.dkr.ecr.ap-south-1.amazonaws.com
```

*ECR gives a token valid for 12 hours. `--password-stdin` keeps it out of your shell history.*

```plaintext
Login Succeeded
```

> **Note**
> 
> Docker stores your login in `~/.docker/config.json`, or in a credential helper such as the macOS keychain or Docker Desktop's store. Never commit that file, and never pass passwords with `-p` on the command line.

---

## 3. Tag, Then Push

You build images with a short local name. Before pushing, you add a second name that includes the registry host with `docker tag`. Both names point at the same image ID; nothing is copied.

```bash
docker build -t payments-api:1.4.2 .
docker tag payments-api:1.4.2 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2
docker push 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2
```

*Build with a local name, add the registry name, then push.*

On a laptop pushing to ECR, the output looks like this; layer IDs and the digest will differ for you.

```plaintext
The push refers to repository [123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api]
8d3ac3489996: Pushed
4b7a2f1e9c05: Pushed
5c1f0a6e3d82: Layer already exists
2e9b7d4c1a63: Layer already exists
7fb1c3a0e9d4: Layer already exists
1.4.2: digest: sha256:6c2f8e1b4a7d9035e3c6b0f2a8d5e19c4b7a3f60d2e8c5b1a9f4d7e3b06c2a18 size: 1786
```

Only the two layers with your new code were uploaded. The base image layers were already in the registry from an earlier push, so they were skipped. The last line is the most useful one: the digest is the exact name of what you just published, and that is what you should deploy.

#### If you forget the registry name

```bash
docker push payments-api:1.4.2
```

*No host and no namespace, so Docker tries docker.io/library/payments-api, which only the official images programme can push to.*

```plaintext
The push refers to repository [docker.io/library/payments-api]
push access denied, repository does not exist or may require authorization: server message: insufficient_scope: authorization failed
```

---

## 4. What Happens Inside a Push

![Flow in three rows of two steps. First row: the tag matches the registry, host slash repo colon version, then the client gets an auth token with push rights. Second row: check each layer, does the blob already exist, highlighted in yellow, then upload only the missing blobs, layers and config. Third row: put the manifest under the tag, highlighted in yellow, then the registry returns the image digest, shown in black.](../images/docker-push-image/1796022726468-851312924.png)

*Layers go first and the manifest goes last, so a half finished push never shows up under the tag.*

- **Blob check:** for each layer, the client asks the registry whether a blob with that sha256 digest already exists. If it does, the layer is skipped.
- **Cross repository mount:** if the same layer lives in another repository you can read on that registry, it can be linked instead of uploaded again.
- **Upload:** missing layers and the image config are uploaded as blobs, and the registry checks each digest.
- **Manifest:** last of all, the manifest that lists those blobs is stored under your tag. Only now can anyone pull it.

Because the manifest goes last, a push that dies halfway leaves no broken image under the tag. Re-running the same push simply finishes the missing blobs.

---

## 5. Multi Platform Pushes and Pushing From CI

If your servers include ARM machines such as AWS Graviton, build and push both platforms in one step. `docker buildx` pushes each platform and an index that ties them together under one tag.

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2 \
  --push .
```

*One tag, two platforms. Each server pulls the right one automatically.*

In a team, people should not push production images from laptops at all. A pipeline should do it, using short lived credentials. This GitHub Actions workflow uses OpenID Connect, so no AWS keys are stored in GitHub.

```yaml
name: build-and-push
on:
  push:
    tags: ["v*"]
permissions:
  id-token: write
  contents: read
jobs:
  push:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          platforms: linux/amd64,linux/arm64
          push: true
          tags: ${{ steps.ecr.outputs.registry }}/payments-api:${{ github.ref_name }}
```

*Runs when a version tag like v1.4.2 is pushed to Git, assumes an IAM role through OIDC and pushes both platforms to ECR.*

---

## 6. Locking Down Where Images Go

A push is only as safe as the registry settings and the files that go into the image. These are the controls that matter.

| Control | How to turn it on | What it prevents |
|---|---|---|
| Private repository | Default on ECR, ACR and Artifact Registry; choose private on Docker Hub | Strangers pulling internal code |
| Tag immutability | ECR: aws ecr put-image-tag-mutability --image-tag-mutability IMMUTABLE | Silently overwriting 1.4.2 with different code |
| Scan on push | ECR: --image-scanning-configuration scanOnPush=true | Shipping known CVEs unnoticed |
| Least privilege push | IAM policy or team permissions per repository | Any developer pushing to production repos |
| .dockerignore | A file next to the Dockerfile | .env, .git and keys ending up in layers |

```plaintext
.git
.env
.env.*
*.pem
node_modules
coverage
Dockerfile
.dockerignore
```

*A .dockerignore that keeps secrets and junk out of the build context.*

Remember that layers are permanent. If a secret was copied in one layer and deleted in a later one, it is still inside the image and anyone who pulls it can extract it. The only fix for a leaked secret is to revoke it.

---

## 7. Prisha's Fix, Step by Step

Prisha first stopped the damage, then changed how images reach a registry at all.

1. **Revoke first:** deactivate the leaked AWS access key, terminate the 40 instances and raise a billing case with AWS support.
2. **Remove the public image:** delete the Docker Hub repository, while accepting that copies may already exist elsewhere.
3. **Add .dockerignore everywhere:** every service got the file above, and the scan found two more images with `.env` files inside.
4. **Create private ECR repositories:** with tag immutability and scan on push turned on.
5. **Move pushes to CI:** only the GitHub Actions role can push, through OIDC, and developer IAM users lost `ecr:PutImage`.
6. **Deploy by digest:** the deploy job reads the digest from the push output so production runs exactly what was scanned.

![Pipeline in three rows. First row: merge to main after the pull request is approved, then GitHub Actions assumes an OIDC role with no stored keys, highlighted in yellow. Second row: build and scan with a .dockerignore and no secrets, then push to private ECR with an immutable version tag, highlighted in yellow. Third row, in black: deploy by digest, the same bytes everywhere.](../images/docker-push-image/1796022727057-864088039.png)

*After the fix, no human pushes production images and no long lived keys exist to leak.*

AWS waived most of the charge after the case was reviewed, but the real win came later. In the next quarter's audit, zero images contained secrets, and no tag in production had ever been overwritten.

> 💡 **What changed**
> 
> The docker push command was the same. Prisha changed who is allowed to push, where images can go, what files can enter an image, and made the registry refuse to overwrite a version.

---

## 8. Common Myths

**✅ Pros**

- Reality: a deleted file still exists in the earlier layer, so a secret in any layer is leaked.
- Reality: a push needs a tag that includes the registry host, otherwise it goes to Docker Hub.
- Reality: by default most registries let you overwrite a tag; immutability must be turned on.
- Reality: only the missing layers are uploaded, so a code change pushes in seconds.

**❌ Cons**

- Myth: deleting a secret in a later RUN step removes it from the image.
- Myth: docker push knows which registry you are logged in to.
- Myth: once 1.4.2 is pushed, it can never change.
- Myth: every push uploads the whole image again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . with no .dockerignore | .env files and keys end up in public layers | Add a .dockerignore before the first build |
| Pushing only latest | No way to roll back to a known version | Push a version tag, and deploy by digest |
| Passing passwords with -p | Token saved in shell history and CI logs | Use --password-stdin or a credential helper |
| Pushing from laptops to production repos | Untested images reach users | Push only from CI with a dedicated role |
| Pushing an amd64 image from CI to ARM nodes | exec format error on Graviton | Use buildx with --platform for both |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What do you need before docker push works? | Login, a tag with the registry host, push permission on that repository |
| Why was only part of the image uploaded? | Blob check by digest, existing layers skipped, cross repo mounts |
| How do you stop a tag being overwritten? | Tag immutability on the registry, version tags, deploy by digest |
| How should CI authenticate to ECR? | OIDC role with short lived credentials, no stored access keys |
| A secret was pushed in an image. What now? | Revoke the secret first, then remove the image and fix the build |

#### A weak answer and a strong one

> You run docker login and docker push and the image goes to the registry.

> I tag the image with the full registry path, log in with a short lived token, and push. Only missing layers are uploaded, and the manifest goes last, so the registry returns a digest I deploy with. In production, only CI pushes, through an OIDC role, to private ECR repositories with immutable tags and scan on push.

The strong answer covers the mechanism, the output that matters and the guardrails, which shows the candidate has thought about what happens after the push.

---

## 11. Try This Today

You can practise pushing for free with a local registry, so nothing leaves your machine.

- **Start a registry:** `docker run -d -p 5000:5000 --name registry registry:2`.
- **Tag and push:** `docker pull alpine:3.22`, then `docker tag alpine:3.22 localhost:5000/lab/alpine:1.0` and `docker push localhost:5000/lab/alpine:1.0`.
- **See layer reuse:** tag the same image as `localhost:5000/lab/alpine:1.1` and push again. Every layer says *Layer already exists*.
- **Pull it back:** remove the local copies with `docker image rm` and pull `localhost:5000/lab/alpine:1.0`.
- **Clean up:** `docker rm -f registry` when you are done.

---

## 12. Key Takeaways

- docker push uploads missing layers first and the manifest last, then returns the digest of what you published.
- The tag decides the destination, so it must include the registry host for anything other than Docker Hub.
- Log in with --password-stdin or a credential helper, and use OIDC in CI instead of stored keys.
- Use private repositories, tag immutability, scan on push and a .dockerignore.
- A secret in any layer is leaked for good, so revoke it first.
- Next up is **Tag Image**, which goes deeper into naming versions, moving tags and building a tagging scheme your whole team can follow.
