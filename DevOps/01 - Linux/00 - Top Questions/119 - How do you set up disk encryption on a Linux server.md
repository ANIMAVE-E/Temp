# How do you set up disk encryption on a Linux server

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-set-up-disk-encryption-on-a-linux-server

#### **Interviewer:**

How would you set up disk encryption on a Linux server?

#### **Himanshu:**

LUKS Linux Unified Key Setup is the standard approach for full disk or partition level encryption.

Cryptsetup is the tool used to create and manage a LUKS encrypted volume.

#### **Interviewer:**

Can you walk through the basic setup process?

#### **Himanshu:**

Cryptsetup luksFormat on the target block device initializes it as a LUKS volume and sets the initial passphrase or key.

Cryptsetup luksOpen unlocks it and maps it to a device mapper path which you then format with a normal filesystem and mount like any other partition.

#### **Interviewer:**

What is the practical difference between encrypting the whole disk versus just a specific data partition?

#### **Himanshu:**

Full disk encryption protects everything including the OS itself which matters a lot if the physical disk could be stolen.

But it requires unlocking at boot before the system can even start.

Encrypting just a data partition is simpler operationally since the OS boots normally and only the sensitive volume needs to be unlocked.

#### **Interviewer:**

For a server that needs to boot unattended how would you handle unlocking an encrypted volume without a human typing a passphrase?

#### **Himanshu:**

- A local key file works but means anyone with access to that key file location can unlock the volume
- Fetching the key from a remote secrets manager at boot avoids storing it locally but adds a network dependency
- A hardware security module or TPM backed unlock is the strongest option tying decryption to that specific machine

#### **Interviewer:**

Have you set up encrypted storage for a production server and what tradeoff did you end up making?

#### **Himanshu:**

Yes for a server holding sensitive customer data we encrypted the data partition specifically not the full OS disk.

We used a key fetched from our secrets manager during boot. A deliberate tradeoff favoring security over guaranteed uptime for that volume.
