# Docker Hub

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-hub

Zara was the only DevOps engineer at a logistics SaaS company in Pune with about 30 developers. Every Monday at 11 AM the team shipped a release. One Monday, 40 pipeline jobs failed within ten minutes, all with the same red line: `toomanyrequests: You have reached your unauthenticated pull rate limit`. Nobody had changed the Dockerfiles. Nobody had touched the runners.

The company ran 12 self hosted CI runners in a private subnet on AWS. Every one of them reached the internet through a single NAT gateway, so to Docker Hub they all looked like one IP address. Each build pulled `node`, `postgres` and `redis` anonymously. The release slipped by 90 minutes while Zara retried jobs by hand. That evening Zara sat down to understand what Docker Hub actually is, how it counts pulls, and how to use it properly.

![Map of this topic. At the top is Docker Hub. Below it are six parts: what it is, the default registry. Rate limits, why CI suddenly breaks. How names resolve, short names and full addresses. Zara's fix, tokens and a cache. Trust and pushing, badges and tokens. And interview questions, what they really ask.](../images/docker-docker-hub/1796022473734-435434154.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Hub Actually Is

> 💡 **In one line**
> 
> Docker Hub is the public container registry run by Docker Inc. at hub.docker.com, and it is the registry every Docker client uses by default when an image name does not mention any other registry.

The previous topic covered registries as a general idea: a server that stores images as repositories and tags, and hands them out over an HTTP API. Docker Hub is one such registry, the oldest and the biggest. It hosts official images such as `nginx`, `python` and `postgres`, plus millions of repositories from companies and individuals.

Beyond storage it adds a web UI, organizations, access tokens, webhooks and Docker Scout vulnerability insights. Underneath, it speaks the same OCI distribution API as Amazon ECR or a self hosted Harbor, so moving images between them is easy.

> Docker Hub is not Docker. Docker is the tool; Docker Hub is one place the tool can fetch images from, and simply the one it picks when you do not say otherwise.

---

## 2. How a Short Name Turns Into a Docker Hub Address

When you type `docker pull nginx`, the client quietly expands the name. A full image reference has four parts: `registry/namespace/repository:tag`. Anything you leave out gets a default.

| You type | Docker reads it as | Why |
|---|---|---|
| nginx | docker.io/library/nginx:latest | No registry, no namespace, no tag, so all three defaults apply |
| nginx:1.27 | docker.io/library/nginx:1.27 | Official images live in the library namespace |
| zaradev/invoice-api | docker.io/zaradev/invoice-api:latest | A namespace is given, but the registry is still Docker Hub |
| ghcr.io/acme/api:2.1 | ghcr.io/acme/api:2.1 | The first part has a dot, so it is treated as a registry host |
| localhost:5000/api | localhost:5000/api:latest | A port or localhost also marks a registry host |

![Flow of a pull from top to bottom: you type docker pull nginx. The client fills in the defaults to make docker.io/library/nginx:latest, highlighted in yellow. The daemon gets a token from auth.docker.io. The registry at registry-1.docker.io sends the manifest. Finally the layers are downloaded and the image is ready on the host.](../images/docker-docker-hub/1796022474463-926038674.png)

*A short name hides a registry, a namespace, a tag and a token request.*

Notice the two hostnames. `docker.io` is the name you see in references, but the daemon actually talks to `registry-1.docker.io` for images and `auth.docker.io` for tokens. Even anonymous pulls fetch a short lived token first. A firewall that blocks either one breaks pulls in confusing ways.

```bash
docker pull nginx:1.27
docker image ls nginx
```

*Pull a specific tag, then list local copies of that repository.*

```plaintext
1.27: Pulling from library/nginx
Digest: sha256:9bc02ee2f39c552d604522f2307c819fa7f6ab07def42dc9e209e5a93691e179
Status: Downloaded newer image for nginx:1.27
docker.io/library/nginx:1.27

REPOSITORY   TAG       IMAGE ID       CREATED       SIZE
nginx        1.27      5b4184a03af7   3 weeks ago   192MB
```

This output is from Docker Engine on an Ubuntu 24.04 laptop; your digest, dates and size will differ. The last line of the pull shows the fully expanded name.

---

## 3. Official, Verified and Community Images

Anyone with a free account can publish to Docker Hub, so not every image deserves the same trust. Docker Hub marks a few groups with badges.

| Badge | Who publishes it | Example | What it does and does not promise |
|---|---|---|---|
| Docker Official Image | Curated by Docker with the upstream project | nginx, postgres, python | Reviewed Dockerfiles and regular rebuilds; not a promise of zero CVEs |
| Verified Publisher | A company whose identity Docker has checked | Images from vendors such as Grafana Labs | The account really is that company; Docker does not review every image |
| Sponsored OSS | Open source projects in Docker's sponsorship programme | Many CNCF and community tools | A real open source project; quality still varies |
| No badge | Any individual or team account | someuser/node-tools | No checks at all, so read the Dockerfile and scan it first |

You can filter for official images from the command line too.

```bash
docker search --filter is-official=true --limit 3 postgres
```

```plaintext
NAME       DESCRIPTION                                     STARS     OFFICIAL
postgres   The PostgreSQL object-relational database sy…   14512     [OK]
```

Your star count will differ. Before trusting any image, open its page and check three things: when the tag was last pushed, whether the Dockerfile is linked, and the Docker Scout vulnerability summary.

---

## 4. Logging In and Pushing Your Own Image

A free Docker Personal account gives you a namespace such as `zaradev`, unlimited public repositories and a limited number of private ones. Companies usually create an **organization** so repositories belong to the team, not to one person who might leave.

#### Create an access token, never use your password

In Docker Hub, go to Account settings, then Personal access tokens, and generate one with only the scopes you need: read only for pulling, read and write for pushing. Tokens can be revoked one at a time and keep working with two factor authentication turned on.

```bash
echo "$DOCKERHUB_TOKEN" | docker login -u zaradev --password-stdin
```

*`--password-stdin` keeps the token out of your shell history and the process list.*

```plaintext
WARNING! Your credentials are stored unencrypted in '/home/zara/.docker/config.json'.
Configure a credential helper to remove this warning. See
https://docs.docker.com/go/credential-store/

Login Succeeded
```

That warning is real and worth acting on. Without a credential helper, the token sits base64 encoded, not encrypted, in `~/.docker/config.json`. On a laptop, install the credential helper for your OS keychain.

#### Tag and push

```bash
docker tag invoice-api:1.4.0 zaradev/invoice-api:1.4.0
docker push zaradev/invoice-api:1.4.0
```

*`docker tag` adds a second name that includes your namespace. Docker refuses to push a name you do not own.*

```plaintext
The push refers to repository [docker.io/zaradev/invoice-api]
3f6a2c1b9d04: Pushed
8e1d7b5a2c66: Pushed
4b0e9c3d1a27: Mounted from library/node
1.4.0: digest: sha256:d47a81eab34a27b6c30c0929ca46b30096db991a65993da8a5eadbb342bea21e size: 1785
```

The line *Mounted from library/node* means Docker Hub already had that base layer, so it linked it instead of uploading it again. Only your own layers travel over the network, which is why the second push of a small code change is fast.

---

## 5. Pull Rate Limits and Why CI Breaks

Docker Hub serves an enormous number of pulls every day, so it limits how many each user can make. Since April 2025 the published limits are about 10 pulls per hour per IP address for anonymous users and 100 pulls per hour for a free Personal account. Paid plans get much higher limits under a fair use policy. These numbers have changed before, so check the current docs.

Two details catch teams out. Anonymous pulls are counted **per IP address**, so every runner behind one NAT gateway shares one small bucket. And a pull is counted per manifest request, so a pipeline that pulls three base images on every job uses three pulls each time, even when nothing changed.

![Two rows. The top row shows the problem: 12 CI runners behind one NAT IP make anonymous pulls, which are counted per IP address, until the limit is reached and Docker Hub returns 429 toomanyrequests, shown in grey. An arrow labelled the fix leads to the bottom row: log in with a token so pulls are counted per account, highlighted in yellow, then a pull through cache in ECR that keeps a copy, also yellow, so builds pass and Docker Hub is hit only on cache misses, shown in black.](../images/docker-docker-hub/1796022475228-210728850.png)

*Anonymous pulls from many machines share one IP and one small limit.*

#### Check how many pulls you have left

```bash
TOKEN=$(curl -s "https://auth.docker.io/token?service=registry.docker.io&scope=repository:ratelimitpreview/test:pull" | jq -r .token)
curl -s --head -H "Authorization: Bearer $TOKEN" https://registry-1.docker.io/v2/ratelimitpreview/test/manifests/latest | grep -i ratelimit
```

*Docker provides the `ratelimitpreview/test` image for this check. A HEAD request does not use up a pull.*

```plaintext
ratelimit-limit: 10;w=3600
ratelimit-remaining: 2;w=3600
docker-ratelimit-source: 203.0.113.42
```

This is what Zara saw from one of the runners; your numbers will differ. `w=3600` is the window in seconds, and the source is the shared NAT IP. Two pulls left for the whole fleet explained the Monday failures exactly.

> 💡 **Why it worked yesterday**
> 
> Rate limits do not fail gradually. A pipeline runs fine for weeks, then the team adds runners or a busy release day doubles the jobs, and suddenly every build fails at once. When a pull fails with a 429, look at the count, not at your Dockerfile.

---

## 6. Docker Hub Compared With Other Registries

| Registry | Best fit | Auth | Notes |
|---|---|---|---|
| Docker Hub | Public images and open source distribution | Docker ID and access tokens | Default for every client; pull limits apply |
| Amazon ECR | Workloads running on AWS | IAM roles | Private by default; pull through cache for Docker Hub |
| GitHub Container Registry | Code that lives on GitHub | GITHUB_TOKEN or a PAT | Address is ghcr.io; links images to repos |
| Azure Container Registry | Workloads on AKS and Azure | Microsoft Entra ID | Geo replication on the Premium tier |
| Google Artifact Registry | Workloads on GKE and Cloud Run | Google Cloud IAM | Remote repositories can cache Docker Hub |

Most companies use more than one: public base images from Docker Hub, and their own images in the cloud registry next to the clusters that run them.

---

## 7. Zara's Fix, Step by Step

Zara wanted a fix that no busy release day could break again.

1. **Create an organization:** move the company images from personal accounts to an organization so access survives people leaving.
2. **Use a read only token in CI:** store it as a secret so every pull counts against an account, not the shared IP.
3. **Add a pull through cache:** an ECR pull through cache rule for Docker Hub, so each base image is fetched once and then served from inside AWS.
4. **Pin base images:** replace `node:latest` with `node:22-alpine` so builds are repeatable and cache hits stay high.
5. **Push with a write token:** only the release job gets a token that can push.
6. **Watch the headers:** a small scheduled job logs `ratelimit-remaining` so the team sees trouble before builds fail.

```yaml
name: build
on:
  push:
    branches: [main]
jobs:
  image:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: docker/login-action@v3
        with:
          username: ${{ vars.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: zaradev/invoice-api:${{ github.sha }}
```

*A GitHub Actions job that logs in to Docker Hub before building, so every pull and the final push are authenticated. The image is tagged with the commit SHA.*

For machines that pull a lot but never push, such as developer VMs in an office, a registry mirror in `/etc/docker/daemon.json` helps too. `mirror.gcr.io` is Google's public cache of popular Docker Hub images. Restart the daemon after editing the file.

```json
{
  "registry-mirrors": ["https://mirror.gcr.io"]
}
```

*The daemon tries the mirror first for Docker Hub images and falls back to Docker Hub itself.*

The next Monday, 52 jobs ran and not one hit a limit. Builds were also about 40 seconds faster, because base images now came from inside AWS.

---

## 8. Common Myths

**✅ Pros**

- Reality: an official badge means curated builds and regular updates, and you should still scan for CVEs.
- Reality: plain names like nginx are shortcuts for docker.io/library/nginx:latest.
- Reality: logged in pulls are counted per account, which is what fixes shared NAT problems.
- Reality: most teams keep private images in ECR, GHCR, ACR or Artifact Registry and use Hub for public ones.

**❌ Cons**

- Myth: official images are guaranteed to be free of vulnerabilities.
- Myth: Docker Hub is only used when you type docker.io.
- Myth: logging in makes no difference to rate limits.
- Myth: every company must keep all its images on Docker Hub.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pulling anonymously in CI | Shared NAT IP hits the limit and builds fail | Log in with a read only access token |
| Using your account password in scripts | Breaks with 2FA and cannot be revoked alone | Create scoped personal or organization access tokens |
| Relying on the latest tag | Builds change silently when upstream pushes | Pin a version tag, or a digest for full repeatability |
| Trusting any image with many pulls | Old or abandoned images carry known CVEs | Prefer official or verified images and scan them |
| Pushing company code to a public repo | Source and secrets become visible to anyone | Use a private repo in an organization, or a cloud registry |

---

## 10. Interview Questions on This Topic

These questions test whether you have used Docker in real pipelines.

| Question | What a strong answer includes |
|---|---|
| What happens when you run docker pull nginx? | Expansion to docker.io/library/nginx:latest, token from auth.docker.io, manifest and layers |
| Official image vs verified publisher? | Curated by Docker versus identity checked company; neither means zero CVEs |
| CI fails with toomanyrequests. Why? | Anonymous pulls per IP behind NAT; log in, cache, mirror, pin tags |
| How should CI authenticate to Docker Hub? | Scoped access token in a secret, --password-stdin or docker/login-action |
| Why not keep everything on Docker Hub? | Private images closer to workloads, IAM based auth, no public exposure |

#### A weak answer and a strong one

> Docker Hub is a website where we download Docker images. If it gives an error we just retry the pipeline.

> Docker Hub is Docker's public registry and the default for any image name without a host, so nginx really means docker.io/library/nginx:latest. In my last team our runners shared one NAT IP and kept hitting the anonymous pull limit. I moved CI to a read only access token, added an ECR pull through cache and pinned base image tags, and the 429 errors stopped.

The strong answer explains name expansion, the real cause of 429 errors and a fix the candidate actually shipped.

---

## 11. Try This Today

All of this works on a free Docker Personal account and Docker Desktop or Docker Engine, in about 30 minutes.

- **Check your limit:** run the two line rate limit check from section 5 and note your limit and remaining pulls.
- **Create a token:** in Docker Hub account settings, create a read and write personal access token and log in with `--password-stdin`.
- **Push something:** tag any local image as `yourname/hello:1.0`, push it, then delete it locally and pull it back.
- **Compare:** run the rate limit check again after logging in and see how the limit changes.

---

## 12. Key Takeaways

- Docker Hub is Docker's public registry and the default for every image name that has no registry host.
- nginx expands to docker.io/library/nginx:latest, and official images live in the library namespace.
- Badges tell you who published an image, not that it is safe, so still scan and pin.
- Use scoped access tokens with --password-stdin or docker/login-action, never your password.
- Anonymous pulls are limited per IP, so log in, cache and mirror to keep CI stable.
- Next up is **Docker Workflow**, which joins the client, daemon, registry and Docker Hub into one path from code to a running container.
