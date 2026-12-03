# Repository Based Problem Solving

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving

## Featured

- [Payment System: Discount & Fee Bug](01%20-%20Featured/01%20-%20Payment%20System-%20Discount%20&%20Fee%20Bug/README.md)

## Level 1: Hidden Logic

- [Request contains duplicate IDs](02%20-%20Level%201-%20Hidden%20Logic/01%20-%20Request%20contains%20duplicate%20IDs/README.md)
- [Validation passes](02%20-%20Level%201-%20Hidden%20Logic/02%20-%20Validation%20passes/README.md)
- [Same resource is processed twice](02%20-%20Level%201-%20Hidden%20Logic/03%20-%20Same%20resource%20is%20processed%20twice/README.md)
- [Tests expect exactly-once behavior](02%20-%20Level%201-%20Hidden%20Logic/04%20-%20Tests%20expect%20exactly-once%20behavior/README.md)
- [Resource exists](02%20-%20Level%201-%20Hidden%20Logic/05%20-%20Resource%20exists/README.md)
- [Request is otherwise valid](02%20-%20Level%201-%20Hidden%20Logic/06%20-%20Request%20is%20otherwise%20valid/README.md)
- [User doesn't own it](02%20-%20Level%201-%20Hidden%20Logic/07%20-%20User%20doesn't%20own%20it/README.md)
- [Service accidentally allows modification](02%20-%20Level%201-%20Hidden%20Logic/08%20-%20Service%20accidentally%20allows%20modification/README.md)
- [Cancelled resource gets updated](02%20-%20Level%201-%20Hidden%20Logic/09%20-%20Cancelled%20resource%20gets%20updated/README.md)
- [Completed resource gets cancelled](02%20-%20Level%201-%20Hidden%20Logic/10%20-%20Completed%20resource%20gets%20cancelled/README.md)
- [Already-reserved resource gets reserved again](02%20-%20Level%201-%20Hidden%20Logic/11%20-%20Already-reserved%20resource%20gets%20reserved%20again/README.md)
- [Tests pass locally](02%20-%20Level%201-%20Hidden%20Logic/12%20-%20Tests%20pass%20locally/README.md)
- [Results change between runs](02%20-%20Level%201-%20Hidden%20Logic/13%20-%20Results%20change%20between%20runs/README.md)
- [Database doesn't guarantee ordering](02%20-%20Level%201-%20Hidden%20Logic/14%20-%20Database%20doesn't%20guarantee%20ordering/README.md)
- [Expected deterministic output is missing](02%20-%20Level%201-%20Hidden%20Logic/15%20-%20Expected%20deterministic%20output%20is%20missing/README.md)

## Level 2: Multi-Step Business Logic

- [Some requested seats are valid](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/01%20-%20Some%20requested%20seats%20are%20valid/README.md)
- [One seat is unavailable](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/02%20-%20One%20seat%20is%20unavailable/README.md)
- [Service partially reserves seats](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/03%20-%20Service%20partially%20reserves%20seats/README.md)
- [Operation should actually fail completely](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/04%20-%20Operation%20should%20actually%20fail%20completely/README.md)
- [Reservation contains multiple resources](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/05%20-%20Reservation%20contains%20multiple%20resources/README.md)
- [Cancellation releases only some](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/06%20-%20Cancellation%20releases%20only%20some/README.md)
- [Repeated cancellation releases them again](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/07%20-%20Repeated%20cancellation%20releases%20them%20again/README.md)
- [Inventory becomes incorrect](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/08%20-%20Inventory%20becomes%20incorrect/README.md)
- [Same product appears twice in request](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/09%20-%20Same%20product%20appears%20twice%20in%20request/README.md)
- [Service treats them as separate items](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/10%20-%20Service%20treats%20them%20as%20separate%20items/README.md)
- [Inventory is deducted incorrectly](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/11%20-%20Inventory%20is%20deducted%20incorrectly/README.md)
- [Total becomes inconsistent](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/12%20-%20Total%20becomes%20inconsistent/README.md)
- [Payment moves through several states](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/13%20-%20Payment%20moves%20through%20several%20states/README.md)
- [Invalid transitions are accepted](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/14%20-%20Invalid%20transitions%20are%20accepted/README.md)
- [Refund can happen twice](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/15%20-%20Refund%20can%20happen%20twice/README.md)
- [Tests fail only on specific sequences](03%20-%20Level%202-%20Multi-Step%20Business%20Logic/16%20-%20Tests%20fail%20only%20on%20specific%20sequences/README.md)

## Level 3: Concurrency

- [Two users reserve the same seat](04%20-%20Level%203-%20Concurrency/01%20-%20Two%20users%20reserve%20the%20same%20seat/README.md)
- [Each request independently passes validation](04%20-%20Level%203-%20Concurrency/02%20-%20Each%20request%20independently%20passes%20validation/README.md)
- [Both modify the same state](04%20-%20Level%203-%20Concurrency/03%20-%20Both%20modify%20the%20same%20state/README.md)
- [Tests simulate concurrent requests](04%20-%20Level%203-%20Concurrency/04%20-%20Tests%20simulate%20concurrent%20requests/README.md)
- [Single withdrawal works](04%20-%20Level%203-%20Concurrency/05%20-%20Single%20withdrawal%20works/README.md)
- [Multiple withdrawals work sequentially](04%20-%20Level%203-%20Concurrency/06%20-%20Multiple%20withdrawals%20work%20sequentially/README.md)
- [Concurrent withdrawals produce an invalid balance](04%20-%20Level%203-%20Concurrency/07%20-%20Concurrent%20withdrawals%20produce%20an%20invalid%20balance/README.md)
- [Bug exists between read and write](04%20-%20Level%203-%20Concurrency/08%20-%20Bug%20exists%20between%20read%20and%20write/README.md)
- [Multiple orders request the last items](04%20-%20Level%203-%20Concurrency/09%20-%20Multiple%20orders%20request%20the%20last%20items/README.md)
- [Each request sees enough stock](04%20-%20Level%203-%20Concurrency/10%20-%20Each%20request%20sees%20enough%20stock/README.md)
- [All requests succeed](04%20-%20Level%203-%20Concurrency/11%20-%20All%20requests%20succeed/README.md)
- [Final inventory becomes negative](04%20-%20Level%203-%20Concurrency/12%20-%20Final%20inventory%20becomes%20negative/README.md)
- [Worker picks up a job](04%20-%20Level%203-%20Concurrency/13%20-%20Worker%20picks%20up%20a%20job/README.md)
- [Processing succeeds](04%20-%20Level%203-%20Concurrency/14%20-%20Processing%20succeeds/README.md)
- [A failure occurs before completion is recorded](04%20-%20Level%203-%20Concurrency/15%20-%20A%20failure%20occurs%20before%20completion%20is%20recorded/README.md)
- [Job runs again and duplicates the operation](04%20-%20Level%203-%20Concurrency/16%20-%20Job%20runs%20again%20and%20duplicates%20the%20operation/README.md)

## Level 4: Production-Grade Repository

- [Same webhook can arrive repeatedly](05%20-%20Level%204-%20Production-Grade%20Repository/01%20-%20Same%20webhook%20can%20arrive%20repeatedly/README.md)
- [First request updates the order](05%20-%20Level%204-%20Production-Grade%20Repository/02%20-%20First%20request%20updates%20the%20order/README.md)
- [Second request repeats the operation](05%20-%20Level%204-%20Production-Grade%20Repository/03%20-%20Second%20request%20repeats%20the%20operation/README.md)
- [Third request arrives after a retry](05%20-%20Level%204-%20Production-Grade%20Repository/04%20-%20Third%20request%20arrives%20after%20a%20retry/README.md)
- [Service must remain idempotent](05%20-%20Level%204-%20Production-Grade%20Repository/05%20-%20Service%20must%20remain%20idempotent/README.md)
- [Service publishes an event](05%20-%20Level%204-%20Production-Grade%20Repository/06%20-%20Service%20publishes%20an%20event/README.md)
- [Consumer receives it immediately](05%20-%20Level%204-%20Production-Grade%20Repository/07%20-%20Consumer%20receives%20it%20immediately/README.md)
- [Database transaction hasn't committed yet](05%20-%20Level%204-%20Production-Grade%20Repository/08%20-%20Database%20transaction%20hasn't%20committed%20yet/README.md)
- [Consumer cannot find the expected record](05%20-%20Level%204-%20Production-Grade%20Repository/09%20-%20Consumer%20cannot%20find%20the%20expected%20record/README.md)
- [Update writes to database](05%20-%20Level%204-%20Production-Grade%20Repository/10%20-%20Update%20writes%20to%20database/README.md)
- [Cache still contains old value](05%20-%20Level%204-%20Production-Grade%20Repository/11%20-%20Cache%20still%20contains%20old%20value/README.md)
- [Another operation updates cache](05%20-%20Level%204-%20Production-Grade%20Repository/12%20-%20Another%20operation%20updates%20cache/README.md)
- [Old data eventually overwrites the new value](05%20-%20Level%204-%20Production-Grade%20Repository/13%20-%20Old%20data%20eventually%20overwrites%20the%20new%20value/README.md)
- [Multiple workers process the same job](05%20-%20Level%204-%20Production-Grade%20Repository/14%20-%20Multiple%20workers%20process%20the%20same%20job/README.md)
- [Lock exists but has an expiration problem](05%20-%20Level%204-%20Production-Grade%20Repository/15%20-%20Lock%20exists%20but%20has%20an%20expiration%20problem/README.md)
- [Long-running worker loses the lock](05%20-%20Level%204-%20Production-Grade%20Repository/16%20-%20Long-running%20worker%20loses%20the%20lock/README.md)
- [Another worker starts processing the same job](05%20-%20Level%204-%20Production-Grade%20Repository/17%20-%20Another%20worker%20starts%20processing%20the%20same%20job/README.md)
- [Payment says SUCCESS](05%20-%20Level%204-%20Production-Grade%20Repository/18%20-%20Payment%20says%20SUCCESS/README.md)
- [Inventory says AVAILABLE](05%20-%20Level%204-%20Production-Grade%20Repository/19%20-%20Inventory%20says%20AVAILABLE/README.md)
- [Order says CANCELLED](05%20-%20Level%204-%20Production-Grade%20Repository/20%20-%20Order%20says%20CANCELLED/README.md)
- [Event says COMPLETED](05%20-%20Level%204-%20Production-Grade%20Repository/21%20-%20Event%20says%20COMPLETED/README.md)
- [User has to trace the service flow and restore consistency](05%20-%20Level%204-%20Production-Grade%20Repository/22%20-%20User%20has%20to%20trace%20the%20service%20flow%20and%20restore%20consistency/README.md)

