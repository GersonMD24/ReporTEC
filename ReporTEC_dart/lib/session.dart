class Session {
  static Map<String, dynamic>? usuario;

  static void setUser(Map<String, dynamic> data) {
    usuario = data;
  }

  static Map<String, dynamic>? getUser() {
    return usuario;
  }

  static void logout() {
    usuario = null;
  }
}