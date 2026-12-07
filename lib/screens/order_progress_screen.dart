import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/app_state.dart';
import '../widgets/custom_painters.dart';
import '../widgets/tabzivo_logo.dart';

class OrderProgressScreen extends StatelessWidget {
  final BookingModel booking;
  final double advancePaidAmount;
  final int itemSpanCount;

  const OrderProgressScreen({
    super.key,
    required this.booking,
    this.advancePaidAmount = 260.40,
    this.itemSpanCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppState();

    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header section
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    const TabzivoLogoHeader(
                      isHeaderSmall: true,
                      subtitle: 'Live Queue & Table Management',
                    ),
                    IconButton(
                      icon: const Stack(
                        children: [
                          Icon(Icons.notifications_outlined,
                              color: Colors.white, size: 26),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: CircleAvatar(
                              radius: 4,
                              backgroundColor: Color(0xFFFF7A00),
                            ),
                          ),
                        ],
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // Top Banner: "You're in Queue!"
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7A00).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.room_service_rounded,
                        color: Color(0xFFFF7A00),
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "You're in Queue!",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Your advance order is confirmed and\nwe're preparing it for you.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // White Content Container
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        children: [
                          // Queue Token & Guests & Est. Wait Card
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: const Color(0xFFEAECF0)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                // Token Box
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.confirmation_number_outlined,
                                      color: Color(0xFFFF7A00),
                                      size: 28,
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Queue Token',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF667085)),
                                        ),
                                        Text(
                                          booking.tokenNumber,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF09202D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                    width: 1,
                                    height: 35,
                                    color: const Color(0xFFEAECF0)),

                                // Guests Box
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.groups_outlined,
                                      color: Color(0xFF09202D),
                                      size: 26,
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Guests',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF667085)),
                                        ),
                                        Text(
                                          booking.numberOfPersons,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF09202D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                    width: 1,
                                    height: 35,
                                    color: const Color(0xFFEAECF0)),

                                // Est. Wait Time Box
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time_rounded,
                                      color: Color(0xFFFF7A00),
                                      size: 26,
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Est. Wait Time',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF667085)),
                                        ),
                                        Text(
                                          booking.estimatedWaitTime
                                              .replaceAll('≈ ', '~ '),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF09202D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 5-Step Order Progress Line
                          _buildOrderProgressLine(),
                          const SizedBox(height: 24),

                          // "Your Order" Summary Card
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7EE),
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: const Color(0xFFFFEAD5)),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    color: const Color(0xFFFFE0B2),
                                    child: const Icon(
                                      Icons.fastfood_rounded,
                                      color: Color(0xFFFF7A00),
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Your Order',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF09202D),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${appState.totalCartItems > 0 ? appState.totalCartItems : itemSpanCount} Items  |  Advance Paid: ₹${advancePaidAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF09202D),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Color(0xFFFF7A00),
                                  size: 24,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // "Please Wait Comfortably" Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7EE),
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: const Color(0xFFFFEAD5)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: const Color(0xFFFFEAD5)),
                                  ),
                                  child: const Icon(
                                    Icons.table_restaurant_outlined,
                                    color: Color(0xFFFF7A00),
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Please Wait Comfortably',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF09202D),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "We'll notify you on WhatsApp and here when your table is ready.",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF667085),
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Bottom Action Cards (3 Columns)
                          Row(
                            children: [
                              // Card 1: WhatsApp
                              Expanded(
                                child: _buildActionCard(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  iconColor: const Color(0xFF25D366),
                                  title: 'Get WhatsApp\nUpdates',
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('WhatsApp updates enabled!'),
                                        backgroundColor: Color(0xFF25D366),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Card 2: View Order & Receipt
                              Expanded(
                                child: _buildActionCard(
                                  icon: Icons.receipt_long_outlined,
                                  iconColor: const Color(0xFFFF7A00),
                                  title: 'View Order &\nReceipt',
                                  onTap: () {},
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Card 3: Cancel Order
                              Expanded(
                                child: _buildActionCard(
                                  icon: Icons.cancel_outlined,
                                  iconColor: Colors.redAccent,
                                  title: 'Cancel Order',
                                  onTap: () {
                                    _showCancelDialog(context);
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF667085),
                              ),
                              children: [
                                TextSpan(
                                  text: 'Tabzivo ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                TextSpan(
                                  text: '— Intelligence Behind Every Table.',
                                  style: TextStyle(fontStyle: FontStyle.italic),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 100% Full-Width Edge-to-Edge Decorative Bottom Wave
                    SizedBox(
                      width: double.infinity,
                      height: 80,
                      child: CustomPaint(
                        painter: BottomWavePainter(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderProgressLine() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildProgressStep(
          icon: Icons.check_rounded,
          label: 'Order\nConfirmed',
          isDone: true,
          isActive: false,
        ),
        _buildLineConnector(isDone: true),
        _buildProgressStep(
          icon: Icons.check_rounded,
          label: 'Payment\nReceived',
          isDone: true,
          isActive: false,
        ),
        _buildLineConnector(isDone: true),
        _buildProgressStep(
          icon: Icons.soup_kitchen_outlined,
          label: 'Preparing\nYour Food',
          isDone: false,
          isActive: true,
        ),
        _buildLineConnector(isDone: false),
        _buildProgressStep(
          icon: Icons.table_restaurant_outlined,
          label: 'Table\nAllocation',
          isDone: false,
          isActive: false,
        ),
        _buildLineConnector(isDone: false),
        _buildProgressStep(
          icon: Icons.room_service_outlined,
          label: 'Ready to\nServe',
          isDone: false,
          isActive: false,
        ),
      ],
    );
  }

  Widget _buildProgressStep({
    required IconData icon,
    required String label,
    required bool isDone,
    required bool isActive,
  }) {
    Color iconBgColor = const Color(0xFFEAECF0);
    Color iconColor = const Color(0xFF98A2B3);

    if (isDone) {
      iconBgColor = const Color(0xFF27AE60);
      iconColor = Colors.white;
    } else if (isActive) {
      iconBgColor = const Color(0xFFFF7A00);
      iconColor = Colors.white;
    }

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            fontWeight:
                (isActive || isDone) ? FontWeight.bold : FontWeight.normal,
            color: (isActive || isDone)
                ? const Color(0xFF09202D)
                : const Color(0xFF667085),
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildLineConnector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 24),
        color: isDone ? const Color(0xFF27AE60) : const Color(0xFFEAECF0),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAECF0), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF09202D),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Order?'),
        content: const Text(
            'Are you sure you want to cancel your advance food order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order cancelled successfully'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
