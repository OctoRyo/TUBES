enum TableStatus {
  empty,
  occupied,
}

extension TableStatusX on TableStatus {
  String get translationKey {
    switch (this) {
      case TableStatus.empty:
        return 'status_empty';
      case TableStatus.occupied:
        return 'status_occupied';
    }
  }

  String get defaultLabel {
    switch (this) {
      case TableStatus.empty:
        return 'KOSONG';
      case TableStatus.occupied:
        return 'TERISI';
    }
  }
}
