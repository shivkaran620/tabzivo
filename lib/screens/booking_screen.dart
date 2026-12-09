import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/reservation_request_model.dart';
import '../models/restaurant_table_model.dart';
import '../repositories/reservation_repository.dart';
import '../repositories/restaurant_repository.dart';
import '../repositories/queue_repository.dart';
import '../services/app_state.dart';
import '../services/session_manager.dart';
import '../widgets/custom_painters.dart';
import '../widgets/tabzivo_logo.dart';
import 'confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final String restaurantName;
  final String branchId;

  const BookingScreen({
    super.key,
    this.restaurantName = 'The Food House',
    this.branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Booking Type: 'Today' or 'Advance'
  String _bookingType = 'Today';
  bool _isLoading = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<TableModel> _availableTables = [];
  String? _selectedTableId;

  // Text Controllers
  final TextEditingController _nameController = TextEditingController(text: '');
  final TextEditingController _emailController =
      TextEditingController(text: '');
  final TextEditingController _phoneController =
      TextEditingController(text: '');
  final TextEditingController _dateController = TextEditingController(text: '');
  final TextEditingController _timeController = TextEditingController(text: '');
  final TextEditingController _specialRequestController =
      TextEditingController();

  int _numberOfPersons = 4;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchTables();
  }

  Future<void> _fetchTables() async {
    try {
      final tables =
          await RestaurantRepositoryImpl().getRestaurantTables(widget.branchId);
      if (mounted) {
        setState(() {
          _availableTables =
              tables.where((t) => t.status == 'available').toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _loadUserData() async {
    final user = await SessionManager().getUserSession();
    if (user != null && mounted) {
      setState(() {
        if (user.fullName.trim().isNotEmpty) {
          _nameController.text = user.fullName;
        } else if (user.firstName.isNotEmpty || user.lastName.isNotEmpty) {
          _nameController.text = '${user.firstName} ${user.lastName}'.trim();
        }

        if (user.email.trim().isNotEmpty) {
          _emailController.text = user.email.trim();
        }

        if (user.phone.trim().isNotEmpty) {
          String phone = user.phone.trim();
          if (phone.startsWith('+91')) {
            phone = phone.replaceFirst('+91', '').trim();
          }
          phone = phone.replaceAll(RegExp(r'\D'), '');
          if (phone.length > 10) {
            phone = phone.substring(phone.length - 10);
          }
          _phoneController.text = phone;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _specialRequestController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
    });

    try {
      DateTime reservationDateTime;
      if (_bookingType == 'Advance') {
        final now = DateTime.now();
        final date = _selectedDate ?? now.add(const Duration(days: 1));
        final time = _selectedTime ?? const TimeOfDay(hour: 19, minute: 30);
        reservationDateTime =
            DateTime(date.year, date.month, date.day, time.hour, time.minute);
      } else {
        reservationDateTime = DateTime.now();
      }

      final String reservationTimeIso =
          reservationDateTime.toUtc().toIso8601String();

      if (_bookingType == 'Advance') {
        final request = ReservationRequestModel(
          branchId: widget.branchId,
          customerName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          partySize: _numberOfPersons,
          reservationTime: reservationTimeIso,
          tableId: _selectedTableId,
        );

        final response =
            await ReservationRepositoryImpl().createReservation(request);

        if (!mounted) return;

        final booking = AppState().createBooking(
          id: response.id,
          name: response.customerName.isNotEmpty
              ? response.customerName
              : _nameController.text.trim(),
          email: (response.customerEmail != null &&
                  response.customerEmail!.isNotEmpty)
              ? response.customerEmail!
              : _emailController.text.trim(),
          whatsappNumber: response.customerPhone.isNotEmpty
              ? (response.customerPhone.startsWith('+91')
                  ? response.customerPhone
                  : '+91 ${response.customerPhone}')
              : '+91 ${_phoneController.text.trim()}',
          numberOfPersons: response.partySize > 0
              ? response.partySize.toString()
              : _numberOfPersons.toString(),
          bookingType: _bookingType,
          bookingDate: _dateController.text,
          bookingTime: _timeController.text,
          specialRequest: _specialRequestController.text.trim().isNotEmpty
              ? _specialRequestController.text.trim()
              : null,
          restaurantName: widget.restaurantName,
          tableNumber: response.tableNumber ?? 'T000',
          status: response.status,
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConfirmationScreen(booking: booking),
          ),
        );
      } else {
        // Today (Live Queue)
        final repo = QueueRepositoryImpl();
        final phone = _phoneController.text.trim();
        await SessionManager().saveGuestPhone(phone);

        final response = await repo.joinQueue(
          branchId: widget.branchId,
          guestName: _nameController.text.trim(),
          phone: phone,
          partySize: _numberOfPersons,
        );

        if (!mounted) return;

        final booking = AppState().createBooking(
          id: response['id'] ?? '',
          name: response['customer_name'] ?? _nameController.text.trim(),
          email: _emailController.text.trim(),
          whatsappNumber: response['customer_phone'] ??
              '+91 ${_phoneController.text.trim()}',
          numberOfPersons:
              (response['party_size'] ?? _numberOfPersons).toString(),
          bookingType: _bookingType,
          bookingDate: 'Today',
          bookingTime: null,
          specialRequest: _specialRequestController.text.trim().isNotEmpty
              ? _specialRequestController.text.trim()
              : null,
          restaurantName: widget.restaurantName,
          tableNumber: response['ticket_number'] ?? 'Q-000',
          status: response['status'] ?? 'waiting',
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConfirmationScreen(booking: booking),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent, size: 28),
            SizedBox(width: 10),
            Text(
              'Booking Error',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D)),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Color(0xFF667085)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK',
                style: TextStyle(
                    color: Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF7A00),
              onPrimary: Colors.white,
              onSurface: Color(0xFF09202D),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
            "${_getWeekday(picked.weekday)}, ${picked.day} ${_getMonth(picked.month)} ${picked.year}";
      });
    }
  }

  String _getWeekday(int day) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[day - 1];
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 13, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF7A00),
              onPrimary: Colors.white,
              onSurface: Color(0xFF09202D),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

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
              // Header section with Logo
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
                          subtitle: 'Queue & Table Management',
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Advance Booking Banner Header (Shown when Advance Booking selected)
              if (_bookingType == 'Advance') ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFFF7A00).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFF7A00),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.event_available_outlined,
                          color: Color(0xFFFF7A00),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Advance Booking',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Reserve your table in advance for a hassle-free dining experience.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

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
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Subtitle (for Today Booking)
                    if (_bookingType == 'Today') ...[
                      const Center(
                        child: Column(
                          children: [
                            Text(
                              'Book Your Table',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF09202D),
                                letterSpacing: -0.3,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Get a confirmed table or join the live queue.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF667085),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Booking Type Toggle Buttons
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEAECF0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildToggleButton(
                              title: 'Today Booking',
                              icon: Icons.access_time_filled,
                              isSelected: _bookingType == 'Today',
                              onTap: () {
                                setState(() {
                                  _bookingType = 'Today';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _buildToggleButton(
                              title: 'Advance Booking',
                              icon: Icons.event_available_outlined,
                              isSelected: _bookingType == 'Advance',
                              onTap: () {
                                setState(() {
                                  _bookingType = 'Advance';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Form Fields
                    Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        children: [
                          // Advance Booking Extra Fields
                          if (_bookingType == 'Advance') ...[
                            _buildLabelAndField(
                              label: 'Select Date',
                              icon: Icons.calendar_month_outlined,
                              child: _buildTextField(
                                controller: _dateController,
                                hintText: 'Select Date',
                                icon: Icons.calendar_month_outlined,
                                readOnly: true,
                                suffixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  color: Color(0xFF09202D),
                                  size: 20,
                                ),
                                onTap: _selectDate,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please select booking date';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildLabelAndField(
                              label: 'Select Time',
                              icon: Icons.access_time_outlined,
                              child: _buildTextField(
                                controller: _timeController,
                                hintText: 'Select Time',
                                icon: Icons.access_time_outlined,
                                readOnly: true,
                                suffixIcon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF09202D),
                                  size: 22,
                                ),
                                onTap: _selectTime,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please select time slot';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Number of Persons Stepper Row
                          _buildLabelAndField(
                            label: 'Number of Persons',
                            icon: Icons.groups_outlined,
                            child: Container(
                              height: 52,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFFD0D5DD), width: 1.2),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (_numberOfPersons > 1) {
                                        setState(() {
                                          _numberOfPersons--;
                                        });
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.remove_rounded,
                                      color: Color(0xFF667085),
                                    ),
                                  ),
                                  Text(
                                    '$_numberOfPersons',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF09202D),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _numberOfPersons++;
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      color: Color(0xFFFF7A00),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Your Name Field
                          _buildLabelAndField(
                            label: 'Your Name',
                            icon: Icons.person_outline_rounded,
                            child: _buildTextField(
                              controller: _nameController,
                              hintText: 'Your Name',
                              icon: Icons.person_outline_rounded,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your name';
                                }
                                if (value.trim().length < 2) {
                                  return 'Name must be at least 2 characters';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Email ID Field
                          _buildLabelAndField(
                            label: 'Email ID',
                            icon: Icons.mail_outline_rounded,
                            child: _buildTextField(
                              controller: _emailController,
                              hintText: 'Email ID',
                              icon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email ID';
                                }
                                final emailRegex = RegExp(
                                    r'^[a-zA-Z0-9.!#$%& me*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$');
                                if (!emailRegex.hasMatch(value.trim())) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // WhatsApp Number Field
                          _buildLabelAndField(
                            label: 'WhatsApp Number',
                            icon: Icons.chat_bubble_outline_rounded,
                            child: _buildTextField(
                              controller: _phoneController,
                              hintText: 'WhatsApp Number',
                              icon: Icons.chat_bubble_outline_rounded,
                              keyboardType: TextInputType.phone,
                              prefixText: '+91 ',
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your WhatsApp number';
                                }
                                if (value.trim().length != 10) {
                                  return 'Please enter a valid 10-digit number';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Preferred Table Field (Optional)
                          if (_availableTables.isNotEmpty) ...[
                            _buildLabelAndField(
                              label: 'Select Preferred Table (Optional)',
                              icon: Icons.table_restaurant_outlined,
                              child: Container(
                                height: 52,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFD0D5DD),
                                      width: 1.2),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedTableId,
                                    isExpanded: true,
                                    hint: const Text(
                                      'Auto-Assign Best Available Table',
                                      style: TextStyle(
                                          color: Color(0xFF667085),
                                          fontSize: 14),
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text(
                                          'Auto-Assign Best Available Table',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF09202D)),
                                        ),
                                      ),
                                      ..._availableTables
                                          .map((t) => DropdownMenuItem<String>(
                                                value: t.id,
                                                child: Text(
                                                  '${t.tableNumber} (${t.capacity} Seater • ${t.sectionName})',
                                                  style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Color(0xFF09202D)),
                                                ),
                                              )),
                                    ],
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedTableId = val;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Special Request Field (Optional)
                          _buildLabelAndField(
                            label: 'Special Request (Optional)',
                            icon: Icons.edit_note_rounded,
                            child: _buildTextField(
                              controller: _specialRequestController,
                              hintText:
                                  'e.g. Birthday, Anniversary, High Chair, etc.',
                              icon: Icons.edit_note_rounded,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Submit Action Button
                          Container(
                            width: double.infinity,
                            height: 54,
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
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (_bookingType == 'Advance') ...[
                                          const Icon(
                                            Icons.event_available_outlined,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          _bookingType == 'Today'
                                              ? 'Book Table Today'
                                              : 'Confirm Advance Booking',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Feature Highlights Row (3 Badges)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildFeatureItem(
                            icon: _bookingType == 'Advance'
                                ? Icons.event_available_outlined
                                : Icons.bolt_outlined,
                            text: _bookingType == 'Advance'
                                ? 'Guaranteed\nTable'
                                : 'Live Queue\nStatus',
                          ),
                          _buildDivider(),
                          _buildFeatureItem(
                            icon: _bookingType == 'Advance'
                                ? Icons.notifications_active_outlined
                                : Icons.event_available_outlined,
                            text: _bookingType == 'Advance'
                                ? 'Booking\nReminders'
                                : 'Instant\nConfirmation',
                          ),
                          _buildDivider(),
                          _buildFeatureItem(
                            icon: Icons.chat_bubble_outline_rounded,
                            text: _bookingType == 'Advance'
                                ? 'Instant\nWhatsApp Confirmation'
                                : 'WhatsApp\nUpdates',
                            iconColor: const Color(0xFF25D366),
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
      ),
    );
  }

  Widget _buildLabelAndField({
    required String label,
    required IconData icon,
    required Widget child,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 140,
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: const Color(0xFF09202D),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF09202D),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: child),
      ],
    );
  }

  Widget _buildToggleButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFFFF5500)],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : const Color(0xFF09202D),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF09202D),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? prefixText,
    Widget? suffixIcon,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF09202D),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF98A2B3),
          fontSize: 13,
          fontWeight: FontWeight.normal,
        ),
        prefixText: prefixText,
        prefixStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF09202D),
        ),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD0D5DD), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.8),
        ),
        errorStyle: const TextStyle(
          fontSize: 11,
          color: Colors.redAccent,
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String text,
    Color? iconColor,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: iconColor ?? const Color(0xFFFF7A00),
          size: 26,
        ),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Color(0xFF09202D),
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 35,
      width: 1,
      color: const Color(0xFFEAECF0),
    );
  }
}
