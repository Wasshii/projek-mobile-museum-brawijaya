/// Status keamanan akun menurut server.
class AccountSecurity {
  const AccountSecurity({required this.twoStep, this.email, this.phone});
  final bool twoStep;
  final String? email;
  final String? phone;
}
