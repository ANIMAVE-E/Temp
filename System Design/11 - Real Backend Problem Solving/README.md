# Real Backend Problem Solving

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving

## Level 1: Looks Simple, Isn't

- [Pagination returns different records between requests](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/01%20-%20Pagination%20returns%20different%20records%20between%20requests.md)
- [Sorting breaks when two records have the same timestamp](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/02%20-%20Sorting%20breaks%20when%20two%20records%20have%20the%20same%20timestamp.md)
- [API returns different results depending on database order](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/03%20-%20API%20returns%20different%20results%20depending%20on%20database%20order.md)
- [Retry creates a duplicate order](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/04%20-%20Retry%20creates%20a%20duplicate%20order.md)
- [Same request updates data twice](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/05%20-%20Same%20request%20updates%20data%20twice.md)
- [Client timeout causes a second request](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/06%20-%20Client%20timeout%20causes%20a%20second%20request.md)
- [Record exists but isn't returned by the API](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/07%20-%20Record%20exists%20but%20isn't%20returned%20by%20the%20API.md)
- [Recently created data doesn't appear in listing](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/08%20-%20Recently%20created%20data%20doesn't%20appear%20in%20listing.md)
- [Deleted data reappears after refresh](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/09%20-%20Deleted%20data%20reappears%20after%20refresh.md)
- [Orders appear in the wrong order around midnight](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/10%20-%20Orders%20appear%20in%20the%20wrong%20order%20around%20midnight.md)
- [Expired records remain active](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/11%20-%20Expired%20records%20remain%20active.md)
- [Users in different timezones see different results](01%20-%20Level%201-%20Looks%20Simple,%20Isn't/12%20-%20Users%20in%20different%20timezones%20see%20different%20results.md)

## Level 2: Hidden Backend Bugs

- [Query becomes extremely slow with realistic data](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/01%20-%20Query%20becomes%20extremely%20slow%20with%20realistic%20data.md)
- [Index exists but isn't being used](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/02%20-%20Index%20exists%20but%20isn't%20being%20used.md)
- [Query performs an unexpected full-table scan](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/03%20-%20Query%20performs%20an%20unexpected%20full-table%20scan.md)
- [Order is created but inventory isn't updated](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/04%20-%20Order%20is%20created%20but%20inventory%20isn't%20updated.md)
- [Payment succeeds while order creation fails](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/05%20-%20Payment%20succeeds%20while%20order%20creation%20fails.md)
- [Rollback restores some data but not everything](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/06%20-%20Rollback%20restores%20some%20data%20but%20not%20everything.md)
- [User sees old balance after payment](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/07%20-%20User%20sees%20old%20balance%20after%20payment.md)
- [Updated record is overwritten by stale cache](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/08%20-%20Updated%20record%20is%20overwritten%20by%20stale%20cache.md)
- [Two users receive different versions of the same resource](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/09%20-%20Two%20users%20receive%20different%20versions%20of%20the%20same%20resource.md)
- [Connections aren't released on error](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/10%20-%20Connections%20aren't%20released%20on%20error.md)
- [Pool works normally but dies under load](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/11%20-%20Pool%20works%20normally%20but%20dies%20under%20load.md)
- [One slow query consumes the entire connection pool](02%20-%20Level%202-%20Hidden%20Backend%20Bugs/12%20-%20One%20slow%20query%20consumes%20the%20entire%20connection%20pool.md)

## Level 3: Very Tricky

- [Two requests see the seat as available](03%20-%20Level%203-%20Very%20Tricky/01%20-%20Two%20requests%20see%20the%20seat%20as%20available.md)
- [Both successfully reserve it](03%20-%20Level%203-%20Very%20Tricky/02%20-%20Both%20successfully%20reserve%20it.md)
- [Database ends with an impossible state](03%20-%20Level%203-%20Very%20Tricky/03%20-%20Database%20ends%20with%20an%20impossible%20state.md)
- [Two withdrawals run simultaneously](03%20-%20Level%203-%20Very%20Tricky/04%20-%20Two%20withdrawals%20run%20simultaneously.md)
- [Both pass the balance check](03%20-%20Level%203-%20Very%20Tricky/05%20-%20Both%20pass%20the%20balance%20check.md)
- [Final balance is incorrect](03%20-%20Level%203-%20Very%20Tricky/06%20-%20Final%20balance%20is%20incorrect.md)
- [Payment request times out](03%20-%20Level%203-%20Very%20Tricky/07%20-%20Payment%20request%20times%20out.md)
- [Client retries](03%20-%20Level%203-%20Very%20Tricky/08%20-%20Client%20retries.md)
- [First request actually succeeded](03%20-%20Level%203-%20Very%20Tricky/09%20-%20First%20request%20actually%20succeeded.md)
- [Second request creates another charge](03%20-%20Level%203-%20Very%20Tricky/10%20-%20Second%20request%20creates%20another%20charge.md)
- [Two transactions update the same resources](03%20-%20Level%203-%20Very%20Tricky/11%20-%20Two%20transactions%20update%20the%20same%20resources.md)
- [Each acquires locks in a different order](03%20-%20Level%203-%20Very%20Tricky/12%20-%20Each%20acquires%20locks%20in%20a%20different%20order.md)
- [System occasionally freezes](03%20-%20Level%203-%20Very%20Tricky/13%20-%20System%20occasionally%20freezes.md)
- [Dependency becomes slow](03%20-%20Level%203-%20Very%20Tricky/14%20-%20Dependency%20becomes%20slow.md)
- [Requests start timing out](03%20-%20Level%203-%20Very%20Tricky/15%20-%20Requests%20start%20timing%20out.md)
- [Retry mechanism creates more requests](03%20-%20Level%203-%20Very%20Tricky/16%20-%20Retry%20mechanism%20creates%20more%20requests.md)
- [Traffic increases until the service collapses](03%20-%20Level%203-%20Very%20Tricky/17%20-%20Traffic%20increases%20until%20the%20service%20collapses.md)

## Level 4: Production Nightmare

- [Database transaction succeeds](04%20-%20Level%204-%20Production%20Nightmare/01%20-%20Database%20transaction%20succeeds.md)
- [Event publishing fails](04%20-%20Level%204-%20Production%20Nightmare/02%20-%20Event%20publishing%20fails.md)
- [Retry publishes the event later](04%20-%20Level%204-%20Production%20Nightmare/03%20-%20Retry%20publishes%20the%20event%20later.md)
- [Consumer processes an outdated state](04%20-%20Level%204-%20Production%20Nightmare/04%20-%20Consumer%20processes%20an%20outdated%20state.md)
- [Popular cache entry expires](04%20-%20Level%204-%20Production%20Nightmare/05%20-%20Popular%20cache%20entry%20expires.md)
- [Thousands of requests hit the database](04%20-%20Level%204-%20Production%20Nightmare/06%20-%20Thousands%20of%20requests%20hit%20the%20database.md)
- [Database slows down](04%20-%20Level%204-%20Production%20Nightmare/07%20-%20Database%20slows%20down.md)
- [More requests bypass cache](04%20-%20Level%204-%20Production%20Nightmare/08%20-%20More%20requests%20bypass%20cache.md)
- [Entire service becomes unhealthy](04%20-%20Level%204-%20Production%20Nightmare/09%20-%20Entire%20service%20becomes%20unhealthy.md)
- [Consumer processes message](04%20-%20Level%204-%20Production%20Nightmare/10%20-%20Consumer%20processes%20message.md)
- [Database update succeeds](04%20-%20Level%204-%20Production%20Nightmare/11%20-%20Database%20update%20succeeds.md)
- [Consumer crashes before acknowledgement](04%20-%20Level%204-%20Production%20Nightmare/12%20-%20Consumer%20crashes%20before%20acknowledgement.md)
- [Message is delivered again](04%20-%20Level%204-%20Production%20Nightmare/13%20-%20Message%20is%20delivered%20again.md)
- [Write succeeds on primary](04%20-%20Level%204-%20Production%20Nightmare/14%20-%20Write%20succeeds%20on%20primary.md)
- [Immediate read goes to replica](04%20-%20Level%204-%20Production%20Nightmare/15%20-%20Immediate%20read%20goes%20to%20replica.md)
- [Replica hasn't caught up](04%20-%20Level%204-%20Production%20Nightmare/16%20-%20Replica%20hasn't%20caught%20up.md)
- [API tells user their update didn't happen](04%20-%20Level%204-%20Production%20Nightmare/17%20-%20API%20tells%20user%20their%20update%20didn't%20happen.md)
- [Service A calls Service B](04%20-%20Level%204-%20Production%20Nightmare/18%20-%20Service%20A%20calls%20Service%20B.md)
- [B becomes slow](04%20-%20Level%204-%20Production%20Nightmare/19%20-%20B%20becomes%20slow.md)
- [A holds connections waiting](04%20-%20Level%204-%20Production%20Nightmare/20%20-%20A%20holds%20connections%20waiting.md)
- [A's connection pool fills](04%20-%20Level%204-%20Production%20Nightmare/21%20-%20A's%20connection%20pool%20fills.md)
- [C calling A starts failing](04%20-%20Level%204-%20Production%20Nightmare/22%20-%20C%20calling%20A%20starts%20failing.md)
- [Entire system becomes unhealthy](04%20-%20Level%204-%20Production%20Nightmare/23%20-%20Entire%20system%20becomes%20unhealthy.md)

