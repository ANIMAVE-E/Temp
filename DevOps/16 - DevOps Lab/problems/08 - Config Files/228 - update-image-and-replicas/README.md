# Update the Image Tag and Replicas

**Topic:** Config Files · **Level 2** (Medium) · **Problem #228** · Full Access

Source: https://algorithmxlr8.io/solve-devops/update-image-and-replicas

## Task

Release `1.1.0` of `myapp`. In `~/k8s/deployment.yaml`, change the image tag from `1.0.3` to `1.1.0` and change `replicas: 2` to `replicas: 5`.

## Checks

Your answer passes when all of these are true:

- [ ] Image tag and replicas are updated

## Hints

<details><summary>Hint 1</summary>

`sed -e EXPR1 -e EXPR2` runs several edits in one pass.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `k8s` · mode `755`
📄 `k8s/deployment.yaml` · mode `644` · 190 bytes

## Try it

```bash
./lab.sh start update-image-and-replicas
```
