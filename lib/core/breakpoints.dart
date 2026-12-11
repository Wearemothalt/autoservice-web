import 'package:flutter/material.dart';

bool isCompact(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600;

bool isMedium(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w >= 600 && w < 1100;
}

bool isExpanded(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 1100;
