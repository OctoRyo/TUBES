enum TableStatus {
  empty,
  occupied,
  needsCleaning,
}

extension TableStatusX on TableStatus {
  String get translationKey {
    switch (this) {
      case TableStatus.empty:
        return 'status_empty';
      case TableStatus.occupied:
        return 'status_occupied';
      case TableStatus.needsCleaning:
        return 'status_needs_cleaning';
    }
  }

  String get defaultLabel {
    switch (this) {
      case TableStatus.empty:
        return 'KOSONG';
      case TableStatus.occupied:
        return 'TERISI';
      case TableStatus.needsCleaning:
        return 'PERLU DIBERSIHKAN';
    }
  }
}
