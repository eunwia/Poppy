import 'package:material_ui/material_ui.dart';
import '../theme/poppy_theme.dart';

enum ChecklistWidgetSection {
  general('General', 'To Buy · General'),
  onlineShopping('Online shopping', 'To Buy · Online');

  const ChecklistWidgetSection(this.label, this.widgetTitle);
  final String label;
  final String widgetTitle;

  static ChecklistWidgetSection fromName(String? value) {
    return ChecklistWidgetSection.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ChecklistWidgetSection.general,
    );
  }
}

enum AppLockType {
  pin('Numerical PIN'),
  text('Text password');

  const AppLockType(this.label);
  final String label;

  static AppLockType fromName(String? value) {
    return AppLockType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppLockType.pin,
    );
  }
}

enum ItemCategory {
  groceries(
    'Groceries',
    'assets/category-icon/groceries.png',
    Icons.local_grocery_store_rounded,
    PoppyColors.mint,
  ),
  food(
    'Food',
    'assets/category-icon/food.png',
    Icons.restaurant_rounded,
    PoppyColors.softYellow,
  ),
  appliances(
    'Appliances',
    'assets/category-icon/appliances.png',
    Icons.kitchen_rounded,
    PoppyColors.skyTop,
  ),
  gadget(
    'Gadget',
    'assets/category-icon/gadget.png',
    Icons.devices_rounded,
    PoppyColors.softPink,
  ),
  household(
    'Household',
    'assets/category-icon/household.png',
    Icons.home_rounded,
    PoppyColors.softYellow,
  ),
  selfCare(
    'Self',
    'assets/category-icon/self.png',
    Icons.face_retouching_natural_rounded,
    PoppyColors.softPink,
  ),
  onlineShopping(
    'Online shopping',
    'assets/category-icon/online-shopping.png',
    Icons.local_shipping_rounded,
    PoppyColors.softPink,
  );

  const ItemCategory(this.label, this.assetPath, this.icon, this.chipColor);
  final String label;
  final String assetPath;
  final IconData icon;
  final Color chipColor;

  static ItemCategory fromName(String? value) {
    if (value == 'kitchen') return ItemCategory.food;
    if (value == 'room') return ItemCategory.household;
    if (value == 'me') return ItemCategory.selfCare;
    return ItemCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ItemCategory.selfCare,
    );
  }
}

enum OnlinePlatform {
  shopee('Shopee', 'assets/platform-icons/shopee.png'),
  tiktok('TikTok', 'assets/platform-icons/tiktok.png'),
  pinduoduo('Pinduoduo', 'assets/platform-icons/pinduoduo.png');

  const OnlinePlatform(this.label, this.assetPath);
  final String label;
  final String assetPath;

  static OnlinePlatform? fromName(String? value) {
    if (value == null) return null;
    return OnlinePlatform.values.firstWhere(
      (e) => e.name == value,
      orElse: () => OnlinePlatform.shopee,
    );
  }
}

enum BuyTiming {
  thisPayday('This payday'),
  later('Later');

  const BuyTiming(this.label);
  final String label;

  static BuyTiming fromName(String? value) {
    return BuyTiming.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BuyTiming.thisPayday,
    );
  }
}

enum TransactionType {
  payday('Payday'),
  spent('Spent');

  const TransactionType(this.label);
  final String label;

  static TransactionType fromName(String? value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TransactionType.spent,
    );
  }
}

enum DayMood {
  workDay('Work day', Color(0xFFA8D8FF), 'assets/calendar-icons/workday.png'),
  holiday('Holiday', Color(0xFFFF9EB5), 'assets/calendar-icons/holiday.png'),
  restDay('Rest day', Color(0xFFB5EAD7), 'assets/calendar-icons/restday.png'),
  payDay('Pay day', Color(0xFFFFD55C), 'assets/calendar-icons/payday.png'),
  absent('Absent', Color(0xFFD6D2FA), 'assets/calendar-icons/absent.png');

  const DayMood(this.label, this.color, this.assetPath);
  final String label;
  final Color color;
  final String assetPath;

  static DayMood fromName(String? value) {
    return DayMood.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DayMood.workDay,
    );
  }
}

class BuyItem {
  const BuyItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.timing,
    required this.createdAt,
    this.platform,
    this.isChecked = false,
    this.linkedTransactionId,
    this.archivedAt,
  });

  final String id;
  final String name;
  final double price;
  final ItemCategory category;
  final BuyTiming timing;
  final DateTime createdAt;
  final OnlinePlatform? platform;
  final bool isChecked;
  final String? linkedTransactionId;
  final DateTime? archivedAt;

  BuyItem copyWith({
    String? id,
    String? name,
    double? price,
    ItemCategory? category,
    BuyTiming? timing,
    DateTime? createdAt,
    OnlinePlatform? platform,
    bool clearPlatform = false,
    bool? isChecked,
    String? linkedTransactionId,
    bool clearLinkedTransactionId = false,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
  }) {
    return BuyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      timing: timing ?? this.timing,
      createdAt: createdAt ?? this.createdAt,
      platform: clearPlatform ? null : (platform ?? this.platform),
      isChecked: isChecked ?? this.isChecked,
      linkedTransactionId: clearLinkedTransactionId
          ? null
          : (linkedTransactionId ?? this.linkedTransactionId),
      archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'category': category.name,
        'timing': timing.name,
        'createdAt': createdAt.toIso8601String(),
        'platform': platform?.name,
        'isChecked': isChecked,
        'linkedTransactionId': linkedTransactionId,
        'archivedAt': archivedAt?.toIso8601String(),
      };

  factory BuyItem.fromJson(Map<String, dynamic> json) {
    return BuyItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: ItemCategory.fromName(json['category'] as String?),
      timing: BuyTiming.fromName(json['timing'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
      platform: OnlinePlatform.fromName(json['platform'] as String?),
      isChecked: json['isChecked'] as bool? ?? false,
      linkedTransactionId: json['linkedTransactionId'] as String?,
      archivedAt: json['archivedAt'] != null
          ? DateTime.parse(json['archivedAt'] as String)
          : null,
    );
  }
}

class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
    this.linkedItemId,
  });

  final String id;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String note;
  final String? linkedItemId;

  MoneyTransaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    DateTime? date,
    String? note,
    String? linkedItemId,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      linkedItemId: linkedItemId ?? this.linkedItemId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'linkedItemId': linkedItemId,
      };

  factory MoneyTransaction.fromJson(Map<String, dynamic> json) {
    return MoneyTransaction(
      id: json['id'] as String,
      type: TransactionType.fromName(json['type'] as String?),
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String? ?? '',
      linkedItemId: json['linkedItemId'] as String?,
    );
  }
}

String formatPeso(double amount) {
  final isNegative = amount < 0;
  final abs = amount.abs();
  final hasDecimals = (abs - abs.truncateToDouble()).abs() > 0.005;
  final fixed = hasDecimals ? abs.toStringAsFixed(2) : abs.toStringAsFixed(0);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(intPart[i]);
  }
  final formatted =
      parts.length > 1 ? '${buffer.toString()}.${parts[1]}' : buffer.toString();
  return '${isNegative ? '-' : ''}₱$formatted';
}

String formatShortDate(DateTime date) {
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
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatDateTime(DateTime date) {
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${formatShortDate(date)} · $hour12:$minute $period';
}
