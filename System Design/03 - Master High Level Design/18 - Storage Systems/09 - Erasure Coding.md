# Erasure Coding

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/erasure-coding

A cloud storage company in Mangaluru stores 10 PB of customer files. To survive disk and server failures it keeps three full copies of everything on different servers. That means buying and running 30 PB of disks to hold 10 PB of customer data.

Most of the data is cold. Old backups and archived videos are written once and rarely read. Yet each byte costs three times its size in disks and power and rack space. Every year the hardware budget grows faster than revenue.

The company needed the same safety against failures with far less than three copies.

![A 10 MB video passes through a Reed Solomon 10 plus 4 encoder that produces 10 data chunks and 4 parity chunks stored on 14 different servers where any 10 chunks rebuild the file](../images/erasure-coding/overview.png)

*Erasure coding splits data into data and parity chunks*

This topic explains **erasure coding**. You will learn the simple XOR idea behind it and how Reed Solomon codes generalise it. You will also learn the real costs such as repair traffic and small file overhead and how large systems mix replication and erasure coding.

---

## 1. What Is Erasure Coding?

Erasure coding splits data into **k data chunks** and computes **m parity chunks** from them. The k + m chunks are stored on different disks or servers. Any k of them are enough to rebuild the original data. So the system survives the loss of any m chunks.

A common choice is 10 data chunks and 4 parity chunks written as RS 10 plus 4 or 10 of 14. It stores 1.4 times the original size and survives any 4 failures. Three way replication stores 3 times the size and survives only 2.

> 💡 **Think of a Class Attendance Total**
> 
> A teacher writes the number of students present in each of five sections on separate slips. On one extra slip she writes the total for all five.
> 
> If one slip is lost she can work out the missing number by subtracting the other four from the total. She did not need a full photocopy of every slip. One extra slip protected all five.
> 
> **Parity is that total slip. A little extra information lets you rebuild whatever piece goes missing.**

---

## 2. Why Not Just Replicate?

Replication is simple and fast. It is also expensive. Erasure coding gives equal or better protection for much less storage.

| Scheme | Storage Used | Failures Survived | Extra Storage |
|---|---|---|---|
| Two copies | 2 times | 1 | 100% |
| Three copies | 3 times | 2 | 200% |
| RS 6 plus 3 | 1.5 times | 3 | 50% |
| RS 10 plus 4 | 1.4 times | 4 | 40% |
| RS 17 plus 3 | About 1.18 times | 3 | About 18% |

For 10 PB three copies need 30 PB of disk while the 10 plus 4 code needs 14 PB. The saving pays for a lot of engineering. That is why almost every large storage system uses erasure coding for at least some of its data.

---

## 3. The XOR Idea

The simplest erasure code uses XOR. XOR compares two bits and returns 1 when they differ and 0 when they match. It has a useful property. If P is A XOR B then A is P XOR B and B is P XOR A.

![Disk 1 holds A as 0101 and disk 2 holds B as 0011 and disk 3 holds their XOR P as 0110 and when disk 1 fails A is rebuilt as P XOR B which gives 0101](../images/erasure-coding/xor.png)

*XOR parity rebuilds any one lost piece*

1. Store A on disk 1 and B on disk 2.
2. Compute P as A XOR B and store it on disk 3.
3. If disk 1 fails compute P XOR B to get A back.
4. If disk 2 fails compute P XOR A to get B back.

This is k equal to 2 and m equal to 1. It is the idea behind RAID 5 which stores one parity block per stripe and survives one disk failure. One parity chunk can only cover one failure. Surviving more needs a stronger code.

---

## 4. Reed Solomon Codes

**Reed Solomon** codes extend the idea to any number of parity chunks. They were invented in 1960 and also protect CDs and QR codes and deep space signals.

The intuition uses a simple fact from school maths. Two points fix a straight line. Three points fix a curve of degree two. In general k points fix a polynomial of degree k minus 1. Reed Solomon treats the k data chunks as values of such a polynomial and computes m more points on the same curve as parity. Any k of the k + m points are enough to find the curve again and so recover every original value.

Real implementations do this arithmetic in a finite field such as GF 2 to the power 8 where every value is a byte and adding is XOR. Libraries such as Intel ISA-L use CPU vector instructions to encode and decode at several GB per second per core.

### 4.1 Systematic Codes

Storage systems use **systematic** codes. The first k chunks are the original data unchanged and only the m parity chunks are computed. Normal reads fetch the data chunks directly with no decoding. Decoding is needed only when a data chunk is missing.

---

## 5. How Writes and Reads Work

Reads and writes follow a fixed pattern in every erasure coded store.

### 5.1 Writing

1. Split the object into k chunks of equal size padding the last one if needed.
2. Compute m parity chunks with the code.
3. Write each of the k + m chunks to a different disk on a different server.
4. Record in metadata which server holds which chunk.

### 5.2 Reading

- **Normal read:** fetch the k data chunks in parallel and join them. No maths needed.
- **Degraded read:** if a data chunk is unavailable fetch any k chunks including parity and decode the missing piece on the fly.
- **Fast tail reads:** some systems request k + 1 chunks and use the first k that arrive so one slow server does not slow the read.

---

## 6. The Costs

Erasure coding saves storage but charges in other ways.

### 6.1 Repair Traffic

![With replication a lost 1 TB copy is rebuilt by copying 1 TB from one replica while with erasure coding a lost 1 TB fragment needs 1 TB read from each of 10 other fragments so 10 TB is read to rebuild 1 TB](../images/erasure-coding/repair.png)

*Rebuilding an erasure coded fragment reads k times more data*

When a disk dies its chunks must be rebuilt elsewhere. With replication you copy each lost chunk from one surviving replica. With 10 data chunks per stripe you must read 10 chunks to rebuild a single one. Repair moves about 10 times more data across the network. In a big cluster many disks fail every day so repair traffic is a real cost.

### 6.2 Locally Repairable Codes

Microsoft Azure Storage published a fix in 2012 called Local Reconstruction Codes. It splits 12 data chunks into two groups of 6 and adds one local parity per group plus 2 global parities. A single lost chunk is rebuilt from its group of 6 instead of reading 12. Storage stays at about 1.33 times. Facebook built a similar scheme for HDFS.

### 6.3 Small Objects and Updates

- **Small files:** a 4 KB file split into 10 chunks gives tiny fragments with high per fragment overhead. Systems group small objects into larger stripes or simply replicate them.
- **Updates:** changing one byte means recomputing parity which needs reading the other chunks. Erasure coding suits data that is written once and rarely changed.
- **Write latency:** a write must reach k + m servers and the slowest of them sets the pace.
- **CPU:** encoding and decoding cost CPU though modern libraries make it small next to disk and network.

---

## 7. Placing the Chunks

Chunks must sit in different failure domains or the maths does not help. Four chunks on one server die together when that server dies.

- **Different disks and servers** at minimum.
- **Different racks** so a rack power or switch failure costs at most a few chunks.
- **Different availability zones** for the strongest protection. With RS 6 plus 3 spread as 3 chunks in each of 3 zones losing a whole zone loses only 3 chunks which the code can tolerate.

Placement across zones raises network cost for every read and repair. Many systems erasure code within one zone and replicate across zones or use a geo level code on top as Facebook did with its f4 store.

---

## 8. Hot Data Replicated and Cold Data Coded

Most large systems use both techniques at different stages of a file's life.

1. New uploads are replicated three times. Writes are fast and the data is often read and sometimes changed.
2. After the data cools down such as a week or a month a background job erasure codes it.
3. Once the coded copy is verified the extra replicas are deleted.

Facebook described this in 2014 with its f4 system for warm photos and videos. Hot data stayed in the replicated Haystack store with an effective replication factor of 3.6. Warm data moved to f4 with Reed Solomon inside a cell and XOR across regions for an effective factor of 2.1. The saving across exabytes of media was enormous.

---

## 9. Where It Is Used

Erasure coding runs inside many systems you may already use.

| System | How It Uses Erasure Coding |
|---|---|
| RAID 5 and RAID 6 | One or two parity blocks per stripe across disks in one server |
| HDFS 3 | Erasure coding policies with 6 data and 3 parity chunks as the default |
| Ceph | Erasure coded pools alongside replicated pools |
| MinIO | Erasure coding by default with configurable parity per object |
| Backblaze Vaults | Each file spread over 20 drives as 17 data and 3 parity shards |
| Azure Storage | Local Reconstruction Codes |
| Large cloud object stores | Erasure coding across many servers to reach very high durability |

---

## 10. Durability in Numbers

Fewer copies can still mean safer data. A rough calculation shows why.

Assume each disk has a 1% chance of failing during the time it takes to repair a failure. With three copies data is lost only if all three copies fail. The chance is 0.01 × 0.01 × 0.01 which is one in a million.

With the 10 plus 4 code data is lost only if at least 5 of the 14 chunks fail. There are 2,002 ways to pick 5 chunks out of 14. Each way has a chance of 0.01 to the power 5. The total is about 2,002 × 0.0000000001 which is roughly two in ten million. That is about five times less likely than with three copies while using less than half the disk.

Real calculations also account for correlated failures and repair speed. The lesson stays the same. Spreading parity across many independent disks and repairing quickly gives very high durability.

### 10.1 Scrubbing

Disks can silently corrupt data over time which is called bit rot. Storage systems run background scrubbing jobs that read every chunk and check its checksum. A bad chunk is rebuilt from the others before a real failure makes it matter.

---

## 11. Choosing Between Them

Neither technique wins everywhere.

| Factor | Replication | Erasure Coding |
|---|---|---|
| Storage overhead | High at 2 or 3 times | Low at about 1.2 to 1.5 times |
| Read latency | Lowest and any replica can serve | Low for normal reads and higher for degraded reads |
| Write latency | Low | Higher because more servers are involved |
| Repair cost | Copy one chunk | Read k chunks |
| Small files | Fine | Wasteful unless packed |
| Updates in place | Easy | Expensive |
| Best for | Hot and small and changing data | Large and cold and write once data |

---

## 12. A Worked Example

The Mangaluru company stores 10 PB of data. About 8 PB is cold and 2 PB is hot. Disks are 16 TB each and about 500 servers share the load.

> 💡 **Dry Run**
> 
> - **All replicated before:** 10 PB × 3 = 30 PB of raw disk which is about 1,900 disks of 16 TB.
> - **Hot data stays replicated:** 2 PB × 3 = 6 PB.
> - **Cold data coded as 10 plus 4:** 8 PB × 1.4 = 11.2 PB.
> - **New total:** 6 + 11.2 = 17.2 PB of raw disk. That saves 12.8 PB or about 800 disks.
> - **Protection:** cold data now survives any 4 lost chunks instead of 2 lost copies.
> - **Repair after one 16 TB disk fails:** rebuilding its coded chunks reads about 160 TB spread across hundreds of servers. Spread across 500 servers that is about 320 GB each which finishes in under an hour on a 10 Gbps network.
> - **Placement:** each stripe of 14 chunks goes to 14 different servers in at least 7 different racks.

| Measure | Three Copies of Everything | Replicated Hot and Coded Cold |
|---|---|---|
| Raw disk needed | 30 PB | 17.2 PB |
| Failures survived for cold data | 2 | 4 |
| Data read to repair one 16 TB disk of cold data | 16 TB | About 160 TB spread out |
| Read path for cold data | Any replica | 10 data chunks in parallel |

---

## 13. Common Mistakes

Erasure coding fails quietly when the details are wrong.

- **Putting several chunks of one stripe on the same server or rack:** one failure takes out more chunks than the code can tolerate.
- **Erasure coding tiny files:** overhead and request counts explode.
- **Coding data that changes often:** every update rewrites parity.
- **Ignoring repair traffic:** rebuilds saturate the network and slow user traffic.
- **Very wide stripes without thought:** RS 50 plus 4 saves storage but every read and repair touches 50 servers.
- **Slow repair:** durability depends on rebuilding faster than further failures arrive.

---

## 14. Questions Interviewers Ask

Erasure coding comes up in designs for object storage and backup systems and large file stores. These answers cover the usual follow ups.

- **What is erasure coding?** Splitting data into k data chunks plus m parity chunks so any k chunks rebuild the data.
- **Why use it instead of replication?** Similar or better fault tolerance at far less storage such as 1.4 times instead of 3 times.
- **What is the main downside?** Repair reads k chunks to rebuild one so network traffic is much higher. Small files and updates are also costly.
- **How does XOR parity work?** P is A XOR B so any one of A and B and P can be rebuilt from the other two.
- **Where would you place chunks?** On different servers and racks and ideally zones so one failure loses at most m chunks.
- **When would you still replicate?** For hot or small or frequently updated data where latency and simplicity matter more than storage.

> **Golden Rule**
> 
> Replicate data while it is hot and small and changing. Erasure code it once it is large and cold so you keep strong protection while paying for far fewer disks.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Erasure coding | k data chunks plus m parity chunks |
| Recovery | Any k of k + m chunks rebuild the data |
| Ten plus four | 1.4 times storage and survives 4 failures |
| Three copies | 3 times storage and survives 2 failures |
| XOR | P is A XOR B so one lost piece can be rebuilt |
| Reed Solomon | Polynomial points over a finite field |
| Systematic | Data chunks stored as they are so normal reads need no decoding |
| Repair cost | Read k chunks to rebuild one |
| LRC | Local groups cut repair reads |
| Placement | Spread chunks across servers and racks and zones |
| Best use | Large cold write once data |
