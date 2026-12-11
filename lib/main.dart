import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/pb_client.dart';
import 'repositories/appointment_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/work_order_repository.dart';
import 'state/auth_notifier.dart';
import 'state/work_order_list_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final prefs = await SharedPreferences.getInstance();
  final client = PbClient();
  final auth = AuthNotifier(prefs, client);
  await auth.restore();

  final orders = PbWorkOrderRepository(client);
  final appointments = PbAppointmentRepository(client);
  final catalog = CatalogRepository(client);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        Provider<WorkOrderRepository>.value(value: orders),
        Provider<AppointmentRepository>.value(value: appointments),
        Provider<CatalogRepository>.value(value: catalog),
        ChangeNotifierProvider(
          create: (_) => WorkOrderListNotifier(orders),
        ),
      ],
      child: const AutoServiceApp(),
    ),
  );
}