import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static FirebaseFirestore get firestore => _firestore;
  static FirebaseAuth get auth => _auth;
  static User? get currentUser => _auth.currentUser;

  // Collection references
  static CollectionReference get usersRef => _firestore.collection('users');
  static CollectionReference get canteensRef => _firestore.collection('canteens');
  static CollectionReference get menusRef => _firestore.collection('menus');
  static CollectionReference get ordersRef => _firestore.collection('orders');
  static CollectionReference get transactionsRef => _firestore.collection('transactions');
  static CollectionReference get ratingsRef => _firestore.collection('ratings');
  static CollectionReference get crowdReportsRef => _firestore.collection('crowd_reports');
}
