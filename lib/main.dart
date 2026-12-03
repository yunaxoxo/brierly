import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'data/study_store.dart';
import 'features/app.dart';

void main() {
  LucideIcons.forceCompileTimeTreeShaking(); // ship only the Lucide glyphs drawn
  runApp(BrierlyApp(store: StudyStore.sample()));
}
