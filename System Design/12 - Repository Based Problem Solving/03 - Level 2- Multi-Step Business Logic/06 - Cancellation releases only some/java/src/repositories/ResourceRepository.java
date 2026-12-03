import java.util.*;

class ResourceRepository {
  Set<String> reservedResources = new HashSet<>();
  boolean isAvailable(String resourceId) { return !reservedResources.contains(resourceId); }
  void reserve(String resourceId) { reservedResources.add(resourceId); }
  void release(String resourceId) { reservedResources.remove(resourceId); }
}
