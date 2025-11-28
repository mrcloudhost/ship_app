import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

// Import Core
import 'core/api/api_client.dart';

// Import Features - Auth
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/login_screen.dart';

// Import Features - Home
import 'features/home/home_screen.dart';

// Import Features - Supply
import 'features/supply/data/supply_service.dart';
import 'features/supply/presentation/supply_form_screen.dart';

// Import Features - Maintenance
import 'features/maintenance/data/maintenance_service.dart';
import 'features/maintenance/presentation/maintenance_list_screen.dart';
import 'features/maintenance/presentation/maintenance_form_screen.dart';

// Import Features - Damage
import 'features/damage/data/damage_service.dart';
import 'features/damage/presentation/damage_list_screen.dart';
import 'features/damage/presentation/damage_form_screen.dart';
import 'features/damage/presentation/repair_form_screen.dart';

// Import Features - Safety
import 'features/safety/data/safety_service.dart';
import 'features/safety/presentation/safety_menu_screen.dart';
import 'features/safety/presentation/hot_work_screen.dart';
import 'features/safety/presentation/enclosed_space_screen.dart';

// Import Features - Inspection
import 'features/inspection/data/inspection_service.dart';
import 'features/inspection/presentation/inspection_form_screen.dart';

// Import Features - Operational
import 'features/operational/data/operational_service.dart';
import 'features/operational/presentation/operational_menu_screen.dart';
import 'features/operational/presentation/voyage_form_screen.dart';
import 'features/operational/presentation/bunker_form_screen.dart';

// Import Features - Drill
import 'features/drill/data/drill_service.dart';
import 'features/drill/presentation/drill_form_screen.dart';

// Import Features - Crewing
import 'features/crewing/data/crew_service.dart';
import 'features/crewing/presentation/crew_list_screen.dart';
import 'features/crewing/presentation/crew_form_screen.dart';
import 'features/crewing/presentation/mutation_form_screen.dart';
import 'features/crewing/presentation/appraisal_form_screen.dart';

// Import Features - Compliance
import 'features/compliance/data/compliance_service.dart';
import 'features/compliance/presentation/incident_form_screen.dart';
import 'features/compliance/presentation/garbage_form_screen.dart';
import 'features/compliance/presentation/daily_checklist_screen.dart';

// Import Features - Approval (BARU)
import 'features/approval/data/approval_service.dart';
import 'features/approval/presentation/approval_screen.dart';

import 'features/certificate/data/certificate_service.dart';
import 'features/certificate/presentation/certificate_list_screen.dart';
import 'features/certificate/presentation/certificate_form_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiClient()),

        ProxyProvider<ApiClient, AuthService>(
          update: (_, apiClient, __) => AuthService(apiClient),
        ),
        ProxyProvider<ApiClient, SupplyService>(
          update: (_, apiClient, __) => SupplyService(apiClient),
        ),
        ProxyProvider<ApiClient, MaintenanceService>(
          update: (_, apiClient, __) => MaintenanceService(apiClient),
        ),
        ProxyProvider<ApiClient, DamageService>(
          update: (_, apiClient, __) => DamageService(apiClient),
        ),
        ProxyProvider<ApiClient, SafetyService>(
          update: (_, apiClient, __) => SafetyService(apiClient),
        ),
        ProxyProvider<ApiClient, InspectionService>(
          update: (_, apiClient, __) => InspectionService(apiClient),
        ),
        ProxyProvider<ApiClient, OperationalService>(
          update: (_, apiClient, __) => OperationalService(apiClient),
        ),
        ProxyProvider<ApiClient, DrillService>(
          update: (_, apiClient, __) => DrillService(apiClient),
        ),
        ProxyProvider<ApiClient, CrewService>(
          update: (_, apiClient, __) => CrewService(apiClient),
        ),
        ProxyProvider<ApiClient, ComplianceService>(
          update: (_, apiClient, __) => ComplianceService(apiClient),
        ),

        ProxyProvider<ApiClient, ApprovalService>(
          update: (_, apiClient, __) => ApprovalService(apiClient), // <--- BARU
        ),

        ProxyProvider<ApiClient, CertificateService>(
          update: (_, apiClient, __) => CertificateService(apiClient),
        ),
      ],
      child: MaterialApp.router(
        title: 'Ship Management',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),

    // ... Routes Supply, Maintenance, dll tetap ada ...
    GoRoute(
      path: '/supply',
      builder: (context, state) => const SupplyFormScreen(),
    ),

    GoRoute(
      path: '/maintenance',
      builder: (context, state) => const MaintenanceListScreen(),
    ),
    GoRoute(
      path: '/maintenance/new',
      builder: (context, state) => const MaintenanceFormScreen(),
    ),

    GoRoute(
      path: '/damage',
      builder: (context, state) => const DamageListScreen(),
    ),
    GoRoute(
      path: '/damage/new',
      builder: (context, state) => const DamageFormScreen(),
    ),
    GoRoute(
      path: '/damage/repair/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return RepairFormScreen(damageId: id);
      },
    ),

    GoRoute(
      path: '/safety',
      builder: (context, state) => const SafetyMenuScreen(),
    ),
    GoRoute(
      path: '/safety/hot-work',
      builder: (context, state) => const HotWorkScreen(),
    ),
    GoRoute(
      path: '/safety/enclosed-space',
      builder: (context, state) => const EnclosedSpaceScreen(),
    ),

    GoRoute(
      path: '/inspection',
      builder: (context, state) => const InspectionFormScreen(),
    ),

    GoRoute(
      path: '/operation',
      builder: (context, state) => const OperationalMenuScreen(),
    ),
    GoRoute(
      path: '/operation/voyage',
      builder: (context, state) => const VoyageFormScreen(),
    ),
    GoRoute(
      path: '/operation/bunker',
      builder: (context, state) => const BunkerFormScreen(),
    ),

    GoRoute(
      path: '/drill/new',
      builder: (context, state) => const DrillFormScreen(),
    ),

    GoRoute(path: '/crew', builder: (context, state) => const CrewListScreen()),
    GoRoute(
      path: '/crew/new',
      builder: (context, state) => const CrewFormScreen(),
    ),
    GoRoute(
      path: '/crew/mutation/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final name = state.uri.queryParameters['name']!;
        return MutationFormScreen(crewId: id, crewName: name);
      },
    ),
    GoRoute(
      path: '/crew/appraisal/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final name = state.uri.queryParameters['name']!;
        return AppraisalFormScreen(crewId: id, crewName: name);
      },
    ),

    GoRoute(
      path: '/incident',
      builder: (context, state) => const IncidentFormScreen(),
    ),
    GoRoute(
      path: '/garbage',
      builder: (context, state) => const GarbageFormScreen(),
    ),
    GoRoute(
      path: '/daily-check',
      builder: (context, state) => const DailyChecklistScreen(),
    ),

    GoRoute(
      path: '/approval',
      builder: (context, state) => const ApprovalScreen(),
    ),

    GoRoute(
      path: '/certificate',
      builder: (context, state) => const CertificateListScreen(),
    ),
    GoRoute(
      path: '/certificate/new',
      builder: (context, state) => const CertificateFormScreen(),
    ),
  ],
);
