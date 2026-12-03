# System Design Scenarios

Source: https://algorithmxlr8.io/system-design-scenario

## HLD scenarios

### Security

- [What if authentication service goes down?](HLD/01%20-%20Security/01%20-%20What%20if%20authentication%20service%20goes%20down-.md)
- [What if secrets/API keys leak?](HLD/01%20-%20Security/02%20-%20What%20if%20secrets-API%20keys%20leak-.md)
- [What if malicious traffic/DDoS attack comes?](HLD/01%20-%20Security/03%20-%20What%20if%20malicious%20traffic-DDoS%20attack%20comes-.md)
- [What if you must rate limit a public API?](HLD/01%20-%20Security/04%20-%20What%20if%20you%20must%20rate%20limit%20a%20public%20API-.md)
### Storage

- [What if distributed lock never releases?](HLD/02%20-%20Storage/01%20-%20What%20if%20distributed%20lock%20never%20releases-.md)
- [What if two services update same data simultaneously?](HLD/02%20-%20Storage/02%20-%20What%20if%20two%20services%20update%20same%20data%20simultaneously-.md)
- [What if split-brain problem occurs?](HLD/02%20-%20Storage/03%20-%20What%20if%20split-brain%20problem%20occurs-.md)
- [What if schema migration fails midway?](HLD/02%20-%20Storage/04%20-%20What%20if%20schema%20migration%20fails%20midway-.md)
- [What if database connection pool exhausts?](HLD/02%20-%20Storage/05%20-%20What%20if%20database%20connection%20pool%20exhausts-.md)
- [What if one shard grows much larger than others?](HLD/02%20-%20Storage/06%20-%20What%20if%20one%20shard%20grows%20much%20larger%20than%20others-.md)
- [What if DB replication lag increases?](HLD/02%20-%20Storage/07%20-%20What%20if%20DB%20replication%20lag%20increases-.md)
- [What if Redis crashes?](HLD/02%20-%20Storage/08%20-%20What%20if%20Redis%20crashes-.md)
- [What if your primary DB is overloaded?](HLD/02%20-%20Storage/09%20-%20What%20if%20your%20primary%20DB%20is%20overloaded-.md)
- [What if cache becomes inconsistent with DB?](HLD/02%20-%20Storage/10%20-%20What%20if%20cache%20becomes%20inconsistent%20with%20DB-.md)
- [What if users see stale data?](HLD/02%20-%20Storage/11%20-%20What%20if%20users%20see%20stale%20data-.md)
- [What if leader election fails?](HLD/02%20-%20Storage/12%20-%20What%20if%20leader%20election%20fails-.md)
- [What if hot partition issue happens?](HLD/02%20-%20Storage/13%20-%20What%20if%20hot%20partition%20issue%20happens-.md)
- [What if you must store and serve very large files?](HLD/02%20-%20Storage/14%20-%20What%20if%20you%20must%20store%20and%20serve%20very%20large%20files-.md)
- [What if you must count likes or views at massive scale?](HLD/02%20-%20Storage/15%20-%20What%20if%20you%20must%20count%20likes%20or%20views%20at%20massive%20scale-.md)
- [What if search must scale to billions of records?](HLD/02%20-%20Storage/16%20-%20What%20if%20search%20must%20scale%20to%20billions%20of%20records-.md)
- [What if you need globally unique IDs at scale?](HLD/02%20-%20Storage/17%20-%20What%20if%20you%20need%20globally%20unique%20IDs%20at%20scale-.md)
### Scalability

- [What if network partition happens?](HLD/03%20-%20Scalability/01%20-%20What%20if%20network%20partition%20happens-.md)
- [What if deployment breaks production?](HLD/03%20-%20Scalability/02%20-%20What%20if%20deployment%20breaks%20production-.md)
- [What if Kubernetes node crashes?](HLD/03%20-%20Scalability/03%20-%20What%20if%20Kubernetes%20node%20crashes-.md)
- [What if autoscaling doesn't scale fast enough?](HLD/03%20-%20Scalability/04%20-%20What%20if%20autoscaling%20doesn't%20scale%20fast%20enough-.md)
- [What if 10M requests hit your service suddenly?](HLD/03%20-%20Scalability/05%20-%20What%20if%2010M%20requests%20hit%20your%20service%20suddenly-.md)
- [What if system must scale from 1M to 1B users?](HLD/03%20-%20Scalability/06%20-%20What%20if%20system%20must%20scale%20from%201M%20to%201B%20users-.md)
- [What if AI inference latency increases?](HLD/03%20-%20Scalability/07%20-%20What%20if%20AI%20inference%20latency%20increases-.md)
- [What if one microservice becomes slow?](HLD/03%20-%20Scalability/08%20-%20What%20if%20one%20microservice%20becomes%20slow-.md)
- [What if traffic spikes 100x during sale/event?](HLD/03%20-%20Scalability/09%20-%20What%20if%20traffic%20spikes%20100x%20during%20sale-event-.md)
- [What if CDN fails globally?](HLD/03%20-%20Scalability/10%20-%20What%20if%20CDN%20fails%20globally-.md)
- [What if load balancer becomes bottleneck?](HLD/03%20-%20Scalability/11%20-%20What%20if%20load%20balancer%20becomes%20bottleneck-.md)
- [What if retry mechanism causes cascading failures?](HLD/03%20-%20Scalability/12%20-%20What%20if%20retry%20mechanism%20causes%20cascading%20failures-.md)
- [What if thundering herd problem happens?](HLD/03%20-%20Scalability/13%20-%20What%20if%20thundering%20herd%20problem%20happens-.md)
- [What if users are spread across the globe?](HLD/03%20-%20Scalability/14%20-%20What%20if%20users%20are%20spread%20across%20the%20globe-.md)
### Reliability

- [What if data corruption happens silently?](HLD/04%20-%20Reliability/01%20-%20What%20if%20data%20corruption%20happens%20silently-.md)
- [What if backups are corrupted?](HLD/04%20-%20Reliability/02%20-%20What%20if%20backups%20are%20corrupted-.md)
- [What if disaster recovery also fails?](HLD/04%20-%20Reliability/03%20-%20What%20if%20disaster%20recovery%20also%20fails-.md)
- [What if cloud provider region becomes unavailable?](HLD/04%20-%20Reliability/04%20-%20What%20if%20cloud%20provider%20region%20becomes%20unavailable-.md)
- [What if your database suddenly gets deleted?](HLD/04%20-%20Reliability/05%20-%20What%20if%20your%20database%20suddenly%20gets%20deleted-.md)
- [What if one region completely fails?](HLD/04%20-%20Reliability/06%20-%20What%20if%20one%20region%20completely%20fails-.md)
- [What if you must choose between consistency and availability?](HLD/04%20-%20Reliability/07%20-%20What%20if%20you%20must%20choose%20between%20consistency%20and%20availability-.md)
### Real-time

- [What if realtime analytics becomes delayed?](HLD/05%20-%20Real-time/01%20-%20What%20if%20realtime%20analytics%20becomes%20delayed-.md)
- [What if millions join livestream at same time?](HLD/05%20-%20Real-time/02%20-%20What%20if%20millions%20join%20livestream%20at%20same%20time-.md)
- [What if millions of websocket connections drop together?](HLD/05%20-%20Real-time/03%20-%20What%20if%20millions%20of%20websocket%20connections%20drop%20together-.md)
- [What if a celebrity post triggers a fanout storm?](HLD/05%20-%20Real-time/04%20-%20What%20if%20a%20celebrity%20post%20triggers%20a%20fanout%20storm-.md)
### Messaging

- [What if Kafka goes down?](HLD/06%20-%20Messaging/01%20-%20What%20if%20Kafka%20goes%20down-.md)
- [What if queue backlog increases continuously?](HLD/06%20-%20Messaging/02%20-%20What%20if%20queue%20backlog%20increases%20continuously-.md)
- [What if notification service sends duplicates?](HLD/06%20-%20Messaging/03%20-%20What%20if%20notification%20service%20sends%20duplicates-.md)
### API

- [What if duplicate payments happen?](HLD/07%20-%20API/01%20-%20What%20if%20duplicate%20payments%20happen-.md)
- [What if one API starts timing out?](HLD/07%20-%20API/02%20-%20What%20if%20one%20API%20starts%20timing%20out-.md)
- [What if you must change an API without breaking clients?](HLD/07%20-%20API/03%20-%20What%20if%20you%20must%20change%20an%20API%20without%20breaking%20clients-.md)
- [What if you must paginate a huge dataset?](HLD/07%20-%20API/04%20-%20What%20if%20you%20must%20paginate%20a%20huge%20dataset-.md)

## LLD scenarios

### Concurrency

- [What if concurrent writes overwrite each other?](LLD/01%20-%20Concurrency/01%20-%20What%20if%20concurrent%20writes%20overwrite%20each%20other-.md)
- [What if API latency spikes under concurrency?](LLD/01%20-%20Concurrency/02%20-%20What%20if%20API%20latency%20spikes%20under%20concurrency-.md)
- [What if thread starvation happens?](LLD/01%20-%20Concurrency/03%20-%20What%20if%20thread%20starvation%20happens-.md)
- [What if one request blocks entire thread pool?](LLD/01%20-%20Concurrency/04%20-%20What%20if%20one%20request%20blocks%20entire%20thread%20pool-.md)
- [What if two threads update the same object simultaneously?](LLD/01%20-%20Concurrency/05%20-%20What%20if%20two%20threads%20update%20the%20same%20object%20simultaneously-.md)
- [What if optimistic locking fails repeatedly?](LLD/01%20-%20Concurrency/06%20-%20What%20if%20optimistic%20locking%20fails%20repeatedly-.md)
- [What if pessimistic locking reduces throughput heavily?](LLD/01%20-%20Concurrency/07%20-%20What%20if%20pessimistic%20locking%20reduces%20throughput%20heavily-.md)
- [What if multiple users book the same seat at the same time?](LLD/01%20-%20Concurrency/08%20-%20What%20if%20multiple%20users%20book%20the%20same%20seat%20at%20the%20same%20time-.md)
- [What if deadlock occurs between threads/services?](LLD/01%20-%20Concurrency/09%20-%20What%20if%20deadlock%20occurs%20between%20threads-services-.md)
- [What if distributed lock is never released?](LLD/01%20-%20Concurrency/10%20-%20What%20if%20distributed%20lock%20is%20never%20released-.md)
- [What if you must design a rate limiter?](LLD/01%20-%20Concurrency/11%20-%20What%20if%20you%20must%20design%20a%20rate%20limiter-.md)
- [What if a singleton must be thread safe?](LLD/01%20-%20Concurrency/12%20-%20What%20if%20a%20singleton%20must%20be%20thread%20safe-.md)
- [What if producers and consumers share a bounded buffer?](LLD/01%20-%20Concurrency/13%20-%20What%20if%20producers%20and%20consumers%20share%20a%20bounded%20buffer-.md)
- [What if a counter is incremented by many threads?](LLD/01%20-%20Concurrency/14%20-%20What%20if%20a%20counter%20is%20incremented%20by%20many%20threads-.md)
### Resilience

- [What if rate limiter itself becomes bottleneck?](LLD/02%20-%20Resilience/01%20-%20What%20if%20rate%20limiter%20itself%20becomes%20bottleneck-.md)
- [What if DB connection pool exhausts?](LLD/02%20-%20Resilience/02%20-%20What%20if%20DB%20connection%20pool%20exhausts-.md)
- [What if async tasks fail silently?](LLD/02%20-%20Resilience/03%20-%20What%20if%20async%20tasks%20fail%20silently-.md)
- [What if one service causes cascading failures across system?](LLD/02%20-%20Resilience/04%20-%20What%20if%20one%20service%20causes%20cascading%20failures%20across%20system-.md)
- [What if one API dependency becomes slow?](LLD/02%20-%20Resilience/05%20-%20What%20if%20one%20API%20dependency%20becomes%20slow-.md)
- [What if one service retries infinitely and floods another service?](LLD/02%20-%20Resilience/06%20-%20What%20if%20one%20service%20retries%20infinitely%20and%20floods%20another%20service-.md)
- [What if third-party service fails randomly?](LLD/02%20-%20Resilience/07%20-%20What%20if%20third-party%20service%20fails%20randomly-.md)
### Transactions

- [What if retry causes duplicate payment/order?](LLD/03%20-%20Transactions/01%20-%20What%20if%20retry%20causes%20duplicate%20payment-order-.md)
- [What if transaction partially succeeds?](LLD/03%20-%20Transactions/02%20-%20What%20if%20transaction%20partially%20succeeds-.md)
- [What if saga transaction fails midway?](LLD/03%20-%20Transactions/03%20-%20What%20if%20saga%20transaction%20fails%20midway-.md)
- [What if compensation transaction also fails?](LLD/03%20-%20Transactions/04%20-%20What%20if%20compensation%20transaction%20also%20fails-.md)
### Caching

- [What if stale cache causes financial inconsistency?](LLD/04%20-%20Caching/01%20-%20What%20if%20stale%20cache%20causes%20financial%20inconsistency-.md)
- [What if cache data becomes stale after DB update?](LLD/04%20-%20Caching/02%20-%20What%20if%20cache%20data%20becomes%20stale%20after%20DB%20update-.md)
- [What if Redis cache crashes suddenly?](LLD/04%20-%20Caching/03%20-%20What%20if%20Redis%20cache%20crashes%20suddenly-.md)
- [What if you must design an LRU cache?](LLD/04%20-%20Caching/04%20-%20What%20if%20you%20must%20design%20an%20LRU%20cache-.md)
### Storage

- [What if database shard becomes hotspot?](LLD/05%20-%20Storage/01%20-%20What%20if%20database%20shard%20becomes%20hotspot-.md)
### AI/ML

- [What if AI inference requests suddenly become 100x?](LLD/06%20-%20AI-ML/01%20-%20What%20if%20AI%20inference%20requests%20suddenly%20become%20100x-.md)
- [What if GPU queue starvation happens?](LLD/06%20-%20AI-ML/02%20-%20What%20if%20GPU%20queue%20starvation%20happens-.md)
- [What if vector DB latency increases suddenly?](LLD/06%20-%20AI-ML/03%20-%20What%20if%20vector%20DB%20latency%20increases%20suddenly-.md)
### Design Patterns

- [What if object creation is extremely expensive?](LLD/07%20-%20Design%20Patterns/01%20-%20What%20if%20object%20creation%20is%20extremely%20expensive-.md)
- [What if memory usage keeps increasing slowly?](LLD/07%20-%20Design%20Patterns/02%20-%20What%20if%20memory%20usage%20keeps%20increasing%20slowly-.md)
- [What if millions of objects are created every second?](LLD/07%20-%20Design%20Patterns/03%20-%20What%20if%20millions%20of%20objects%20are%20created%20every%20second-.md)
- [What if one class becomes too tightly coupled with others?](LLD/07%20-%20Design%20Patterns/04%20-%20What%20if%20one%20class%20becomes%20too%20tightly%20coupled%20with%20others-.md)
- [What if one module becomes impossible to extend?](LLD/07%20-%20Design%20Patterns/05%20-%20What%20if%20one%20module%20becomes%20impossible%20to%20extend-.md)
- [What if plugin support is needed dynamically?](LLD/07%20-%20Design%20Patterns/06%20-%20What%20if%20plugin%20support%20is%20needed%20dynamically-.md)
- [What if new features keep breaking old code?](LLD/07%20-%20Design%20Patterns/07%20-%20What%20if%20new%20features%20keep%20breaking%20old%20code-.md)
- [What if an object has complex state transitions?](LLD/07%20-%20Design%20Patterns/08%20-%20What%20if%20an%20object%20has%20complex%20state%20transitions-.md)
- [What if an object has too many constructor parameters?](LLD/07%20-%20Design%20Patterns/09%20-%20What%20if%20an%20object%20has%20too%20many%20constructor%20parameters-.md)
- [What if many objects must react to one change?](LLD/07%20-%20Design%20Patterns/10%20-%20What%20if%20many%20objects%20must%20react%20to%20one%20change-.md)
- [What if an algorithm must be swappable at runtime?](LLD/07%20-%20Design%20Patterns/11%20-%20What%20if%20an%20algorithm%20must%20be%20swappable%20at%20runtime-.md)
- [What if object creation depends on type or configuration?](LLD/07%20-%20Design%20Patterns/12%20-%20What%20if%20object%20creation%20depends%20on%20type%20or%20configuration-.md)
### Deployment

- [What if rollback of feature is needed instantly?](LLD/08%20-%20Deployment/01%20-%20What%20if%20rollback%20of%20feature%20is%20needed%20instantly-.md)
### Messaging

- [What if event consumers process duplicate events?](LLD/09%20-%20Messaging/01%20-%20What%20if%20event%20consumers%20process%20duplicate%20events-.md)
- [What if messages arrive out of order?](LLD/09%20-%20Messaging/02%20-%20What%20if%20messages%20arrive%20out%20of%20order-.md)
- [What if queue consumers become slower than producers?](LLD/09%20-%20Messaging/03%20-%20What%20if%20queue%20consumers%20become%20slower%20than%20producers-.md)
- [What if queue processing fails midway?](LLD/09%20-%20Messaging/04%20-%20What%20if%20queue%20processing%20fails%20midway-.md)
- [What if exactly-once processing is required?](LLD/09%20-%20Messaging/05%20-%20What%20if%20exactly-once%20processing%20is%20required-.md)

