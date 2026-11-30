import 'package:flutter/material.dart';
import 'package:flutter_hbb/dolphin/tech/state.dart';
import 'package:flutter_hbb/dolphin/tech_ui/dashboard.dart';
import 'package:flutter_test/flutter_test.dart';

import '../contrast.dart';
import 'harness.dart';

/// Owner's report: after a filter on «رایانه‌ها», going back to «همه…» or on to another choice did nothing. Tapped
/// through the real menus, because the controller alone never showed it.
void main() {
  /// The portal answering as the real one does: only the matching rows, plus the choices of the whole list.
  FakePortal filtering({bool withFilters = true}) {
    final portal = samplePortal();
    portal.on('GET /computers', (req) {
      final p = req.url.queryParameters;
      final rows = samplePcs.where((c) {
        if (p['tag'] != null && !(c['tags'] as List).contains(p['tag'])) return false;
        if (p['org'] != null && (c['organization'] as Map)['id'] != p['org']) return false;
        return true;
      }).toList();
      return {
        ...computersPage(rows),
        if (withFilters)
          'filters': {
            'tags': ['انبار', 'پذیرش', 'مدیر'],
            'organizations': [
              {'id': orgGardesh['id'], 'name': orgGardesh['name']},
              {'id': orgPars['id'], 'name': orgPars['name']},
            ],
          },
      };
    });
    return portal;
  }

  Future<DashboardController> pumpDash(WidgetTester tester, FakePortal portal) async {
    tester.view.physicalSize = const Size(2600, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late DashboardController dash;
    await tester.runAsync(() async {
      final s = servicesOn(portal);
      await signIn(s);
      dash = DashboardController(s.repo, s.connection, MemoryPrefs());
      await dash.load();
    });
    final actions = PcActions(open: (_) {}, connect: (_) {}, demo: (_) {}, favorite: (_) {}, wake: (_) {}, copyId: (_) {});
    await tester.pumpWidget(lightApp(Scaffold(body: TechDashboard(dash: dash, actions: actions, connectId: (_) {}))));
    return dash;
  }

  Future<void> choose(WidgetTester tester, String menu, String item) async {
    await tester.tap(find.byKey(ValueKey(menu)));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(PopupMenuItem<String>), matching: find.text(item)));
    await tester.pumpAndSettle();
    await tester.runAsync(() => drain(20));
    await tester.pump();
  }

  testWidgets('«همه‌ی سازمان‌ها» takes the organization filter off; another one can be chosen directly', (tester) async {
    final dash = await pumpDash(tester, filtering());
    await choose(tester, 'filter-org', orgGardesh['name']!);
    expect(dash.query.orgId, orgGardesh['id']);
    await choose(tester, 'filter-org', orgPars['name']!);
    expect(dash.query.orgId, orgPars['id'], reason: 'the menu still offers the other organizations');
    await choose(tester, 'filter-org', 'همه‌ی سازمان‌ها');
    expect(dash.query.orgId, isNull);
    expect(dash.items.length, samplePcs.length);
    dash.dispose();
  });

  testWidgets('«همه‌ی برچسب‌ها» takes the tag filter off; another tag can be chosen directly', (tester) async {
    final dash = await pumpDash(tester, filtering());
    await choose(tester, 'filter-tag', 'مدیر');
    expect(dash.query.tag, 'مدیر');
    await choose(tester, 'filter-tag', 'انبار');
    expect(dash.query.tag, 'انبار');
    await choose(tester, 'filter-tag', 'همه‌ی برچسب‌ها');
    expect(dash.query.tag, isNull);
    dash.dispose();
  });

  testWidgets('a portal that sends no choices: the ones seen before filtering stay offered', (tester) async {
    final dash = await pumpDash(tester, filtering(withFilters: false));
    await choose(tester, 'filter-org', orgGardesh['name']!);
    await choose(tester, 'filter-org', orgPars['name']!);
    expect(dash.query.orgId, orgPars['id']);
    dash.dispose();
  });

  testWidgets('«برداشتن فیلترها» clears the search too', (tester) async {
    final portal = samplePortal();
    portal.on('GET /computers', (req) => computersPage(req.url.queryParameters['q'] == null ? samplePcs : []));
    final dash = await pumpDash(tester, portal);
    await tester.runAsync(() async {
      dash.search('zzz');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await drain(20);
    });
    await tester.pump();
    await tester.tap(find.text('برداشتن فیلترها'));
    await tester.runAsync(() => drain(20));
    await tester.pump();
    expect(dash.query.q, '');
    expect(dash.items, isNotEmpty);
    dash.dispose();
  });
}
