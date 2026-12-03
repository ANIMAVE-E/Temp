from repositories.resource_repository import ResourceRepository
from repositories.reservation_repository import ReservationRepository
from services.cancellation_service import CancellationService


def case_p1():
    resource_repo = ResourceRepository()
    reservation_repo = ReservationRepository()
    resource_repo.reserve('seat1')
    reservation_repo.create_reservation('res1', ['seat1'])
    svc = CancellationService(reservation_repo, resource_repo)
    result = svc.cancel_reservation('res1')
    return result == 'CANCELLED' and resource_repo.is_available('seat1') is True


def case_f1():
    resource_repo = ResourceRepository()
    reservation_repo = ReservationRepository()
    resource_repo.reserve('seat1')
    reservation_repo.create_reservation('res1', ['seat1'])
    svc = CancellationService(reservation_repo, resource_repo)
    svc.cancel_reservation('res1')
    resource_repo.reserve('seat1')
    second_result = svc.cancel_reservation('res1')
    return second_result == 'ALREADY_CANCELLED' and resource_repo.is_available('seat1') is False


def case_f2():
    resource_repo = ResourceRepository()
    reservation_repo = ReservationRepository()
    resource_repo.reserve('seat2')
    resource_repo.reserve('seat3')
    reservation_repo.create_reservation('res2', ['seat2', 'seat3'])
    svc = CancellationService(reservation_repo, resource_repo)
    svc.cancel_reservation('res2')
    resource_repo.reserve('seat2')
    second_result = svc.cancel_reservation('res2')
    return second_result == 'ALREADY_CANCELLED' and resource_repo.is_available('seat2') is False


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
