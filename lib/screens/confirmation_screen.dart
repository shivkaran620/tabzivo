import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../widgets/custom_painters.dart';
import '../widgets/tabzivo_logo.dart';
import 'home_screen.dart';
import 'live_queue_screen.dart';
import 'menu_screen.dart';
import 'restaurant_list_screen.dart';

class ConfirmationScreen extends StatelessWidget {
  final BookingModel booking;

  const ConfirmationScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header section with Back Button & Logo
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Center(
                        child: TabzivoLogoHeader(
                          isHeaderSmall: true,
                          subtitle: 'Queue & Table Management',
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Main Content Card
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
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Column(
                        children: [
                          // Green Checkmark with Rays
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(90, 90),
                                  painter: ConfettiRaysPainter(),
                                ),
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF27AE60),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Confirmation Title and Subtitle
                          const Text(
                            'Table Booking Confirmed!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF09202D),
                              letterSpacing: -0.3,
                              height: 1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your request has been registered successfully.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF667085),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),

                          // Ticket Card with Token Number / Table Number
                          CustomPaint(
                            painter: TicketDashedBorderPainter(
                              borderColor: const Color(0xFFFF9800),
                              fillColor: const Color(0xFFFFF8EE),
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 24,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    booking.tableNumber != null
                                        ? 'Your Table Number'
                                        : 'Your Token Number',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF09202D),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.table_restaurant_outlined,
                                        color: Color(0xFFFF7A00),
                                        size: 40,
                                      ),
                                      const SizedBox(width: 14),
                                      Text(
                                        booking.tableNumber ??
                                            booking.tokenNumber,
                                        style: const TextStyle(
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFFFF5500),
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Estimated Waiting Time Container
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF7ED),
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: const Color(0xFFC8E6C9)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xFF27AE60),
                                        width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.access_time_filled_rounded,
                                    color: Color(0xFF27AE60),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Estimated Waiting Time',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF09202D),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        booking.estimatedWaitTime,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E8E3E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Booking Details Container Box
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: const Color(0xFFEAECF0), width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Booking Details',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF09202D),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  icon: Icons.restaurant_rounded,
                                  label: 'Restaurant',
                                  value: booking.restaurantName,
                                ),
                                _buildDivider(),
                                _buildDetailRow(
                                  icon: Icons.person_outline_rounded,
                                  label: 'Name',
                                  value: booking.name,
                                ),
                                if (booking.email.isNotEmpty) ...[
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.mail_outline_rounded,
                                    label: 'Email ID',
                                    value: booking.email,
                                  ),
                                ],
                                _buildDivider(),
                                _buildDetailRow(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  label: 'WhatsApp',
                                  value: booking.whatsappNumber,
                                ),
                                _buildDivider(),
                                _buildDetailRow(
                                  icon: Icons.groups_outlined,
                                  label: 'Number of Persons',
                                  value:
                                      '${booking.numberOfPersons} ${int.tryParse(booking.numberOfPersons) == 1 ? 'Person' : 'Persons'}',
                                ),
                                if (booking.tableNumber != null &&
                                    booking.tableNumber!.isNotEmpty) ...[
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.table_restaurant_rounded,
                                    label: 'Assigned Table',
                                    value: booking.tableNumber!,
                                  ),
                                ],
                                _buildDivider(),
                                _buildDetailRow(
                                  icon: Icons.verified_outlined,
                                  label: 'Status',
                                  value: (booking.status ?? 'confirmed')
                                      .toUpperCase(),
                                ),
                                _buildDivider(),
                                _buildDetailRow(
                                  icon: Icons.event_note_outlined,
                                  label: 'Booking Type',
                                  value: booking.bookingType == 'Advance' &&
                                          booking.bookingDate != null
                                      ? 'Advance (${booking.bookingDate}${booking.bookingTime != null ? ' • ${booking.bookingTime}' : ''})'
                                      : 'Today',
                                ),
                                if (booking.specialRequest != null &&
                                    booking.specialRequest!.isNotEmpty) ...[
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.edit_note_rounded,
                                    label: 'Special Request',
                                    value: booking.specialRequest!,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Button 1: "Track Queue Status ->" (Orange Gradient)
                          Container(
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF7A00),
                                  Color(0xFFFF5500),
                                ],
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
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const LiveQueueScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Track Queue Status',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Button 2: "Order While Waiting" (Dark Navy Fill)
                          Container(
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF09202D),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MenuScreen(booking: booking),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Order While Waiting',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Button 3: "Back to Home" (White Outline Button)
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const RestaurantListScreen()),
                                  (route) => false,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFF09202D),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.home_outlined,
                                    color: Color(0xFF09202D),
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Back to Home',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF09202D),
                                    ),
                                  ),
                                ],
                              ),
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

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFF09202D),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF475467),
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF09202D),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF2F4F7),
    );
  }
}
