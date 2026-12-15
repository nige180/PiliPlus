/// The first two timestamp entries both map to the first preview tile.
int previewTileAt(List<int> timestamps, int seconds) {
  var low = 0;
  var high = timestamps.length;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    if (timestamps[mid] <= seconds) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low < 2 ? 0 : low - 2;
}
