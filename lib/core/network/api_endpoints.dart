/// All backend endpoints in one place. Paths are appended to [AppConstants.baseUrl].
/// Mirrors the API Endpoint Mapping in the Frontend Architecture Report (§9.2).
class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';

  // Schema (read-only on mobile)
  static const String vocabularies = '/vocabularies';
  static const String properties = '/properties';
  static const String resourceTemplates = '/resource-templates';
  static String resourceTemplate(String id) => '/resource-templates/$id';

  // Items
  static const String items = '/items';
  static String item(String id) => '/items/$id';

  // Item sets (collections)
  static const String itemSets = '/item-sets';
  static String itemSet(String id) => '/item-sets/$id';

  // Media
  static const String media = '/media';
  static String mediaById(String id) => '/media/$id';
}
