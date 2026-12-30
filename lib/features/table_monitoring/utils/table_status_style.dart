import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';

class TableStatusStyle {
  TableStatusStyle._();

  static Color colorFor(TableStatus status) {
    switch (status) {
      case TableStatus.empty:
        return AppColors.tableEmpty;
      case TableStatus.occupied:
        return AppColors.tableOccupied;
      case TableStatus.needsCleaning:
        return AppColors.tableNeedsCleaning;
    }
  }

  static IconData iconFor(TableStatus status) {
    switch (status) {
      case TableStatus.empty:
        return Icons.event_seat_outlined;
      case TableStatus.occupied:
        return Icons.person;
      case TableStatus.needsCleaning:
        return Icons.cleaning_services;
    }
  }
}
