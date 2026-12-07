import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/food_item_model.dart';
import '../services/app_state.dart';
import '../widgets/tabzivo_logo.dart';
import 'cart_screen.dart';

class MenuScreen extends StatefulWidget {
  final BookingModel? booking;
  final String? restaurantName;
  final String? restaurantId;

  const MenuScreen({
    super.key,
    this.booking,
    this.restaurantName,
    this.restaurantId,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _selectedCategory = 'All';

  final List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.grid_view_rounded},
    {'name': 'Starters', 'icon': Icons.soup_kitchen_outlined},
    {'name': 'Main Course', 'icon': Icons.dinner_dining_outlined},
    {'name': 'Pizza', 'icon': Icons.local_pizza_outlined},
    {'name': 'Beverages', 'icon': Icons.local_drink_outlined},
    {'name': 'Desserts', 'icon': Icons.cake_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    final restaurantId =
        widget.restaurantId ?? '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851';
    await AppState().loadRestaurantMenu(restaurantId);
  }

  String _getRestaurantName(AppState appState) {
    if (widget.restaurantName != null &&
        widget.restaurantName!.trim().isNotEmpty) {
      return widget.restaurantName!;
    }
    if (widget.booking != null && widget.booking!.restaurantName.isNotEmpty) {
      return widget.booking!.restaurantName;
    }
    if (appState.activeBooking != null &&
        appState.activeBooking!.restaurantName.isNotEmpty) {
      return appState.activeBooking!.restaurantName;
    }
    if (appState.selectedRestaurantName != null &&
        appState.selectedRestaurantName!.isNotEmpty) {
      return appState.selectedRestaurantName!;
    }
    return 'The Food House';
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        final activeBooking = widget.booking ??
            appState.activeBooking ??
            BookingModel(
              name: 'Customer',
              email: 'customer@example.com',
              whatsappNumber: '+91 9876543210',
              numberOfPersons: '2',
              bookingType: 'Today',
              tokenNumber: 'T028',
              estimatedWaitTime: '≈ 15 Minutes',
              restaurantName: 'The Food House',
            );

        final displayRestaurantName = _getRestaurantName(appState);
        final allItems = appState.menuItems;
        final totalCartItems = appState.totalCartItems;
        final totalCartAmount = appState.itemsTotal;

        // Group items by category or filter by selected category
        final List<FoodItemModel> filteredItems = _selectedCategory == 'All'
            ? allItems
            : allItems
                .where((item) => item.category == _selectedCategory)
                .toList();

        final startersList =
            allItems.where((item) => item.category == 'Starters').toList();
        final mainCourseList =
            allItems.where((item) => item.category == 'Main Course').toList();
        final pizzaList =
            allItems.where((item) => item.category == 'Pizza').toList();

        return Scaffold(
          backgroundColor: const Color(0xFF09202D),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // App Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: Colors.white, size: 24),
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      const Expanded(
                        child: Center(
                          child: TabzivoLogoHeader(
                            isHeaderSmall: true,
                            subtitle: 'Order While Waiting',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search_rounded,
                            color: Colors.white, size: 24),
                        onPressed: () {},
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined,
                                color: Colors.white, size: 24),
                            onPressed: _navigateToCart,
                          ),
                          if (totalCartItems > 0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: CircleAvatar(
                                radius: 9,
                                backgroundColor: const Color(0xFFFF7A00),
                                child: Text(
                                  '$totalCartItems',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Restaurant Name & Token Header Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.storefront_outlined,
                                  color: Color(0xFFFF7A00), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  displayRestaurantName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF09202D),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.check_circle,
                                  color: Color(0xFF27AE60), size: 16),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Right Green Token Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E8E3E),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeBooking.tableNumber != null
                                  ? 'Table'
                                  : 'Token',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              activeBooking.tableNumber ??
                                  activeBooking.tokenNumber,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // White Main Sheet
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        // Horizontal Category Cards
                        SizedBox(
                          height: 72,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _categories.length,
                            itemBuilder: (context, index) {
                              final category = _categories[index];
                              final isSelected =
                                  category['name'] == _selectedCategory;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = category['name'];
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 66,
                                  margin: const EdgeInsets.only(right: 10),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    gradient: isSelected
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFFFF7A00),
                                              Color(0xFFFF5500)
                                            ],
                                          )
                                        : null,
                                    color: isSelected
                                        ? null
                                        : const Color(0xFFFFF7EE),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : const Color(0xFFFFEAD5),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        category['icon'] as IconData,
                                        size: 24,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFFFF7A00),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        category['name'] as String,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF09202D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Scrollable Food List based on Category Selection
                        Expanded(
                          child: _selectedCategory == 'All'
                              ? ListView(
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  children: [
                                    if (startersList.isNotEmpty) ...[
                                      _buildSectionHeader('Starters'),
                                      const SizedBox(height: 10),
                                      ...startersList
                                          .map((item) => _buildFoodCard(item)),
                                      const SizedBox(height: 20),
                                    ],
                                    if (mainCourseList.isNotEmpty) ...[
                                      _buildSectionHeader('Main Course'),
                                      const SizedBox(height: 10),
                                      ...mainCourseList
                                          .map((item) => _buildFoodCard(item)),
                                      const SizedBox(height: 20),
                                    ],
                                    if (pizzaList.isNotEmpty) ...[
                                      _buildSectionHeader('Pizza'),
                                      const SizedBox(height: 10),
                                      ...pizzaList
                                          .map((item) => _buildFoodCard(item)),
                                      const SizedBox(height: 20),
                                    ],
                                  ],
                                )
                              : ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount: filteredItems.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == 0) {
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: _buildSectionHeader(
                                            _selectedCategory),
                                      );
                                    }
                                    final item = filteredItems[index - 1];
                                    return _buildFoodCard(item);
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Floating Cart Bar
          bottomNavigationBar: totalCartItems > 0
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFF09202D),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_cart_outlined,
                                color: Color(0xFFFF7A00), size: 26),
                            const SizedBox(width: 12),
                            Row(
                              children: [
                                Text(
                                  '$totalCartItems Items',
                                  style: const TextStyle(
                                      fontSize: 14, color: Colors.white),
                                ),
                                const Text(
                                  '  |  ',
                                  style: TextStyle(
                                      color: Colors.white54, fontSize: 14),
                                ),
                                Text(
                                  '₹${totalCartAmount.toInt()}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF7A00), Color(0xFFFF5500)],
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: _navigateToCart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'View Cart',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                SizedBox(width: 6),
                                Icon(Icons.arrow_forward_rounded,
                                    color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF09202D),
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategory = title;
            });
          },
          child: const Row(
            children: [
              Text(
                'View All',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF7A00),
                ),
              ),
              SizedBox(width: 2),
              Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFFF7A00),
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFoodCard(FoodItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAECF0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Food Image Container
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 85,
              height: 85,
              color: const Color(0xFFFFF4E5),
              child: const Icon(
                Icons.fastfood_rounded,
                color: Color(0xFFFF7A00),
                size: 40,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Food Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Green Veg Indicator Icon
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFF27AE60), width: 1.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const CircleAvatar(
                        radius: 3,
                        backgroundColor: Color(0xFF27AE60),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF09202D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF667085),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),

                // Price and Add/Quantity Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${item.price.toInt()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF09202D),
                      ),
                    ),

                    // Add Button or Quantity Stepper
                    if (item.quantity == 0)
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          onPressed: () {
                            AppState().updateItemQuantity(item.id, 1);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFFF7A00), width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 16, color: Color(0xFFFF7A00)),
                              SizedBox(width: 2),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF7A00),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7EE),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFFF7A00), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                AppState().updateItemQuantity(item.id, -1);
                              },
                              child: const Icon(Icons.remove_rounded,
                                  color: Color(0xFFFF7A00), size: 18),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '${item.quantity}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF09202D),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                AppState().updateItemQuantity(item.id, 1);
                              },
                              child: const Icon(Icons.add_rounded,
                                  color: Color(0xFFFF7A00), size: 18),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToCart() {
    final activeBooking = widget.booking ??
        AppState().activeBooking ??
        BookingModel(
          name: 'Customer',
          email: 'customer@example.com',
          whatsappNumber: '+91 9876543210',
          numberOfPersons: '2',
          bookingType: 'Today',
          tokenNumber: 'T028',
          estimatedWaitTime: '≈ 15 Minutes',
          restaurantName: 'The Food House',
        );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CartScreen(
          booking: activeBooking,
          cartItems: AppState().cartItems,
        ),
      ),
    );
  }
}
