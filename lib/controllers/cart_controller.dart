import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/custom_snackbar.dart';

class CartController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var totalAmount = 0.0.obs;
  StreamSubscription<QuerySnapshot>? _cartSubscription;
  bool _pauseListening = false;

  /// Pause cart updates temporarily
  void pauseListening() => _pauseListening = true;

  /// Resume cart updates
  void resumeListening() {
    _pauseListening = false;
    _listenToCart();
  }

  @override
  void onInit() {
    super.onInit();
    _listenToCart();
    _auth.userChanges().listen((_) => _listenToCart());
  }

  @override
  void onClose() {
    _cartSubscription?.cancel();
    super.onClose();
  }

  /// Listen to Firestore cart (just total amount)
  void _listenToCart() {
    _cartSubscription?.cancel();
    final user = _auth.currentUser;

    if (user == null) {
      totalAmount.value = 0.0;
      return;
    }

    _cartSubscription = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .snapshots()
        .listen((snapshot) {
      if (_pauseListening) return;

      double sum = 0.0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final price = (data['price'] ?? 0).toDouble();
        final quantity = (data['quantity'] ?? 1);
        sum += price * quantity;
      }
      totalAmount.value = sum;
    });
  }

  /// Clear cart
  Future<void> clearCart() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final batch = _firestore.batch();
    final items = await _firestore.collection('carts').doc(user.uid).collection('items').get();
    for (var doc in items.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    totalAmount.value = 0.0;
    CustomSnackbar.show(Get.context!, 'Cart cleared!', backgroundColor: Colors.green);
  }
}
