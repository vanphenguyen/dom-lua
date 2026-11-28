import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/store.dart';

Future<void> main() async {
  // The store is read once here so every screen can use it synchronously and
  // no screen has to show a spinner over its own content.
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.load();
  runApp(EmberApp(store: store));
}
