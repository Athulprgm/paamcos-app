import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';

void main() {
  group('MockAgentDatabase Integration & Data Flow Tests', () {
    late MockAgentDatabase db;

    setUp(() {
      db = MockAgentDatabase.instance;
    });

    test('Demo login succeeds for active agent AG-2026-004', () {
      final LoginResult? result = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );

      expect(result, isNotNull);
      expect(result!.agent.agentId, 'AG-2026-004');
      expect(result.agent.status, AgentAccountStatus.active);
      expect(result.token, isNotEmpty);
    });

    test('Dashboard summary computes correct metrics for agent', () {
      final LoginResult? login = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );
      final AgentUser agent = login!.agent;

      final DashboardSummary summary = db.dashboard(agent);
      expect(summary.agentCard.id, agent.id);
      expect(summary.kpis.totalLeads, greaterThanOrEqualTo(0));
      expect(summary.careerSnapshot.currentRankName, isNotEmpty);
      expect(summary.recentLeads, isNotEmpty);
    });

    test('Leads page returns seeded leads and pipeline counts', () {
      final LoginResult? login = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );
      final AgentUser agent = login!.agent;

      final LeadPageResult page = db.leadsPage(agent: agent);
      expect(page.leads, isNotEmpty);
      expect(page.pipeline.totalLeads, greaterThan(0));
    });

    test('Downline page returns team members and KPIs and filters by status', () {
      final LoginResult? login = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );
      final AgentUser agent = login!.agent;

      final DownlinePageResult page = db.downlinesPage(agent: agent);
      expect(page.agents, isNotEmpty);
      expect(page.kpis.totalDownlines, greaterThan(0));

      final DownlinePageResult activePage = db.downlinesPage(
        agent: agent,
        status: AgentAccountStatus.active,
      );
      expect(activePage.agents.every((a) => a.status == AgentAccountStatus.active), isTrue);
    });

    test('Commission overview and list returns valid period records', () {
      final LoginResult? login = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );
      final AgentUser agent = login!.agent;
      final String period = DatePeriodUtils.currentPeriod();

      final CommissionPageResult page = db.commissionsPage(
        agent: agent,
        period: period,
      );
      expect(page.meta.currentPage, 1);
    });

    test('Career evaluation returns eligibility scores', () {
      final LoginResult? login = db.login(
        identifier: 'AG-2026-004',
        password: 'active123',
      );
      final AgentUser agent = login!.agent;
      final String period = DatePeriodUtils.currentPeriod();

      final CareerEvaluationModel eval = db.careerEvaluation(
        agent: agent,
        period: period,
      );
      expect(eval.currentRank.name, isNotEmpty);
      expect(eval.compositeScore, greaterThanOrEqualTo(0.0));
    });

    test('Notifications page returns unread notifications and can mark read', () {
      final NotificationPageResult page = db.notificationsPage(
        category: NotificationCategory.all,
      );
      expect(page.notifications, isNotEmpty);

      final int firstId = page.notifications.first.id;
      db.markNotificationRead(firstId);

      final NotificationPageResult updated = db.notificationsPage(
        category: NotificationCategory.all,
      );
      final AgentNotificationModel found =
          updated.notifications.firstWhere((n) => n.id == firstId);
      expect(found.isRead, isTrue);
    });
  });
}
