import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds to the licenses of the packages those of what the app bundles
/// besides code: the product catalogue and the font.
///
/// Registered once, however often it is called.
void creditBundledWorks() {
  if (_credited) return;
  _credited = true;
  LicenseRegistry.addLicense(_bundledWorks);
}

bool _credited = false;

Stream<LicenseEntry> _bundledWorks() async* {
  yield const LicenseEntryWithLineBreaks(
    ['Open Food Facts'],
    '''
The product catalogue that files products under their usual aisle is generated from the Open Food Facts taxonomies (https://world.openfoodfacts.org), © Open Food Facts contributors, available under the Open Database License 1.0 (https://opendatacommons.org/licenses/odbl/1-0/).

The brands listed with it are OrdoCart's own curated list, added on top of the taxonomies.''',
  );
  // Read afresh each time: the page is rarely opened, so the text need not
  // stay in memory.
  yield LicenseEntryWithLineBreaks([
    'Plus Jakarta Sans',
  ], await rootBundle.loadString('assets/fonts/OFL.txt', cache: false));
}
