enum UserRole { none, customer, professional }

class AppUser {
  final String id;
  final String name;
  final String avatarUrl;
  final String phone;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.phone,
    required this.role,
  });

  static const AppUser mockCustomer = AppUser(
    id: 'user-001',
    name: 'Tóth Márton',
    avatarUrl: 'https://picsum.photos/seed/12/300/300',
    phone: '+36 30 123 4567',
    role: UserRole.customer,
  );

  static const AppUser mockProfessional = AppUser(
    id: 'pro-001',
    name: 'Kovács Béla',
    avatarUrl: 'https://picsum.photos/seed/7/300/300',
    phone: '+36 20 987 6543',
    role: UserRole.professional,
  );
}
