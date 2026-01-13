import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseConfig {
  static DatabaseReference? _databaseRef;

  static Future<void> initialize() async {
    await Firebase.initializeApp();
    _databaseRef = FirebaseDatabase.instance.ref();
  }

  static DatabaseReference get databaseRef {
    if (_databaseRef == null) {
      throw Exception('Firebase no ha sido inicializado');
    }
    return _databaseRef!;
  }

  static Future<Map<String, dynamic>> loadConfigFromFirebase() async {
    try {
      final snapshot = await databaseRef.child('app_config').get();
      
      if (snapshot.exists) {
        final config = Map<String, dynamic>.from(snapshot.value as Map);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('app_title', config['app_title'] ?? 'IMDUMB');
        await prefs.setString('initial_message', config['initial_message'] ?? 'Bienvenido');
        await prefs.setBool('enable_recommendations', config['enable_recommendations'] ?? true);
        
        return config;
      }

      return {
        'app_title': 'IMDUMB',
        'initial_message': 'Bienvenido a IMDUMB',
        'enable_recommendations': true,
      };
    } catch (e) {
      return {
        'app_title': 'IMDUMB',
        'initial_message': 'Bienvenido a IMDUMB',
        'enable_recommendations': true,
      };
    }
  }

  static Future<String> getAppTitle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('app_title') ?? 'IMDUMB';
  }

  static Future<String> getInitialMessage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('initial_message') ?? 'Bienvenido';
  }

  static Future<bool> isRecommendationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('enable_recommendations') ?? true;
  }
}
