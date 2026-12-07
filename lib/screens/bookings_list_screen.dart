import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../repositories/reservation_repository.dart';
import '../services/app_state.dart';
import '../services/session_manager.dart';
import 'confirmation_screen.dart';

class BookingsListScreen extends StatefulWidget {
  const BookingsListScreen({super.key});

  @override
  State<BookingsListScreen> createState() => _BookingsListScreenState();
}

class _BookingsListScreenState extends State<BookingsListScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<BookingModel> _apiBookings = [];

  @override
  void initState() {
    super.initState();
    _fetchUserReservations();
  }

  Future<void> _fetchUserReservations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await SessionManager().getUserSession();
      String phone = '9876543210';
      if (user != null && user.phone.isNotEmpty) {
        phone = user.phone;
      }

      final reservations =
          await ReservationRepositoryImpl().getReservations(phone: phone);

      final mappedBookings =
          reservations.map((res) => res.toBookingModel()).toList();

      if (mounted) {
        setState(() {
          _apiBookings = mappedBookings;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBooking = AppState().activeBooking;

    // Combine active booking if not present in API list
    final List<BookingModel> displayBookings = [..._apiBookings];
    if (activeBooking != null &&
        !_apiBookings.any((b) => b.id == activeBooking.id)) {
      displayBookings.insert(0, activeBooking);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      body: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Table Reservations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF09202D),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Color(0xFFFF7A00)),
                    onPressed: _fetchUserReservations,
                    tooltip: 'Refresh',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFF7A00),
                        ),
                      )
                    : _errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    color: Colors.redAccent, size: 40),
                                const SizedBox(height: 10),
                                Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                      color: Color(0xFF667085), fontSize: 13),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _fetchUserReservations,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF7A00),
                                  ),
                                  child: const Text('Retry',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          )
                        : displayBookings.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 48,
                                      color: Color(0xFF667085),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No table bookings found.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF09202D),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Book a table to see your reservations here.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF667085),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _fetchUserReservations,
                                color: const Color(0xFFFF7A00),
                                child: ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: displayBookings.length,
                                  itemBuilder: (context, index) {
                                    final item = displayBookings[index];
                                    return _buildBookingCard(context, item);
                                  },
                                ),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, BookingModel item) {
    bool isToday = item.bookingType == 'Today';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConfirmationScreen(booking: item),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEAECF0), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFFF7A00).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.tableNumber ?? item.tokenNumber,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFF7A00),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.restaurantName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF09202D),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF7ED),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF27AE60),
                    ),
                  ),
                  child: Text(
                    (item.status ?? 'confirmed').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF27AE60),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFEAECF0), height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.groups_outlined,
                        size: 16, color: Color(0xFF667085)),
                    const SizedBox(width: 4),
                    Text(
                      '${item.numberOfPersons} Guests',
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF09202D),
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: Color(0xFF667085),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item.bookingDate ?? ''}${item.bookingTime != null && item.bookingTime!.isNotEmpty ? ' • ${item.bookingTime}' : ''}',
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF09202D),
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
