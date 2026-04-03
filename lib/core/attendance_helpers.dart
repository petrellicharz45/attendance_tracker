import 'package:flutter/material.dart';
import 'theme.dart';

Color statusColor(String status) {
  switch (status) {
    case 'present':
      return AppColors.green;
    case 'no-checkout':
      return AppColors.yellow;
    case 'late-in-out':
    case 'late-no-out':
      return AppColors.yellow;
    case 'absent':
      return AppColors.red;
    case 'leave':
      return AppColors.blue;
    case 'weekend':
      return AppColors.muted;
    default:
      return AppColors.muted;
  }
}

String statusLabel(String status) {
  const m = {
    'present': 'On Time',
    'no-checkout': 'No Checkout',
    'late-in-out': 'Late In',
    'late-no-out': 'Late+No Out',
    'absent': 'Absent',
    'leave': 'On Leave',
    'weekend': 'Weekend',
  };
  return m[status] ?? status.replaceAll('-', ' ');
}
