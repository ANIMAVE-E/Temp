from repositories.resource_repository import ResourceRepository
from repositories.reservation_repository import ReservationRepository
from services.cancellation_service import CancellationService
from models.resource import create_resource


def run_case(reservation_id, resource_defs, expected_result, expected_availability):
    resource_repo = ResourceRepository()
    reservation_repo = ReservationRepository()
    resources = [create_resource(rid, rtype) for rid, rtype in resource_defs]
    for r in resources:
        resource_repo.reserve(r['id'])
    reservation_repo.create_reservation(reservation_id, resources)
    svc = CancellationService(reservation_repo, resource_repo)
    result = svc.cancel_reservation(reservation_id)
    if result != expected_result:
        return False
    for resource_id, expected in expected_availability.items():
        if resource_repo.is_available(resource_id) != expected:
            return False
    return True


cases = [
    ('P1', 'res1', [('room1', 'room')], 'CANCELLED', {'room1': True}),
    ('F1', 'res2', [('room2', 'room'), ('parking2', 'addon'), ('breakfast2', 'addon')], 'CANCELLED', {'room2': True, 'parking2': True, 'breakfast2': True}),
    ('F2', 'res3', [('room3', 'room'), ('parking3', 'addon')], 'CANCELLED', {'room3': True, 'parking3': True}),
]
passed = 0
for case_id, reservation_id, resource_defs, expected_result, expected_availability in cases:
    ok = run_case(reservation_id, resource_defs, expected_result, expected_availability)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
