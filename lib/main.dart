import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/catalog.dart';
import 'data/key_value_store.dart';
import 'l10n/locale_controller.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = await Catalog.load();
  final store = await SharedPrefsStore.open();
  final locale = await LocaleController.load(store);
  // Supabase si les clés sont fournies (env.json), sinon mode local.
  final state = await AppState.create(catalog: catalog, store: store);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: state),
      ChangeNotifierProvider.value(value: locale),
    ],
    child: const KhotwaApp(),
  ));
}
