import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_2/models/product.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get a stream of products
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) => snapshot.docs
        .map((doc) => Product.fromMap(doc.id, doc.data()))
        .toList());
  }

  // Add a new product
  Future<void> addProduct(Product product) {
    return _db.collection('products').add(product.toMap());
  }
}
