# NFS

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/nfs

NFS shares a directory across the network so it appears as an ordinary folder on other machines. It is the standard for Unix to Unix file sharing.

---

## 1. Export and Mount

![A server exporting a directory and a client mounting it](../images/nfs/1785571018857-149277599.png)

```bash
# on the server
sudo apt install nfs-kernel-server
echo "/srv/data 192.168.1.0/24(rw,sync,no_subtree_check)" | sudo tee -a /etc/exports
sudo exportfs -ra

# on the client
sudo mount server:/srv/data /mnt/data
```

After that, `/mnt/data` behaves like a local directory. Programs do not know or care that it is remote.

---

## 2. A Real-Life Analogy

A shared drawer in a cabinet everyone can reach.

It sits in one office. From every other office it looks like part of your own furniture, and if that office closes, the drawer is gone from all of them.

---

## 3. Permissions Are by Number

This is the thing that surprises people. NFS passes user and group ids, not names.

If `asha` is uid 1001 on the client and uid 1005 on the server, the files are owned by whoever is 1001 there. Consistent ids across machines are essential, which is why NFS deployments usually come with LDAP.

```bash
# or map everything to one user
"/srv/data *(rw,all_squash,anonuid=1001,anongid=1001)"
```

---

## 4. Making It Permanent

```bash
# in /etc/fstab
server:/srv/data  /mnt/data  nfs  defaults,_netdev  0  0
```

`_netdev` tells the system this mount needs the network. Without it, boot can hang waiting for a server that is not reachable yet.

---

## 5. Hard and Soft Mounts

```bash
server:/data /mnt/data nfs hard,intr 0 0    # retry forever
server:/data /mnt/data nfs soft,timeo=30 0 0  # give up and return an error
```

A hard mount blocks any process touching it while the server is down. Those processes go into state D and cannot even be killed with `-9`.

A soft mount returns an error instead, which can corrupt data for an application that does not check. Hard is the safer default and it is why an NFS outage feels like a total freeze.

---

## 6. Security

Traditional NFS trusts the client entirely. Anyone who can reach the port and claim a uid gets that user's access.

```bash
# restrict by network in /etc/exports
/srv/data 192.168.1.0/24(rw,root_squash)
```

`root_squash` maps remote root to an unprivileged user, which is on by default and should stay on. Never export anything to the internet.

---

## 7. Diagnosing

```bash
showmount -e server           # what the server exports
sudo systemctl status nfs-server
rpcinfo -p server
mount | grep nfs
```

A hung mount usually means the server is unreachable. `umount -f` or `umount -l` is the way out while you fix the network.

---

