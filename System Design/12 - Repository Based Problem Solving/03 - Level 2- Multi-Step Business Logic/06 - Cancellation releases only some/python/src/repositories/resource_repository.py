class ResourceRepository:
    def __init__(self):
        self.reserved_resources = set()

    def is_available(self, resource_id):
        return resource_id not in self.reserved_resources

    def reserve(self, resource_id):
        self.reserved_resources.add(resource_id)

    def release(self, resource_id):
        self.reserved_resources.discard(resource_id)
