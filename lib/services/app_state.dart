import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/food_item_model.dart';
import '../models/queue_item_model.dart';
import '../models/restaurant_table_model.dart';
import '../repositories/restaurant_repository.dart';
import '../repositories/queue_repository.dart';
import 'session_manager.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal() {
    _initDefaultData();
  }

  BookingModel? _activeBooking;
  BookingModel? get activeBooking => _activeBooking;

  String? _selectedRestaurantName;
  String? get selectedRestaurantName => _selectedRestaurantName;

  bool _isMenuLoading = false;
  bool get isMenuLoading => _isMenuLoading;

  final List<TableModel> _tablesList = [];
  List<TableModel> get tablesList => _tablesList;

  void setSelectedRestaurant(String name) {
    _selectedRestaurantName = name;
    notifyListeners();
  }

  Future<void> loadRestaurantMenu(String restaurantId) async {
    _isMenuLoading = true;
    notifyListeners();

    try {
      final data =
          await RestaurantRepositoryImpl().getRestaurantMenu(restaurantId);
      if (data['restaurant'] != null &&
          (data['restaurant'] as String).isNotEmpty) {
        String restName = data['restaurant'];
        if (data['branch'] != null && (data['branch'] as String).isNotEmpty) {
          restName = '$restName - ${data['branch']}';
        }
        _selectedRestaurantName = restName;
      }

      if (data['items'] != null && data['items'] is List) {
        final List<dynamic> itemsList = data['items'];
        final fetchedItems = itemsList
            .map((json) => FoodItemModel.fromJson(json as Map<String, dynamic>))
            .toList();

        if (fetchedItems.isNotEmpty) {
          // Preserve existing cart quantities if any match
          for (var item in fetchedItems) {
            final existingIndex = _menuItems.indexWhere((i) => i.id == item.id);
            if (existingIndex != -1) {
              item.quantity = _menuItems[existingIndex].quantity;
            }
          }
          _menuItems.clear();
          _menuItems.addAll(fetchedItems);
        }
      }
    } catch (_) {
      // Keep existing menu if API call fails
    } finally {
      _isMenuLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRestaurantTables(String restaurantId) async {
    try {
      final fetchedTables =
          await RestaurantRepositoryImpl().getRestaurantTables(restaurantId);
      if (fetchedTables.isNotEmpty) {
        _tablesList.clear();
        _tablesList.addAll(fetchedTables);
        notifyListeners();
      }
    } catch (_) {}
  }

  final List<QueueItemModel> _queueList = [];
  List<QueueItemModel> get queueList => _queueList;

  final List<FoodItemModel> _menuItems = [];
  List<FoodItemModel> get menuItems => _menuItems;

  int _tokenCounter = 28;

  int _waitingCount = 0;
  int _estimatedWaitMinutes = 0;

  // Queue Methods
  Future<void> fetchLiveQueue(String branchId, {String? phone}) async {
    try {
      String? phoneToUse = phone;
      if (phoneToUse == null || phoneToUse.isEmpty) {
        phoneToUse = await SessionManager().getGuestPhone();
      }

      final repo = QueueRepositoryImpl();
      final response =
          await repo.checkLiveQueue(branchId: branchId, phone: phoneToUse);
      if (response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;

        _waitingCount = data['waitingCount'] ?? 0;
        _estimatedWaitMinutes = data['estimatedWaitMinutes'] ?? 0;

        if (data['tickets'] != null && data['tickets'] is List) {
          final List<dynamic> ticketsList = data['tickets'];
          final List<QueueItemModel> newQueue = [];

          for (var t in ticketsList) {
            final tMap = t as Map<String, dynamic>;

            QueueStatus qStatus = QueueStatus.waiting;
            if (tMap['status'] == 'now_serving' || tMap['status'] == 'called') {
              qStatus = QueueStatus.nowServing;
            } else if (tMap['status'] == 'next') {
              qStatus = QueueStatus.next;
            }

            newQueue.add(QueueItemModel(
              tokenNumber: tMap['ticket_number']?.toString() ?? 'T---',
              guests: tMap['party_size'] ?? 1,
              status: qStatus,
              estimatedWait: '~ ${tMap['estimated_wait_minutes'] ?? 0} min',
            ));
          }

          _queueList.clear();
          _queueList.addAll(newQueue);
          notifyListeners();
        }
      }
    } catch (_) {
      // Keep existing mock data if API call fails
    }
  }

  void _initDefaultData() {
    // Initial Queue Items
    _queueList.addAll([
      QueueItemModel(
          tokenNumber: 'T024',
          guests: 4,
          status: QueueStatus.nowServing,
          estimatedWait: '-'),
      QueueItemModel(
          tokenNumber: 'T025',
          guests: 2,
          status: QueueStatus.next,
          estimatedWait: '~ 5 min'),
      QueueItemModel(
          tokenNumber: 'T026',
          guests: 6,
          status: QueueStatus.waiting,
          estimatedWait: '~ 10 min'),
      QueueItemModel(
          tokenNumber: 'T027',
          guests: 4,
          status: QueueStatus.waiting,
          estimatedWait: '~ 12 min'),
      QueueItemModel(
          tokenNumber: 'T028',
          guests: 4,
          status: QueueStatus.waiting,
          estimatedWait: '~ 15 min'),
      QueueItemModel(
          tokenNumber: 'T029',
          guests: 2,
          status: QueueStatus.waiting,
          estimatedWait: '~ 18 min'),
    ]);

    // Initial Menu Items
    _menuItems.addAll([
      FoodItemModel(
        id: 'prod_masala_papad',
        name: 'Masala Papad',
        description:
            'Crisp roasted papad garnished with diced onions, juicy tomatoes, fresh coriander and chatpata chaat masala',
        price: 50,
        category: 'Starters',
        imageUrl:
            'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300',
        quantity: 0,
      ),
      FoodItemModel(
        id: '1',
        name: 'Paneer Tikka',
        description: 'Grilled cottage cheese with aromatic spices.',
        price: 299,
        category: 'Starters',
        imageUrl:
            'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300',
        quantity: 0,
      ),
      FoodItemModel(
        id: '2',
        name: 'French Fries',
        description: 'Crispy and golden fries.',
        price: 149,
        category: 'Starters',
        imageUrl:
            'https://images.unsplash.com/photo-1576107232684-1279f3908594?w=300',
        quantity: 0,
      ),
      FoodItemModel(
        id: '3',
        name: 'Paneer Butter Masala',
        description: 'Rich and creamy paneer curry.',
        price: 349,
        category: 'Main Course',
        imageUrl:
            'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=300',
        quantity: 0,
      ),
      FoodItemModel(
        id: '4',
        name: 'Veg Biryani',
        description: 'Aromatic basmati rice with fresh vegetables.',
        price: 299,
        category: 'Main Course',
        imageUrl:
            'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300',
        quantity: 0,
      ),
      FoodItemModel(
        id: '5',
        name: 'Veg Pizza (Medium)',
        description: 'Classic Veg Pizza',
        price: 249,
        category: 'Pizza',
        imageUrl:
            'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=300',
        quantity: 0,
      ),
    ]);
  }

  // Dynamic Booking Creation
  BookingModel createBooking({
    required String name,
    required String email,
    required String whatsappNumber,
    required String numberOfPersons,
    required String bookingType,
    String? bookingDate,
    String? bookingTime,
    String? specialRequest,
    String restaurantName = 'The Food House',
    String? tableNumber,
    String? id,
    String? status,
  }) {
    _tokenCounter++;
    final token = tableNumber ?? 'T${_tokenCounter.toString().padLeft(3, '0')}';

    final int guests = int.tryParse(numberOfPersons) ?? 2;
    final int waitMinutes = (guests * 3) + (_queueList.length * 2);
    final String estimatedWait =
        bookingType == 'Advance' ? 'Confirmed' : '≈ $waitMinutes Minutes';

    final booking = BookingModel(
      id: id ?? '',
      name: name,
      email: email,
      whatsappNumber: whatsappNumber,
      numberOfPersons: numberOfPersons,
      bookingType: bookingType,
      bookingDate: bookingDate,
      bookingTime: bookingTime,
      specialRequest: specialRequest,
      tokenNumber: token,
      estimatedWaitTime: estimatedWait,
      restaurantName: restaurantName,
      tableNumber: tableNumber,
      status: status ?? 'confirmed',
    );

    _activeBooking = booking;

    // Dynamically add to queue if Today booking
    if (bookingType == 'Today') {
      _queueList.add(
        QueueItemModel(
          tokenNumber: token,
          guests: guests,
          status: QueueStatus.waiting,
          estimatedWait: '~ $waitMinutes min',
        ),
      );
    }

    notifyListeners();
    return booking;
  }

  // Dynamic Food Quantities
  void updateItemQuantity(String itemId, int delta) {
    final index = _menuItems.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      final newQty = _menuItems[index].quantity + delta;
      _menuItems[index].quantity = newQty < 0 ? 0 : newQty;
      notifyListeners();
    }
  }

  void clearCart() {
    for (var item in _menuItems) {
      item.quantity = 0;
    }
    notifyListeners();
  }

  // Dynamic Cart Getters
  List<FoodItemModel> get cartItems =>
      _menuItems.where((item) => item.quantity > 0).toList();

  int get totalCartItems =>
      _menuItems.fold(0, (sum, item) => sum + item.quantity);

  double get itemsTotal =>
      _menuItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

  double get taxAmount => itemsTotal * 0.05;

  double get payableTotal => itemsTotal + taxAmount;

  double get advanceAmount => (payableTotal * 0.35).roundToDouble();

  // Dynamic Queue Getters
  int get inQueueCount => _waitingCount > 0
      ? _waitingCount
      : _queueList.where((item) => item.status == QueueStatus.waiting).length;

  int get estimatedWaitMinutes => _estimatedWaitMinutes;

  String get nowServingToken {
    final item = _queueList.firstWhere(
      (item) => item.status == QueueStatus.nowServing,
      orElse: () => _queueList.first,
    );
    return item.tokenNumber;
  }

  int get availableTablesCount => _tablesList.isNotEmpty
      ? _tablesList.where((t) => t.status == 'available').length
      : 12;

  int get occupiedTablesCount => _tablesList.isNotEmpty
      ? _tablesList.where((t) => t.status != 'available').length
      : 0;
}
