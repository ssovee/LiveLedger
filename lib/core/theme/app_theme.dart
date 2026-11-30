import 'package:flutter/material.dart';

const brandGreen = Color(0xFF58B719);
const ink = Color(0xFF202124);
const muted = Color(0xFF77808B);
const canvas = Color(0xFFF6F8F6);

String formatRupees(double value) =>
    '\u20B9 ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
