import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/food_item_model.dart';
import '../repositories/order_repository.dart';
import '../services/app_state.dart';
import '../services/session_manager.dart';
import '../widgets/tabzivo_logo.dart';
import 'menu_screen.dart';
import 'order_progress_screen.dart';

class CartScreen extends StatefulWidget {
  final BookingModel booking;
  final List<FoodItemModel> cartItems;

  const CartScreen({
    super.key,
    required this.booking,
    required this.cartItems,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _payAdvanceSelected = true;
  bool _isOrdering = false;

  Future<void> _placeOrder(AppState appState) async {
    if (appState.cartItems.isEmpty) return;
    if (_isOrdering) return;

    setState(() {
      _isOrdering = true;
    });

    try {
      final user = await SessionManager().getUserSession();
      final itemsList = appState.cartItems
          .map((item) => {
                'name': item.name,
                'qty': item.quantity,
                'price': item.price,
              })
          .toList();

      final paidAmount =
          _payAdvanceSelected ? appState.advanceAmount : appState.payableTotal;

      await OrderRepositoryImpl().createOrder(
        branchId: '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
        table: appState.activeBooking?.tableNumber ??
            appState.activeBooking?.tokenNumber ??
            'Table 1',
        items: itemsList,
        subtotal: appState.itemsTotal,
        tax: appState.taxAmount,
        amount: paidAmount,
        orderType: 'dine_in',
        paymentMethod: _payAdvanceSelected ? 'pay_advance' : 'pay_at_end',
        dinerUser: user != null
            ? {
                'id': user.id,
                'email': user.email,
                'fullName': user.fullName,
              }
            : null,
      );

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => OrderProgressScreen(
            booking: widget.booking,
            advancePaidAmount: paidAmount,
            itemSpanCount: appState.cartItems.length,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Order error: ${e.toString()}'),
            backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOrdering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        final cartList = appState.cartItems;
        final itemsTotal = appState.itemsTotal;
        final taxAmount = appState.taxAmount;
        final payableTotal = appState.payableTotal;
        final advanceAmount = appState.advanceAmount;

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
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Expanded(
                        child: Center(
                          child: TabzivoLogoHeader(
                            isHeaderSmall: true,
                            subtitle: 'Your Cart',
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Main White Sheet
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Header: "Your Cart (X Items)" + "Clear Cart"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Your Cart (${cartList.length} Items)',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF09202D),
                              ),
                            ),
                            if (cartList.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  appState.clearCart();
                                },
                                child: const Row(
                                  children: [
                                    Icon(Icons.delete_outline_rounded,
                                        color: Colors.redAccent, size: 18),
                                    SizedBox(width: 4),
                                    Text(
                                      'Clear Cart',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Cart Items List
                        if (cartList.isEmpty)
                          const Expanded(
                            child: Center(
                              child: Text(
                                'Your cart is empty',
                                style: TextStyle(
                                    fontSize: 15, color: Color(0xFF667085)),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: cartList.length,
                              itemBuilder: (context, index) {
                                final item = cartList[index];
                                return _buildCartItemCard(item);
                              },
                            ),
                          ),
                        const SizedBox(height: 12),

                        // "+ Add More Items" Button
                        GestureDetector(
                          onTap: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MenuScreen(booking: widget.booking),
                                ),
                              );
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7EE),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: const Color(0xFFFF7A00), width: 1.5),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline_rounded,
                                    color: Color(0xFFFF7A00), size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Add More Items',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFF7A00),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Order Summary Breakdown Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFFEAECF0), width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Order Summary',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF09202D),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildSummaryRow(
                                label: 'Items Total',
                                value: '₹${itemsTotal.toInt()}',
                              ),
                              const SizedBox(height: 8),
                              _buildSummaryRow(
                                label: 'Taxes (5%)',
                                value: '₹${taxAmount.toInt()}',
                              ),
                              const SizedBox(height: 12),

                              // Highlighted Peach Payable Amount Row
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7EE),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Payable Amount',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF09202D),
                                      ),
                                    ),
                                    Text(
                                      '₹${payableTotal.toInt()}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFFFF5500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Pay Advance Checkbox Card
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _payAdvanceSelected = !_payAdvanceSelected;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7EE),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _payAdvanceSelected
                                    ? const Color(0xFFFF7A00)
                                    : const Color(0xFFFFEAD5),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  margin: const EdgeInsets.only(top: 2),
                                  decoration: BoxDecoration(
                                    color: _payAdvanceSelected
                                        ? const Color(0xFFFF7A00)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFFFF7A00),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _payAdvanceSelected
                                      ? const Icon(Icons.check_rounded,
                                          size: 16, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Pay Advance Now (₹${advanceAmount.toInt()})',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF09202D),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.info_outline_rounded,
                                              size: 16,
                                              color: Color(0xFF667085)),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        "Secure your order and we'll prepare it closer to your table.",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF667085),
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Primary Action Button: "Proceed to Pay ₹200 ->"
                        Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF7A00), Color(0xFFFF5500)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF7A00)
                                    .withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: (cartList.isEmpty || _isOrdering)
                                ? null
                                : () => _placeOrder(appState),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isOrdering
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2.5),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Proceed to Pay ₹${_payAdvanceSelected ? advanceAmount.toInt() : payableTotal.toInt()}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward_rounded,
                                          color: Colors.white, size: 20),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Information Note Box
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F8FF),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFB2DDFF)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_outlined,
                                  color: Color(0xFF1570EF), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Your order will be ready when your table is allocated (Token ${appState.activeBooking?.tokenNumber ?? widget.booking.tokenNumber}).',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF1570EF),
                                    fontWeight: FontWeight.w500,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartItemCard(FoodItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAECF0)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 65,
                  height: 65,
                  color: const Color(0xFFFFF4E5),
                  child: const Icon(Icons.fastfood_rounded,
                      color: Color(0xFFFF7A00), size: 32),
                ),
              ),
              const SizedBox(width: 12),

              // Name, Subtitle & Stepper
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFF27AE60), width: 1.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const CircleAvatar(
                              radius: 3, backgroundColor: Color(0xFF27AE60)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF09202D),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${item.price.toInt()}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF667085),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Stepper
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7EE),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: const Color(0xFFFF7A00), width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              AppState().updateItemQuantity(item.id, -1);
                            },
                            child: const Icon(Icons.remove_rounded,
                                color: Color(0xFFFF7A00), size: 16),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontSize: 13,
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
                                color: Color(0xFFFF7A00), size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Item Total Right Side
              Text(
                '₹${(item.price * item.quantity).toInt()}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D),
                ),
              ),
            ],
          ),

          // Top Right Close X Button
          Positioned(
            right: -8,
            top: -8,
            child: IconButton(
              icon: const Icon(Icons.close_rounded,
                  color: Color(0xFF98A2B3), size: 18),
              onPressed: () {
                AppState().updateItemQuantity(item.id, -item.quantity);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF475467),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF09202D),
          ),
        ),
      ],
    );
  }
}
