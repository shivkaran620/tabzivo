import 'package:flutter/material.dart';
import '../models/restaurant/restaurant_model.dart';
import '../services/app_state.dart';
import '../services/session_manager.dart';
import '../view_models/restaurant_view_model.dart';
import '../widgets/tabzivo_logo.dart';
import 'auth_screen.dart';
import 'booking_screen.dart';
import 'bookings_list_screen.dart';
import 'favorites_screen.dart';
import 'live_queue_screen.dart';
import 'live_queue_location_screen.dart';
import 'menu_screen.dart';
import 'orders_list_screen.dart';
import 'profile_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  int _selectedIndex = 0;
  late final RestaurantViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Top Rated',
    'Flagship',
    'Quick Wait'
  ];

  @override
  void initState() {
    super.initState();
    _viewModel = RestaurantViewModel();
    _viewModel.fetchRestaurants();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Logout',
          style:
              TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF09202D)),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Color(0xFF667085)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF667085))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await SessionManager().clearSession();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: TabzivoLogoHeader(
          isHeaderSmall: true,
          subtitle: _getAppBarSubtitle(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_rounded, color: Colors.white),
            tooltip: 'My Orders',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrdersListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_rounded, color: Colors.white),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_rounded, color: Colors.white),
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildSelectedTabBody(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFF1E3A4B), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF09202D),
          selectedItemColor: const Color(0xFFFF7A00),
          unselectedItemColor: const Color(0xFF667085),
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_rounded),
              label: 'Restaurants',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.hourglass_top_rounded),
              label: 'Live Queue',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'Bookings',
            ),
          ],
        ),
      ),
    );
  }

  String _getAppBarSubtitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Find & Restaurants';
      case 1:
        return 'Live Token & Waitlist';
      case 2:
        return 'Your Table Bookings';
      default:
        return 'Customer Portal';
    }
  }

  Widget _buildSelectedTabBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildRestaurantListTab();
      // case 1:
      //   return const LiveQueueScreen();
      case 1:
        return const LiveQueueLocationScreen();
      // return const LiveQueueScreen();
      case 2:
        return const BookingsListScreen();
      default:
        return _buildRestaurantListTab();
    }
  }

  Widget _buildRestaurantListTab() {
    return Column(
      children: [
        // Search & Category Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search restaurants, branch or cuisine...',
                  prefixIcon:
                      const Icon(Icons.search, color: Color(0xFF667085)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon:
                              const Icon(Icons.clear, color: Color(0xFF667085)),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (ctx, idx) => const SizedBox(width: 8),
                  itemBuilder: (ctx, idx) {
                    final cat = _categories[idx];
                    final isSelected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF667085),
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFFF7A00),
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = cat;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Main Restaurant White Container
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, child) {
                if (_viewModel.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFFF7A00),
                    ),
                  );
                }

                if (_viewModel.status == RestaurantStatus.error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _viewModel.errorMessage ??
                                'Failed to load restaurants.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF667085),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _viewModel.fetchRestaurants(),
                            icon:
                                const Icon(Icons.refresh, color: Colors.white),
                            label: const Text('Retry',
                                style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A00),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final filteredList = _viewModel.restaurants.where((r) {
                  // Search text filter
                  if (_searchQuery.isNotEmpty) {
                    final nameMatch =
                        r.restaurant.toLowerCase().contains(_searchQuery);
                    final branchMatch =
                        r.branch.toLowerCase().contains(_searchQuery);
                    final addressMatch =
                        r.address.toLowerCase().contains(_searchQuery);
                    if (!nameMatch && !branchMatch && !addressMatch)
                      return false;
                  }

                  // Category filter
                  if (_selectedCategory == 'Top Rated') {
                    return r.averageRating >= 2.0;
                  } else if (_selectedCategory == 'Flagship') {
                    return r.branch.toLowerCase().contains('flagship');
                  }

                  return true;
                }).toList();

                if (filteredList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 52,
                          color: Color(0xFF667085),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No restaurants available at the moment.'
                              : 'No restaurants match "$_searchQuery"',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF667085),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _viewModel.fetchRestaurants(),
                  color: const Color(0xFFFF7A00),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 20),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final restaurant = filteredList[index];
                      return _buildCustomerRestaurantCard(restaurant);
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerRestaurantCard(RestaurantModel restaurant) {
    final displayName = restaurant.branch.isNotEmpty
        ? '${restaurant.restaurant} - ${restaurant.branch}'
        : restaurant.restaurant;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAECF0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openTableBookingScreen(displayName,
              branchId: restaurant.id.isNotEmpty ? restaurant.id : null),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Restaurant Logo Icon & Name / Rating
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Restaurant Gradient Icon Container
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFF7EE),
                            Color(0xFFFFEAD5),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                const Color(0xFFFF7A00).withValues(alpha: 0.3)),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.storefront_rounded,
                          color: Color(0xFFFF7A00),
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Restaurant Info Column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  restaurant.restaurant,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF09202D),
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF8E7),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFFFE082), width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: Colors.amber, size: 16),
                                    const SizedBox(width: 3),
                                    Text(
                                      restaurant.averageRating
                                          .toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF09202D),
                                      ),
                                    ),
                                    Text(
                                      ' (${restaurant.reviewCount})',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF667085),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (restaurant.branch.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              restaurant.branch,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFF7A00),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  color: Color(0xFF667085), size: 15),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  restaurant.address.isNotEmpty
                                      ? restaurant.address
                                      : 'City Center, Main Branch',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF667085),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Feature Pill Badges Row
                Row(
                  children: [
                    _buildFeatureBadge(
                      icon: Icons.bolt_outlined,
                      label: 'Live Waitlist',
                      color: const Color(0xFF1570EF),
                      bgColor: const Color(0xFFF0F8FF),
                    ),
                    const SizedBox(width: 8),
                    _buildFeatureBadge(
                      icon: Icons.event_available_outlined,
                      label: 'Table Booking',
                      color: const Color(0xFFFF7A00),
                      bgColor: const Color(0xFFFFF7EE),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF2F4F7)),
                const SizedBox(height: 12),

                // Card Footer: Availability Indicator & Action Buttons
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7ED),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            color: Color(0xFF27AE60),
                            size: 8,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Tables Available',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF27AE60),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _openMenuScreen(displayName,
                              restaurantId: restaurant.id),
                          icon: const Icon(Icons.restaurant_menu_rounded,
                              size: 15, color: Color(0xFFFF7A00)),
                          label: const Text(
                            'Menu',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF7A00),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFFF7A00), width: 1.2),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () => _openTableBookingScreen(displayName,
                              branchId: restaurant.id.isNotEmpty
                                  ? restaurant.id
                                  : null),
                          icon: const Icon(Icons.event_seat_rounded,
                              size: 15, color: Colors.white),
                          label: const Text(
                            'Book Table',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7A00),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _openMenuScreen(String restaurantName, {String? restaurantId}) {
    AppState().setSelectedRestaurant(restaurantName);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MenuScreen(
          restaurantName: restaurantName,
          restaurantId: restaurantId,
        ),
      ),
    );
  }

  void _openTableBookingScreen(String restaurantName, {String? branchId}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          restaurantName: restaurantName,
          branchId: branchId ?? '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
        ),
      ),
    );
  }
}
