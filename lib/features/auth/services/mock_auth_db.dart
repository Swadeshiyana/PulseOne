class MockAuthDB {
  static final Map<String, Map<String, String>> _users = {
    'patient@pulseone.com': {
      'password': '123456',
      'role': 'Patient',
    },
    'AMB-3456789': {
      'password': '123456',
      'role': 'Driver/Cab',
      'isAmbulance': 'true',
    },
    'CAB-3456789': {
      'password': '123456',
      'role': 'Driver/Cab',
      'isAmbulance': 'false',
    },
    'HOSP-3456789': {
      'password': '123456',
      'role': 'Hospital',
    },
  };

  static void register(
      String key,
      String password,
      String role, {
        bool isAmbulance = false,
      }) {
    _users[key.toLowerCase().trim()] = {
      'password': password,
      'role': role,
      if (role == 'Driver/Cab')
        'isAmbulance': isAmbulance.toString(),
    };
  }

  static Map<String, String>? validate(
      String key, String password, String role) {
    final entry = _users[key.toLowerCase().trim()];
    if (entry == null) return null;
    if (entry['password'] != password) return null;
    if (entry['role'] != role) return null;
    return entry;
  }
}