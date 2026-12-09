class ApiConstants {
  /// Single centralized Base URL for the entire application.
  /// Update this value here to change the API server host everywhere.
  static const String baseUrl =
      'https://nicole-membership-ozone-mixing.trycloudflare.com/api/v1';

  // Auth & Profile Endpoints
  static const String registerEndpoint = '/dining/auth/register';
  static const String loginEndpoint = '/dining/auth/login';
  static const String profileEndpoint = '/dining/auth/profile';
  static const String logoutEndpoint = '/dining/auth/logout';
  static const String recordVisitEndpoint = '/dining/auth/record-visit';

  // Restaurant Catalog Endpoints
  static const String restaurantsEndpoint = '/dining/restaurants';
  static String restaurantMenuEndpoint(String restaurantId) =>
      '/dining/restaurants/$restaurantId/menu';
  static String restaurantTablesEndpoint(String restaurantId) =>
      '/dining/restaurants/$restaurantId/tables';

  // Reservation / Table Booking Endpoints
  static const String reservationsEndpoint = '/dining/reservations';
  static const String myBookingsEndpoint = '/dining/my-bookings';

  // Waitlist Queue Endpoints
  static const String queueEndpoint = '/dining/queue';

  // Order Endpoints
  static const String ordersEndpoint = '/dining/orders';

  // Favorites Endpoints
  static const String favoritesEndpoint = '/dining/favorites';
  static const String favoritesToggleEndpoint = '/dining/favorites/toggle';

  // Reviews Endpoints
  static String branchReviewsEndpoint(String branchId) =>
      '/dining/restaurants/$branchId/reviews';
  static String orderReviewEndpoint(String orderId) =>
      '/dining/orders/$orderId/review';
}
