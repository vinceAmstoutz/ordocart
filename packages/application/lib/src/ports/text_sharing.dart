/// Hands text to another app the shopper picks, such as a messenger.
abstract interface class TextSharing {
  /// Offers [text] to the apps that can take it.
  Future<void> share(String text);
}
