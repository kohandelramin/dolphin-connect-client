import 'package:flutter/material.dart';
import 'package:flutter_hbb/dolphin/tech/api.dart';
import 'package:flutter_hbb/dolphin/tech/state.dart';
import 'package:flutter_hbb/dolphin/tech_ui/shell.dart';
import 'package:flutter_hbb/dolphin/tech_ui/shell_model.dart';
import 'package:flutter_hbb/dolphin/tech_ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../contrast.dart';
import 'harness.dart';

/// Owner's report: «اخیر و علاقه‌مندی» is the signed-in account's own and stays current; «تازه باز شده» and «افزودن
/// رایانه» add a PC to an organization without the web panel.
void main() {
  const orgId = '11111111-1111-4111-8111-111111111111';

  Map<String, dynamic> newPcs([List<(String, String)> rows = const [('876543210', 'LAPTOP-NEW')]]) => {
        'rows': [
          for (final (id, host) in rows)
            {'rustdeskId': id, 'hostname': host, 'lastSeenAt': DateTime.now().toUtc().toIso8601String()}
        ]
      };

  FakePortal portalWith({List<Map<String, dynamic>>? quick}) {
    final portal = samplePortal();
    portal.on('GET /computers/quick', (_) => {'rows': quick ?? [samplePcs[5]]});
    portal.on('GET /computers/new', (_) => newPcs());
    portal.on(
        'GET /organizations/$orgId',
        (_) => {
              'organization': {
                ...orgGardesh,
                'consentMode': 'click',
                'active': true,
                'dealerCode': '1201',
                'city': 'تهران',
                'phones': null
              },
              'customers': [
                {'id': 'c1', 'name': 'خانم صالحی', 'phone': null, 'active': true}
              ],
            });
    return portal;
  }

  Future<TechShellModel> pumpShell(WidgetTester tester, FakePortal portal) async {
    tester.view.physicalSize = const Size(2600, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late TechShellModel m;
    await tester.runAsync(() async {
      // The app's own history on this Windows profile: another technician's sessions may be in it.
      final s = servicesOn(portal, launcher: RecLauncher());
      await signIn(s);
      m = TechShellModel(s, FakePlatform(), prompts: AnswerPrompts());
      await m.start();
      await drain(30);
    });
    await tester.pumpWidget(lightApp(TechShell(model: m)));
    await tester.pump();
    return m;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => drain(30));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester, TechShellModel m) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => shutDown(m));
  }

  Finder inStrip(String text) =>
      find.descendant(of: find.byKey(const ValueKey('recent-strip')), matching: find.textContaining(text));

  testWidgets('the strip shows the portal\'s list for this account', (tester) async {
    final m = await pumpShell(tester, portalWith());
    expect(m.dashboard.quick.map((c) => c.id), ['pc-6']);
    expect(inStrip('صندوق'), findsOneWidget);
    expect(inStrip('پارس‌کار'), findsNothing);
    await close(tester, m);
  });

  testWidgets('a refresh reads the strip again, so its status does not go stale', (tester) async {
    final portal = portalWith();
    final m = await pumpShell(tester, portal);
    expect(m.dashboard.quick.single.online, isTrue);
    portal.on('GET /computers/quick', (_) => {
          'rows': [
            {...samplePcs[5], 'online': false}
          ]
        });
    await tester.runAsync(() async {
      await m.dashboard.refresh();
      await drain(30);
    });
    expect(m.dashboard.quick.single.online, isFalse);
    await close(tester, m);
  });

  testWidgets('«تازه باز شده»: choose the PC, then the organization, and it is added', (tester) async {
    final portal = portalWith();
    portal.on('POST /organizations/$orgId/computers', (_) => FakePortal.json({'id': 'pc-9'}, 201));
    final m = await pumpShell(tester, portal);
    expect(find.textContaining('LAPTOP-NEW'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('new-pc-add-876543210')));
    await settle(tester);
    expect(find.byKey(const ValueKey('tech-add-pc')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('addpc-org-$orgId')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('addpc-label')), 'پذیرش دوم');
    portal.on('GET /computers/new', (_) => newPcs(const []));
    final listed = portal.sent('GET /computers').length;
    await tester.tap(find.byKey(const ValueKey('addpc-submit')));
    await settle(tester);
    expect(portal.body(portal.sent('POST /organizations/$orgId/computers').single),
        {'rustdeskId': '876543210', 'label': 'پذیرش دوم'});
    expect(find.byKey(const ValueKey('tech-add-pc')), findsNothing);
    expect(portal.sent('GET /computers').length, greaterThan(listed), reason: 'the list shows the added PC');
    expect(m.dashboard.newPcs, isEmpty);
    expect(portal.sent('POST /calls'), isEmpty, reason: 'adding a PC never connects to it');
    await close(tester, m);
  });

  testWidgets('«افزودن رایانه» on an organization: typed ID, a customer; the portal\'s refusal stays in the form',
      (tester) async {
    final portal = portalWith();
    portal.on('POST /organizations/$orgId/computers',
        (_) => FakePortal.error(409, 'claimed_elsewhere', 'این رایانه به سازمان دیگری وصل است.'));
    final m = await pumpShell(tester, portal);
    await tester.runAsync(() async {
      m.go(TechSection.organizations);
      await drain(30);
      await m.organizations.open(orgId);
      await drain(30);
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('org-add-pc')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('addpc-id')), '۱۹۴ ۰۵۲ ۳۶۱');
    await tester.tap(find.byKey(const ValueKey('addpc-customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خانم صالحی').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('addpc-submit')));
    await settle(tester);
    expect(portal.body(portal.sent('POST /organizations/$orgId/computers').single),
        {'rustdeskId': '194052361', 'customerUserId': 'c1'});
    expect(find.text('این رایانه به سازمان دیگری وصل است.'), findsOneWidget);
    expect(find.byKey(const ValueKey('tech-add-pc')), findsOneWidget);
    expectAllTextReadable(tester);
    await close(tester, m);
  });

  testWidgets('the list says why first, so a long label cannot cut it off; the ID hint reads left to right',
      (tester) async {
    final portal = portalWith();
    portal.on('GET /computers', (_) => computersPage([
          {...samplePcs[4], 'online': false, 'appClosed': true}
        ]));
    final m = await pumpShell(tester, portal);
    await tester.runAsync(() => m.dashboard.setViewMode(PcViewMode.list));
    await tester.pumpAndSettle();
    expect(find.textContaining('· برنامه بسته است · '), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('new-pc-add-876543210')));
    await settle(tester);
    final id = tester.widget<TextField>(find.byKey(const ValueKey('addpc-id')));
    expect(id.decoration!.hintTextDirection, TextDirection.ltr);
    await close(tester, m);
  });

  test('a PC that would refuse a connection is not shown as «در دسترس»', () {
    final base = Map<String, dynamic>.from(samplePcs.first);
    PcState state(Map<String, dynamic> more) => pcStateOf(Computer.fromJson({...base, ...more}));
    expect(state({}), PcState.online);
    expect(state({'shareStopped': true}), PcState.stopped);
    expect(state({'online': false, 'appClosed': true}), PcState.closed);
    expect(state({'online': false, 'shareStopped': true}), PcState.offline, reason: 'switched off wins');
    expect(pcStateLabel(PcState.closed), 'برنامه بسته است');
    expect(pcStateLabel(PcState.stopped), 'اشتراک متوقف');
  });
}
