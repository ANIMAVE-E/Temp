class CancellationService:
    def __init__(self, reservation_repository, resource_repository):
        self.reservation_repository = reservation_repository
        self.resource_repository = resource_repository

    def cancel_reservation(self, reservation_id):
        resource_ids = self.reservation_repository.get_resource_ids(reservation_id)
        if not resource_ids:
            return 'NOT_FOUND'
        self.resource_repository.release(resource_ids[0])
        return 'CANCELLED'
