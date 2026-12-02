import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeflowflutterapp/core/network/api_client.dart';
import 'package:safeflowflutterapp/features/alerts/infrastructure/remote/alerts_repository.dart';
import 'package:safeflowflutterapp/features/iam/infrastructure/remote/iam_repository.dart';
import 'package:safeflowflutterapp/features/inventory/infrastructure/remote/inventory_repository.dart';
import 'package:safeflowflutterapp/features/logistics/infrastructure/remote/logistics_repository.dart';
import 'package:safeflowflutterapp/features/logistics/presentation/logistics_workspace_section.dart';
import 'package:safeflowflutterapp/features/monitoring/infrastructure/remote/monitoring_repository.dart';
import 'package:safeflowflutterapp/features/reporting/infrastructure/remote/reporting_repository.dart';
import 'package:safeflowflutterapp/features/workspace/application/safeflow_repository.dart';
import 'package:safeflowflutterapp/features/workspace/application/workspace_controller.dart';
import 'package:safeflowflutterapp/features/workspace/presentation/workspace_ui_context.dart';

void main() {
  testWidgets('explains when dispatch form has no products', (tester) async {
    await tester.pumpWidget(const _ShipmentFormTestHost());

    expect(find.text('Sin productos disponibles'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
  });
}

class _ShipmentFormTestHost extends StatefulWidget {
  const _ShipmentFormTestHost();

  @override
  State<_ShipmentFormTestHost> createState() => _ShipmentFormTestHostState();
}

class _ShipmentFormTestHostState extends State<_ShipmentFormTestHost> {
  late final ApiClient _api;
  late final WorkspaceController _controller;
  late final WorkspaceUiContext _ui;
  final Map<String, TextEditingController> _fields = {};

  @override
  void initState() {
    super.initState();
    _api = ApiClient();
    _controller = WorkspaceController(
      _api,
      SafeFlowRepository(
        iam: IamRepository(_api),
        inventory: InventoryRepository(_api),
        monitoring: MonitoringRepository(_api),
        alerts: AlertsRepository(_api),
        logistics: LogisticsRepository(_api),
        reporting: ReportingRepository(_api),
      ),
    );
    _ui = WorkspaceUiContext(
      controller: _controller,
      screen: 'shipment-form',
      update: (action) => setState(action),
      navigate: (screen, {id, root = false}) {
        setState(() => _ui.screen = screen);
      },
      field: (key) => _fields.putIfAbsent(key, TextEditingController.new),
      loadRole: (_) {},
      back: () {},
      isMounted: () => mounted,
    );
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(child: LogisticsWorkspaceSection(ui: _ui)),
    ),
  );
}
