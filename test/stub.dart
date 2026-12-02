/// `skip:` reason while a stub is unbuilt; null once it runs. `flutter test` then lists what is waiting.
String? waitsOn(void Function() probe) {
  try {
    probe();
    return null;
  } on UnimplementedError catch (e) {
    return 'stub: ${e.message}';
  } catch (_) {
    return null; // it runs (and may fail): let the test say how
  }
}
