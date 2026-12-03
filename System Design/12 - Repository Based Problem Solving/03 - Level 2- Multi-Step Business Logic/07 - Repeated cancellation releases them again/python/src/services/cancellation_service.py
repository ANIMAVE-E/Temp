class CancellationService:
    def __init__(self, reservation_repository, resource_repository):
        self.reservation_repository = reservation_repository
        self.resource_repository = resource_repository

    def cancel_reservation(self, reservation_id):
        status = self.reservation_repository.get_status(reservation_id)
        if status is None:
            return 'NOT_FOUND'

        resource_ids = self.reservation_repository.get_resource_ids(reservation_id)
        for resource_id in resource_ids:
            self.resource_repository.release(resource_id)
        self.reservation_repository.set_status(reservation_id, 'CANCELLED')
        return 'CANCELLED'
