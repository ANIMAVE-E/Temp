class ResourceRepository {
  constructor() { this.reservedResources = new Set(); }
  isAvailable(resourceId) { return !this.reservedResources.has(resourceId); }
  reserve(resourceId) { this.reservedResources.add(resourceId); }
  release(resourceId) { this.reservedResources.delete(resourceId); }
}
module.exports = { ResourceRepository };
