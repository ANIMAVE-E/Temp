class CancellationService:
    def __init__(self, reservation_repository, resource_repository):
        self.reservation_repository = reservation_repository
        self.resource_repository = resource_repository

    def cancel_reservation(self, reservation_id):
        resources = self.reservation_repository.get_resources(reservation_id)
        if not resources:
            return 'NOT_FOUND'
        for resource in resources:
            if resource['type'] == 'room':
                self.resource_repository.release(resource['id'])
        return 'CANCELLED'
