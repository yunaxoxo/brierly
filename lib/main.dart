import 'package:material_ui/material_ui.dart';

import 'data/study_store.dart';
import 'features/app.dart';

void main() {
  runApp(ScryApp(store: StudyStore.sample()));
}
