import 'package:flutter/material.dart';

class PointPack {
  final String id;
  final String name;
  final int price;
  final int points;
  final String? bonus;
  final Color color;

  PointPack({
    required this.id,
    required this.name,
    required this.price,
    required this.points,
    this.bonus,
    required this.color,
  });

  static List<PointPack> getPacks() {
    return [
      PointPack(
        id: 'starter',
        name: 'Starter',
        price: 1000,
        points: 1000,
        color: Colors.blue.shade300,
      ),
      PointPack(
        id: 'basic',
        name: 'Basic',
        price: 5000,
        points: 5500,
        bonus: '+10%',
        color: Colors.blue.shade600,
      ),
      PointPack(
        id: 'pro',
        name: 'Pro',
        price: 10000,
        points: 12000,
        bonus: '+20%',
        color: Colors.indigo,
      ),
      PointPack(
        id: 'business',
        name: 'Business',
        price: 25000,
        points: 32000,
        bonus: '+28%',
        color: Colors.deepPurple,
      ),
      PointPack(
        id: 'elite',
        name: 'Elite',
        price: 50000,
        points: 70000,
        bonus: '+40%',
        color: Colors.amber.shade700,
      ),
    ];
  }
}
