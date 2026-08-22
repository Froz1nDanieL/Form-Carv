import 'package:flutter/widgets.dart';

import 'app/system_ui.dart';
import 'formcarv.dart';

export 'formcarv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSystemUi.configure();
  runApp(FormCarvApp());
}
