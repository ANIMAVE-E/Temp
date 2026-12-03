# Object storage

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-object-storage

Dhruv ran the platform team at an edtech company in Noida that sold recorded courses for government exam preparation. Every lecture video uploaded by teachers landed on one 2 TB CephFS persistent volume, mounted ReadWriteMany into 12 pods on OpenShift. It had worked for two years. By November it held 3.1 million files, and things were falling apart.

Listing a single course folder took 40 seconds. The nightly backup of the volume ran for 9 hours and overlapped with the morning traffic. When the volume hit 96% full one Sunday, uploads failed for 2 hours while Dhruv expanded it by hand. Then the CDN team asked for a simple URL for each video so students in Tier 2 cities could stream faster. A shared filesystem had no such thing. Dhruv's lead put it plainly: these are not files the app edits, they are objects it stores and serves. They belong in object storage.

![Map of this topic. A black header node says Object storage and points to a dashed box of six parts. Buckets and objects, files over an HTTP API, in yellow. Using it from a pod, with envFrom, an SDK and the service CA, in yellow. Block, file or object, when each one fits. Who else needs it, the registry, Loki and OADP. ObjectBucketClaim, a bucket like a PVC. And Dhruv's lecture videos, 2 TB off a shared PVC, in grey.](../images/openshift-object-storage/1796024924144-193600545.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Object Storage Is

> 💡 **In one line**
> 
> Object storage keeps data as whole objects inside buckets, each with a key and metadata, and lets applications read and write them over an HTTP API, usually the Amazon S3 API, instead of mounting a disk or a filesystem.

An object is a blob of bytes such as a video, a PDF or a backup archive, plus a key like `lectures/ssc-cgl/0412.mp4` and some metadata such as content type. There are no real folders. The slashes in a key only look like folders. You do not open an object and change byte 500; you upload a whole new version or a new object.

That sounds limiting, and for databases it is. For media, backups, logs and build artifacts it is exactly right. Buckets scale to billions of objects, nobody has to resize anything, many pods and even users outside the cluster can read the same object at once, and every object has an address you can hand to a browser or a CDN.

> If your app writes a file once and reads it many times, it is probably an object, not a file.

---

## 2. Block, File or Object?

OpenShift gives you all three, and each one fits a different job.

|  | Block (RWO PVC) | File (RWX PVC) | Object (bucket) |
|---|---|---|---|
| Example on OpenShift | ODF Ceph RBD, AWS EBS | ODF CephFS, AWS EFS, NFS | ODF Multicloud Object Gateway, Ceph RGW, AWS S3 |
| How the app uses it | Mounted disk, one node | Mounted shared filesystem | HTTP calls with an SDK or CLI |
| Edit part of a file | Yes | Yes | No, replace the whole object |
| Scale | Size you provisioned | Size you provisioned | Grows as you write |
| Reachable from outside the cluster | No | Not usually | Yes, through a route or presigned URL |
| Best for | Databases, queues | Shared config, legacy apps | Media, backups, logs, artifacts |

Dhruv's videos were written once by an upload service and read many times by players and the CDN. That is the textbook case for object storage. The PostgreSQL database holding course metadata stayed on block storage.

---

## 3. Where Object Storage Comes From on OpenShift

OpenShift itself does not ship an object store. You get one from one of these places:

- **OpenShift Data Foundation:** includes the **Multicloud Object Gateway** (MCG, based on NooBaa), an S3 compatible endpoint that can store data on Ceph, on cloud buckets or on PVs. On bare metal and VMware installs, ODF can also run the **Ceph RADOS Gateway** (RGW).
- **Public cloud buckets:** Amazon S3, Azure Blob Storage or Google Cloud Storage, reached directly from pods. On ROSA and other AWS clusters, pods can get short lived credentials through AWS STS and a service account role instead of static keys.
- **Third party stores:** S3 compatible systems such as MinIO or storage arrays from vendors that expose an S3 API.

Dhruv's cluster ran on VMware in a Noida data centre with ODF already installed for block and file volumes, so MCG was the obvious choice. You can see which bucket classes exist:

```bash
oc get storageclass | grep -E 'noobaa|rgw'
```

```plaintext
openshift-storage.noobaa.io    openshift-storage.noobaa.io/obc               Delete          Immediate           false                  187d
ocs-storagecluster-ceph-rgw    openshift-storage.ceph.rook.io/bucket         Delete          Immediate           false                  187d
```

---

## 4. ObjectBucketClaim: a Bucket Like a PVC

Developers should not have to raise a ticket for a bucket. ODF supports the **ObjectBucketClaim** (OBC) API, which works like a PVC: you ask for a bucket in your namespace and a provisioner creates it.

```yaml
apiVersion: objectbucket.io/v1alpha1
kind: ObjectBucketClaim
metadata:
  name: lecture-media
  namespace: edu-prod
spec:
  generateBucketName: lecture-media
  storageClassName: openshift-storage.noobaa.io
```

*A bucket request in the edu-prod namespace. generateBucketName adds a random suffix so the name is unique across the cluster.*

![What happens after an ObjectBucketClaim, top to bottom. The ObjectBucketClaim lecture-media in edu-prod, in yellow, goes to the bucket provisioner, MCG or Ceph RGW. The provisioner creates three things: an ObjectBucket, cluster scoped like a PV, a new bucket named lecture-media with a random suffix, and a ConfigMap and Secret with the same name as the claim, in yellow. The ConfigMap and Secret feed a pod with envFrom, which gets BUCKET_HOST and the AWS keys, shown in black.](../images/openshift-object-storage/1796024925443-484224681.png)

*One small YAML file gives you a bucket, its address and its keys, all inside your namespace.*

```bash
oc apply -f lecture-media-obc.yaml
oc -n edu-prod get obc lecture-media
oc -n edu-prod get configmap lecture-media -o jsonpath='{.data}'
```

```plaintext
objectbucketclaim.objectbucket.io/lecture-media created
NAME            STORAGE-CLASS                 PHASE   AGE
lecture-media   openshift-storage.noobaa.io   Bound   11s
{"BUCKET_HOST":"s3.openshift-storage.svc","BUCKET_NAME":"lecture-media-8f3c2e1a-6b7d-4c59-a0e4-2d91f5b7c813","BUCKET_PORT":"443","BUCKET_REGION":"","BUCKET_SUBREGION":""}
```

The Secret with the same name holds `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`. These keys only work on this bucket, so a leak is contained. Deleting the OBC deletes the bucket and everything in it when the class reclaim policy is `Delete`, so treat the claim like you would a production PVC.

---

## 5. Using the Bucket From a Pod

Because the ConfigMap and Secret share the claim's name, wiring them in takes two lines of `envFrom`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: upload-service
  namespace: edu-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: upload-service
  template:
    metadata:
      labels:
        app: upload-service
    spec:
      containers:
        - name: upload-service
          image: image-registry.openshift-image-registry.svc:5000/edu-prod/upload-service:3.2.0
          envFrom:
            - configMapRef:
                name: lecture-media
            - secretRef:
                name: lecture-media
          env:
            - name: PUBLIC_S3_URL
              value: https://s3-openshift-storage.apps.prod.example.in
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*Upload service with bucket settings and keys injected as environment variables. PUBLIC_S3_URL is the external route for presigned links.*

The app talks to the bucket with any S3 SDK. Two details trip people up on OpenShift. The internal endpoint `s3.openshift-storage.svc` uses a certificate from the OpenShift service CA, which every pod can find in its service account folder. And a presigned URL must be signed for the host the student's browser will call, which is the external route, not the internal service.

```python
import os

import boto3

CA = "/var/run/secrets/kubernetes.io/serviceaccount/service-ca.crt"
BUCKET = os.environ["BUCKET_NAME"]
INTERNAL = f"https://{os.environ['BUCKET_HOST']}:{os.environ['BUCKET_PORT']}"


def client(endpoint, verify):
    return boto3.client(
        "s3",
        endpoint_url=endpoint,
        aws_access_key_id=os.environ["AWS_ACCESS_KEY_ID"],
        aws_secret_access_key=os.environ["AWS_SECRET_ACCESS_KEY"],
        region_name="us-east-1",
        verify=verify,
    )


internal = client(INTERNAL, CA)
public = client(os.environ["PUBLIC_S3_URL"], True)


def save_lecture(path, course, lecture_id):
    key = f"lectures/{course}/{lecture_id}.mp4"
    internal.upload_file(path, BUCKET, key, ExtraArgs={"ContentType": "video/mp4"})
    return key


def watch_link(key, minutes=15):
    return public.generate_presigned_url(
        "get_object",
        Params={"Bucket": BUCKET, "Key": key},
        ExpiresIn=minutes * 60,
    )
```

*Upload with the internal endpoint and sign viewing links with the public route. The region value is a placeholder MCG ignores, but SigV4 signing needs one.*

![Request flow in two rows. First row: the upload service does a boto3 PUT, which goes to the S3 endpoint, the internal service, in yellow, which reaches the MCG gateway that checks keys and bucket. Second row: MCG writes to the backing store, which can be Ceph RGW, S3 or Azure Blob, and the student streams the video through a presigned URL, shown in black.](../images/openshift-object-storage/1796024926382-480855607.png)

*The app only ever sees an S3 endpoint. Where the bytes finally live is the gateway's job.*

> **Note**
> 
> A presigned URL is a bearer token. Anyone with the link can download the object until it expires, so keep expiry short, 15 minutes in Dhruv's case, and never log full URLs.

---

## 6. Who Else on the Cluster Needs Object Storage

Even if your apps never touch a bucket, the platform probably does.

| Component | What it stores | Why object storage |
|---|---|---|
| Internal image registry | Container image layers | On AWS, Azure and GCP installs it defaults to a cloud bucket |
| LokiStack (Logging) | Log chunks and indexes | Loki requires an object store, it cannot use only a PVC |
| OADP | Backups of namespaces and volume data | Backups must live outside the cluster they protect |
| Thanos in user monitoring setups | Long term metrics blocks | Months of metrics would not fit on local disks |
| CI pipelines | Build artifacts and caches | Many runners read the same artifact |

---

## 7. Dhruv's Migration, Step by Step

1. **Create the bucket:** apply the OBC and confirm it is `Bound`.
2. **Copy the old files:** run a one off Job that mounts the CephFS PVC read only and runs the sync script below.
3. **Dual write:** for one week the upload service writes to both the PVC and the bucket.
4. **Switch reads:** the player and CDN use presigned URLs; the PVC mount is removed from the read pods.
5. **Verify:** compare object counts and spot check checksums of 500 random videos.
6. **Retire the PVC:** keep it for 30 days, then delete it and its nightly backup job.

```bash
#!/usr/bin/env bash
set -euo pipefail

src="/data/lectures"
endpoint="https://${BUCKET_HOST}:${BUCKET_PORT}"
ca="/var/run/secrets/kubernetes.io/serviceaccount/service-ca.crt"

aws s3 sync "$src" "s3://${BUCKET_NAME}/lectures" \
  --endpoint-url "$endpoint" \
  --ca-bundle "$ca" \
  --only-show-errors

count=$(aws s3 ls "s3://${BUCKET_NAME}/lectures/" --recursive \
  --endpoint-url "$endpoint" --ca-bundle "$ca" | wc -l)
echo "objects in bucket: ${count}"
```

*Job script that copies lecture files into the bucket and counts the result. The image needs the AWS CLI; the bucket variables come from envFrom.*

```plaintext
objects in bucket: 3104872
```

> 💡 **What changed**
> 
> Uploads no longer depended on someone resizing a volume at midnight. Listing a course became a single prefix query that returns in under a second, the 9 hour volume backup was gone, and the CDN pulled videos through short lived links. The data was the same; it was finally stored in the shape the app used it.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift has no built in object store; it comes from ODF, a cloud provider or a third party.
- Reality: folders in a bucket are just key prefixes, and listing by prefix is fast.
- Reality: object storage is the wrong home for databases that update small blocks in place.
- Reality: OBC keys are scoped to one bucket and should be handled like any other Secret.

**❌ Cons**

- Myth: every OpenShift cluster has S3 storage out of the box.
- Myth: a bucket has a real directory tree like a filesystem.
- Myth: object storage is just a cheaper disk you can run anything on.
- Myth: bucket keys from an OBC are safe to paste into a ConfigMap.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting a bucket as a filesystem with FUSE tools | Slow, partial writes and odd locking bugs | Use the S3 API through an SDK |
| Presigning with the internal service host | Browser cannot reach s3.openshift-storage.svc | Sign with the external route endpoint |
| Setting verify to False to fix TLS errors | Traffic can be intercepted without warning | Trust the service CA file in the pod |
| Deleting the OBC to clean up a namespace | The bucket and all objects can be deleted | Check the reclaim policy and back up first |
| Long lived presigned URLs | Links get shared and abused | Keep expiry in minutes, not days |
| Storing millions of tiny objects | Request overhead dominates cost and time | Batch small records into larger objects |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Block vs file vs object storage? | Access method, edit in place, scaling, typical workloads for each |
| How do apps on OpenShift get a bucket? | ObjectBucketClaim with an ODF class, ConfigMap and Secret, envFrom |
| What is MCG? | ODF's S3 compatible gateway over backing stores like Ceph, cloud buckets or PVs |
| How do you give users temporary access to an object? | Presigned URL with short expiry, signed for the reachable endpoint |
| Which platform parts need object storage? | Image registry on clouds, LokiStack, OADP backups, long term metrics |

#### A weak answer and a strong one

> Object storage is like S3, you put files in buckets and it is cheap.

> Object storage stores whole objects with keys and metadata in buckets and is accessed over the S3 API, so it fits write once data like media and backups, not databases. On OpenShift with ODF I create an ObjectBucketClaim; the provisioner returns a ConfigMap with the endpoint and a Secret with bucket scoped keys, and the pod loads both with envFrom. I moved 2 TB of videos off a shared CephFS volume this way and served them with 15 minute presigned URLs.

The strong answer explains when object storage fits, shows the actual OpenShift mechanism and ends with numbers from real work.

---

## 11. Try This Today

You can practise the S3 workflow for free on your laptop with MinIO, an open source S3 compatible server. Any other S3 compatible server works the same way.

- **Run MinIO:** `podman run -d -p 9000:9000 -p 9001:9001 quay.io/minio/minio server /data --console-address :9001`; the default login is `minioadmin` for both user and password.
- **Make a bucket:** set the AWS access key and secret to `minioadmin`, then run `aws s3 mb s3://lectures --endpoint-url http://localhost:9000`.
- **Use the CLI:** upload a small video or any file with `aws s3 cp` and list it with `aws s3 ls`, both with the same `--endpoint-url`.
- **Presign:** run `aws s3 presign s3://lectures/test.mp4 --expires-in 300 --endpoint-url http://localhost:9000` and open the link in a browser.

If you have access to an ODF cluster, write the OBC from section 4 and inspect the ConfigMap and Secret it creates.

---

## 12. Key Takeaways

- Object storage keeps whole objects in buckets and is used over the S3 API, not mounted.
- It fits write once, read many data such as media, backups, logs and artifacts.
- On OpenShift with ODF, an ObjectBucketClaim gives you a bucket plus a ConfigMap and Secret with the same name.
- Trust the service CA for the internal endpoint and sign presigned URLs for the external route.
- The image registry, LokiStack and OADP all depend on object storage.
- Next up is **Ephemeral storage**, which covers the scratch disk a pod uses on its node and how to stop it filling the node.
