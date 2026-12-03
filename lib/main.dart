import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/catalog.dart';
import 'data/key_value_store.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = await Catalog.load();
  final store = await SharedPrefsStore.open();
  final state = await AppState.create(catalog: catalog, store: store);
  runApp(ChangeNotifierProvider.value(value: state, child: const KhotwaApp()));
}
