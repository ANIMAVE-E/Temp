# Docker Registry

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-registry

Rehan was a DevOps engineer at a quick commerce startup in Gurugram. On the evening of a big Diwali sale, orders jumped from 2,000 to 11,000 a minute, and the Kubernetes cluster scaled out from 12 nodes to 42. The new nodes were ready in three minutes. The pods on them were not. They sat in `ImagePullBackOff` with this message:

`toomanyrequests: You have reached your unauthenticated pull rate limit.` All 30 new nodes went out through one NAT gateway, so Docker Hub saw one IP address pulling the same nginx sidecar and Python base images again and again, without logging in. For 18 minutes the checkout service ran on old pods only, and about 4,000 orders were delayed. The next morning the CTO asked Rehan one question: why does our sale depend on someone else's website? The honest answer was that nobody had thought about where the images actually came from.

![Map of this topic. At the top is a black header node, Docker Registry. Below it, inside a dashed box, are six parts. What a registry is: registry, repository and tag. Reading an image name: host, namespace, repository and tag. Push and pull: layers, manifest and digest. Your own registry: registry:3 on port 5000. Hosted registries: ECR, ACR and Artifact Registry. Interview questions, what they really ask.](../images/docker-docker-registry/1796022743082-113441813.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Registry Actually Is

> 💡 **In one line**
> 
> A Docker registry is a server that stores container images and serves them over an HTTP API, so an image built once can be pushed there and pulled by any machine that needs to run it.

Three words get mixed up all the time, so fix them now.

- **Registry:** the server, such as Docker Hub, Amazon ECR or a registry you run yourself.
- **Repository:** one image family inside a registry, such as `nginx` or `orders-api`, holding many versions.
- **Tag:** a readable label for one version inside a repository, such as `1.27` or `1.4.2`.

Registries follow the OCI Distribution specification, so Docker, Podman, containerd on Kubernetes nodes and CI tools all speak the same protocol. Your laptop builds an image, the registry keeps it, and servers in any region pull it. Without a registry, the only way to move an image is to save it to a tar file and copy it around.

---

## 2. Reading an Image Name

Every image reference has up to five parts. When you leave some out, Docker fills in defaults.

| Part | Example | Default when left out |
|---|---|---|
| Registry host | docker.io, ghcr.io, 123456789012.dkr.ecr.ap-south-1.amazonaws.com | docker.io (Docker Hub) |
| Namespace | library, myteam | library, for official images on Docker Hub |
| Repository | nginx, orders-api | None; always required |
| Tag | 1.27, 1.4.2 | latest |
| Digest | @sha256:9b2c... | None; optional but exact |

So `nginx` really means `docker.io/library/nginx:latest`. This is how Rehan's cluster ended up on Docker Hub without anyone choosing it: the manifests just said `nginx:1.27` and `python:3.12-slim`.

```bash
docker pull nginx:1.27
docker pull docker.io/library/nginx:1.27
```

*Both lines pull exactly the same image. The second one just spells out the defaults.*

---

## 3. How Push and Pull Really Work

An image is not one big file. It is a set of compressed layers plus a small JSON **manifest** that lists those layers by their SHA256 digests. Registries store each layer once as a *blob*, so two images that share a base layer share the storage too.

![Push and pull flow in two rows. Top row from left to right: docker push orders-api:1.4.2. Then check each layer, skipping blobs the registry already has. Then upload missing layers as compressed blobs, in yellow. An arrow goes down to the second row: upload the manifest, which lists layers by digest, in yellow. Then the tag points to the digest, 1.4.2 to sha256:9b2c. Finally, in black, docker pull anywhere, which fetches the manifest first and then the layers.](../images/docker-docker-registry/1796022743934-872202917.png)

*Only missing layers travel. The manifest ties a tag to an exact set of layers.*

- **Push:** the client asks the registry which layer blobs it already has, uploads only the missing ones, then uploads the manifest and points the tag at it.
- **Pull:** the client fetches the manifest for the tag, then downloads only the layers it does not already have locally.
- **Digest:** the SHA256 of the manifest. Change one byte in any layer and the digest changes.

That is why the second push of a small code change takes seconds: only the top layer is new.

---

## 4. Running Your Own Registry in Two Minutes

The open source registry from the CNCF Distribution project runs as a container. Version 3 is the current image, and it listens on port 5000.

```bash
docker run -d -p 5000:5000 --restart=always --name registry \
  -v registry-data:/var/lib/registry registry:3

docker tag orders-api:1.4.2 localhost:5000/orders-api:1.4.2
docker push localhost:5000/orders-api:1.4.2

curl -s http://localhost:5000/v2/_catalog
curl -s http://localhost:5000/v2/orders-api/tags/list
```

*Start a registry with a named volume for storage, push one image to it, then list what it holds through the HTTP API.*

On an Ubuntu 24.04 VM the output looks like this; your layer IDs and digest will differ.

```plaintext
The push refers to repository [localhost:5000/orders-api]
a1f8c2d9e4b7: Pushed
7c3e9b1f5a20: Pushed
f18b02b14138: Pushed
1.4.2: digest: sha256:9b2c4e7f1a3d5b8c0e6f2a4d7b9c1e3f5a8d0b2c4e6f8a1d3b5c7e9f0a2b4c6d size: 1365
{"repositories":["orders-api"]}
{"name":"orders-api","tags":["1.4.2"]}
```

The tag decides where an image goes. Prefixing the name with `localhost:5000/` is what sends this push to your registry instead of Docker Hub.

> **Note**
> 
> Docker trusts plain HTTP only for registries on localhost. For any other host, put the registry behind TLS with a real certificate and turn on authentication. Adding a host to `insecure-registries` in daemon.json is fine for a lab, never for production.

---

## 5. Hosted Registries Compared

Most teams use a managed registry close to where their workloads run.

| Registry | Address format | Good fit |
|---|---|---|
| Docker Hub | docker.io/namespace/repo | Public images and official base images |
| Amazon ECR | ACCOUNT.dkr.ecr.REGION.amazonaws.com/repo | Workloads on EKS, ECS and EC2 |
| Azure Container Registry | NAME.azurecr.io/repo | Workloads on AKS and Azure services |
| Google Artifact Registry | REGION-docker.pkg.dev/PROJECT/REPO/image | Workloads on GKE and Cloud Run |
| GitHub Container Registry | ghcr.io/OWNER/image | Images built in GitHub Actions |
| Harbor | Your own domain | Self hosted, with scanning and replication |

A registry in the same cloud region as your cluster gives faster pulls, no public internet dependency, and access through cloud IAM instead of shared passwords.

---

## 6. Logging In and Pushing to Amazon ECR

ECR uses short lived tokens. `aws ecr get-login-password` prints a token that is valid for 12 hours, and Docker stores it after login.

```bash
aws ecr create-repository --repository-name orders-api \
  --image-tag-mutability IMMUTABLE --region ap-south-1

aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin 123456789012.dkr.ecr.ap-south-1.amazonaws.com

docker tag orders-api:1.4.2 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.4.2
docker push 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.4.2
```

*Create a repository where tags cannot be overwritten, log in with a temporary token, then tag and push.*

The login prints this on a server with no credential helper set up:

```plaintext
WARNING! Your credentials are stored unencrypted in '/home/ubuntu/.docker/config.json'.
Configure a credential helper to remove this warning. See
https://docs.docker.com/go/credential-store/

Login Succeeded
```

On CI servers, use the `amazon-ecr-credential-helper` or your CI's built in ECR login step, so tokens are fetched when needed and not left in a file. On EKS, nodes pull from ECR with their IAM role, so no Kubernetes secret is needed.

---

## 7. Tags, Digests and Why Production Pins Digests

A tag is a pointer, and on most registries anyone with push access can move it. `1.4.2` today may not be the same bytes as `1.4.2` next week. A digest never changes, because it is the hash of the content.

```bash
docker inspect --format '{{index .RepoDigests 0}}' nginx:1.27
```

```plaintext
nginx@sha256:3c4f1a7e9b2d5c8e0a6f4b1d7c9e2a5f8b0d3c6e1a4f7b9d2c5e8a0f3b6d1c4e
```

Kubernetes accepts a tag and a digest together. The digest decides what runs; the tag stays for humans.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.4.2@sha256:9b2c4e7f1a3d5b8c0e6f2a4d7b9c1e3f5a8d0b2c4e6f8a1d3b5c7e9f0a2b4c6d
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*Every replica on every node runs exactly the same image, even if someone retags 1.4.2 later.*

---

## 8. Rehan's Sale Day, Replayed Properly

![Image flow after the fix, from top to bottom. A black node: 30 new nodes on a sale day scale out. They pull from Amazon ECR in Mumbai, in yellow, which holds private repositories and a cache. ECR serves two kinds of images: own images such as orders-api and payments, and cached public images that were fetched only once from Docker Hub. Both lead to a black node: pods start in seconds with no rate limit errors.](../images/docker-docker-registry/1796022744772-590614358.png)

*Nodes talk only to a registry in their own region. Docker Hub is contacted once per image, not once per node.*

Rehan moved every image the cluster needs into ECR in ap-south-1. Company images were pushed there by CI. For public base images, an ECR **pull through cache** rule fetches each image from Docker Hub once, with a logged in Docker Hub account stored in Secrets Manager, and serves it from Mumbai after that.

```bash
aws ecr create-pull-through-cache-rule \
  --ecr-repository-prefix docker-hub \
  --upstream-registry-url registry-1.docker.io \
  --credential-arn arn:aws:secretsmanager:ap-south-1:123456789012:secret:ecr-pullthroughcache/docker-hub-AbCdEf \
  --region ap-south-1
```

*Images are then pulled as ECR/docker-hub/library/nginx:1.27 instead of nginx:1.27. The secret name must start with ecr-pullthroughcache/.*

1. **Inventory:** list every image in the cluster with `kubectl get pods -A -o jsonpath='{..image}'` and find the ones from docker.io.
2. **Own images to ECR:** CI pushes to ECR with immutable tags and records the digest.
3. **Public images through the cache:** change `nginx:1.27` to the ECR `docker-hub/library/nginx:1.27` path.
4. **Permissions:** give the node role read access to ECR, plus permission to create the cached repository and import the upstream image on first pull.
5. **Pin digests:** deployments use tag plus digest so every node runs identical bytes.
6. **Test the spike:** scale a test node group from 5 to 30 nodes and confirm every pod starts.

> 💡 **What changed**
> 
> The images were the same. Only their address changed. At the next sale the cluster went from 12 to 45 nodes, every pod pulled from Mumbai in a few seconds, and Docker Hub saw a handful of requests instead of hundreds.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Docker Hub is one registry among many; any OCI registry works.
- Reality: a tag can be moved, so only a digest guarantees the same image.
- Reality: pushes send only layers the registry does not already have.
- Reality: running a private registry is one container, but production needs TLS and auth.

**❌ Cons**

- Myth: images can only live on Docker Hub.
- Myth: pulling the same tag always gives you the same image.
- Myth: every push uploads the whole image again.
- Myth: a private registry is a big project only large companies can run.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Short names like nginx in production | Silent dependency on Docker Hub and its limits | Use full registry paths you control |
| Deploying the latest tag | Different nodes run different versions | Use version tags plus a digest |
| Mutable tags in a shared registry | Someone overwrites a release tag | Turn on tag immutability |
| Plain HTTP registry on a network | Images can be read or swapped in transit | TLS with a real certificate and auth |
| Long lived passwords in CI | Leaked credentials give push access | Short lived tokens or credential helpers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Registry vs repository vs tag? | Server, image family, and a label for one version |
| What does nginx expand to? | docker.io/library/nginx:latest |
| What happens during docker push? | Only missing layer blobs upload, then the manifest, then the tag points to it |
| Tag vs digest? | Tags can move; a digest is the content hash and never changes |
| How do you avoid Docker Hub rate limits? | Private registry near the cluster, pull through cache, authenticated pulls |
| How does EKS pull from ECR? | Node IAM role, no image pull secret needed |

#### A weak answer and a strong one

> A registry is where we keep images, like Docker Hub. We push and pull from it.

> A registry stores images as layer blobs plus a manifest and serves them over the OCI Distribution API. Short names default to docker.io/library, which once caused rate limit failures for us during a scale out. We moved our images to ECR in the same region, added a pull through cache for public images, made tags immutable and pinned digests in our deployments.

The strong answer explains how a registry works, shows the hidden default and ends with a fix the candidate actually shipped.

---

## 11. Try This Today

All of this runs free on a laptop with Docker or a free tier Ubuntu VM. It takes about 20 minutes.

- **Run a registry:** start `registry:3` with the command above and check `/v2/_catalog` returns an empty list.
- **Push twice:** build any small image, push it, change one line in your app, rebuild and push again. Count how many layers say *Pushed* and how many say *Layer already exists*.
- **Find a digest:** run `docker inspect --format '{{index .RepoDigests 0}}'` on your pushed image and pull it back by digest.
- **Read the defaults:** run `docker pull alpine` and `docker image ls --digests` and spot the registry and tag Docker filled in.

---

## 12. Key Takeaways

- A registry stores images and serves them over an HTTP API; a repository is one image family and a tag is one version.
- Short names expand to docker.io/library/NAME:latest, which can create a hidden dependency on Docker Hub.
- Images move as layer blobs plus a manifest, and only missing layers are uploaded or downloaded.
- Tags can move; digests cannot, so production deployments pin digests.
- A registry close to your cluster, with a pull through cache for public images, protects you from outside rate limits.
- Next up is **Docker Hub**, which looks closely at the default public registry, its official images, accounts and pull limits.
