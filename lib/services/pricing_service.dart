class ChatPackage {
  final String id;
  final String title;
  final int minutes;
  final double price;
  final double discount;

  const ChatPackage({
    required this.id,
    required this.title,
    required this.minutes,
    required this.price,
    required this.discount,
  });
}

class PricingService {
  static const List<ChatPackage> defaultPackages = [
    ChatPackage(id: 'starter', title: 'Starter', minutes: 10, price: 299, discount: 0.12),
    ChatPackage(id: 'popular', title: 'Popular', minutes: 20, price: 599, discount: 0.18),
    ChatPackage(id: 'premium', title: 'Premium', minutes: 40, price: 1199, discount: 0.24),
  ];

  static int getWalletTopup({required int amount}) => amount;

  static int getPerMinuteRate({required String astrologerId}) {
    final map = {
      'a1': 99,
      'a2': 149,
      'a3': 199,
    };
    return map[astrologerId] ?? 129;
  }
}
