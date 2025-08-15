class User {
  final String name;
  final String email;
  final String password;

  User({required this.name, required this.email, required this.password});

  bool isValidName() {
    return name.trim().isNotEmpty && name.length >= 3;
  }

  bool isValidEmail() {
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,4}$');
    return regex.hasMatch(email);
  }

  bool isValidPassword() {
    return password.length >= 8; // regra simples, pode adicionar mais
  }

  bool isValidUser() {
    return isValidName() && isValidEmail() && isValidPassword();
  }
}
