import 'package:flutter/material.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/dashboard_header.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/login_analytics_chart.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/metrics_overview.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/registration_analytics_chart.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/time_range_selector.dart';
import 'package:hospital_monitoring_dashboard/screens/widgets/top_apis_list.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadAllData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: CustomScrollView(
              slivers: [
                // Header
                const SliverToBoxAdapter(child: DashboardHeader()),

                // Time Range Selector
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TimeRangeSelector(
                      selectedHours: provider.selectedHours,
                      onChanged: provider.setTimeRange,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Metrics Overview
                const SliverToBoxAdapter(child: MetricsOverview()),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Charts Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Login Analytics Chart
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              const LoginAnalyticsChart(),
                              const SizedBox(height: 24),
                              RegistrationAnalyticsChart(),
                            ],
                          ),
                        ),

                        const SizedBox(width: 24),

                        // Top APIs List
                        const Expanded(flex: 1, child: TopApisList()),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}
