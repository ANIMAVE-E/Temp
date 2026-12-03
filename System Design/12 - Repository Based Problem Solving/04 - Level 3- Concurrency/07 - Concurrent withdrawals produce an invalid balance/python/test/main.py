import asyncio
from repositories.wallet_repository import WalletRepository
from services.wallet_service import WalletService


async def case_p1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    result = await svc.withdraw(30)
    final_balance = await repo.get_balance()
    return result == 'WITHDRAWN' and final_balance == 70


async def case_f1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    r1, r2 = await asyncio.gather(svc.withdraw(30), svc.withdraw(20))
    final_balance = await repo.get_balance()
    return r1 == 'WITHDRAWN' and r2 == 'WITHDRAWN' and final_balance == 50


async def case_f2():
    repo = WalletRepository(200)
    svc = WalletService(repo)
    r1, r2 = await asyncio.gather(svc.withdraw(50), svc.withdraw(70))
    final_balance = await repo.get_balance()
    return r1 == 'WITHDRAWN' and r2 == 'WITHDRAWN' and final_balance == 80


async def main():
    cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
    passed = 0
    for case_id, fn in cases:
        ok = await fn()
        if ok:
            passed += 1
        print(('PASS' if ok else 'FAIL') + ' ' + case_id)
    print(f'RESULT {passed}/{len(cases)}')


asyncio.run(main())
