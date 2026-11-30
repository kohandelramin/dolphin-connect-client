// Screen previews of the Dolphin customer screens, as PNG files, for a look before any exe is built.
// Off by default (CI and `flutter test` skip it). To write the images:
//   set DOLPHIN_PREVIEW_DIR=E:\dev\previews
//   flutter test test/dolphin/preview_test.dart
// Sample data only; the real Vazirmatn font is loaded from assets/fonts.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/dolphin/about.dart';
import 'package:flutter_hbb/dolphin/chat.dart';
import 'package:flutter_hbb/dolphin/connection_view.dart';
import 'package:flutter_hbb/dolphin/customer_api/api.dart';
import 'package:flutter_hbb/dolphin/customer_settings.dart';
import 'package:flutter_hbb/dolphin/customer_ui/views.dart';
import 'package:flutter_hbb/dolphin/customer_ui/widgets.dart' show NoticeTone;
import 'package:flutter_hbb/dolphin/demo.dart';
import 'package:flutter_hbb/dolphin/monitor_picker.dart';
import 'package:flutter_hbb/dolphin/no_picture.dart';
import 'package:flutter_hbb/dolphin/request_outcome.dart';
import 'package:flutter_hbb/dolphin/safe_mode.dart';
import 'package:flutter_hbb/dolphin/session_toolbar.dart';
import 'package:flutter_hbb/dolphin/side_pane.dart';
import 'package:flutter_hbb/dolphin/signin_expired.dart';
import 'package:flutter_hbb/dolphin/tech_theme.dart';
import 'package:flutter_hbb/dolphin/tech_ui/header.dart';
import 'package:flutter_hbb/dolphin/first_run_view.dart';
import 'package:flutter_hbb/dolphin/home_view.dart';
import 'package:flutter_hbb/dolphin/network_status.dart';
import 'package:flutter_hbb/dolphin/presence.dart';
import 'package:flutter_hbb/dolphin/printer.dart';
import 'package:flutter_hbb/dolphin/recent_sessions.dart';
import 'package:flutter_hbb/dolphin/tech/api.dart' show ConsentMode, NewPc, OrganizationDetail, OrganizationRow;
import 'package:flutter_hbb/dolphin/tech_ui/add_pc.dart';
import 'package:flutter_hbb/dolphin/share.dart';
import 'package:flutter_hbb/dolphin/sound.dart';
import 'package:flutter_hbb/dolphin/switches.dart';
import 'package:flutter_hbb/dolphin/tech_card.dart';
import 'package:flutter_hbb/dolphin/theme.dart';
import 'package:flutter_hbb/dolphin/theme_tokens.dart';
import 'package:flutter_hbb/dolphin/update_check.dart';
import 'package:flutter_hbb/dolphin/update_view.dart';
import 'package:flutter_hbb/dolphin/verify.dart';
import 'package:flutter_hbb/dolphin/health.dart';
import 'package:flutter_hbb/dolphin/support_upload.dart';
import 'package:flutter_hbb/dolphin/support_views.dart';
import 'package:flutter_hbb/dolphin/tech/api.dart' show CallReason;
import 'package:flutter_hbb/dolphin/tech/state.dart' show MemoryPrefs;
import 'package:flutter_hbb/dolphin/permissions.dart';
import 'package:flutter_hbb/dolphin/tech_ui/sections.dart' show TechEndOfCallView, TechNewOrganizationView;
import 'package:flutter_hbb/dolphin/tech_ui/shell.dart';
import 'package:flutter_hbb/dolphin/tech_ui/shell_model.dart';
import 'tech_ui/harness.dart' as h;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

final String? _dir = Platform.environment['DOLPHIN_PREVIEW_DIR'];

Future<void> _loadFonts() async {
  final loader = FontLoader(kDolphinFont);
  for (final f in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Vazirmatn-$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();
  // Flutter's icon font, so icons show as icons (the real app bundles it).
  final icons = FontLoader('MaterialIcons');
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? r'E:\devlutter';
  icons.addFont(Future.value(ByteData.view(Uint8List.fromList(File('$sdk/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync()).buffer)));
  await icons.load();
}

Future<void> _shot(WidgetTester tester, String name, Size size, Widget child,
    {ThemeData? theme, Duration wait = const Duration(milliseconds: 300), Future<void> Function()? before}) async {
  await tester.binding.setSurfaceSize(size);
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  final key = GlobalKey();
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? dolphinTheme(ThemeData.light()),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: RepaintBoundary(key: key, child: Scaffold(body: child)),
    ),
  ));
  await tester.pump(wait);
  if (before != null) await before();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Upstream's chat page draws this bubble around each message (the preview has no chat page).
Widget _bubble(Widget child) => Align(
    alignment: Alignment.centerRight,
    child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: DolphinColors.azure, borderRadius: BorderRadius.circular(12)),
        child: child));

/// Plan 19 C3: a made-up desktop with the coloured frame (src/dolphin_frame.rs draws it in the app) and the session
/// window in the bottom corner, above the taskbar.
Widget _desk(Widget session) => Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF2C4A7C), Color(0xFF4F7FBF), Color(0xFF9CC3E8)])),
      child: Stack(children: [
        Positioned(
            left: 60, top: 50, width: 360, height: 250,
            child: Container(decoration: BoxDecoration(color: const Color(0xFFF4F6FA), borderRadius: BorderRadius.circular(4)))),
        const Positioned(left: 0, right: 0, bottom: 0, height: 26, child: ColoredBox(color: Color(0xFF1D2333))),
        Positioned(
          right: 14,
          bottom: 36,
          width: 300,
          height: 380,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 6))]),
            child: session,
          ),
        ),
        // The frame: 5 physical pixels on every edge, in the frame token.
        Positioned.fill(
            child: IgnorePointer(
                child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: DolphinColors.frame, width: 3))))),
      ]),
    );

/// Plan 19 C7: what the tray menu says (src/dolphin_system_core.rs tray_state_line, TRAY_*). The real menu is Windows'
/// own (drawn in Windows' theme); this is a drawing of its items.
Widget _trayMenu() => DolphinLight(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Container(
            width: 250,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: DolphinColors.surface,
              border: Border.all(color: DolphinColors.lineStrong),
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (text, color) in [
                ('● در دسترس — آماده برای پشتیبانی', DolphinColors.muted),
                ('باز کردن دلفین کانکت', DolphinColors.ink),
                ('توقف اشتراک', DolphinColors.ink),
                ('', DolphinColors.line),
                ('بستن کامل', DolphinColors.dangerText),
              ])
                text.isEmpty
                    ? Divider(height: 9, color: color)
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        child: Text(text, style: TextStyle(color: color, fontSize: 13)),
                      ),
            ]),
          ),
        ),
      ),
    );

void main() {
  // Plan 19: the customer window 380 × 580 (C1), the prompt 320 × 520 (C2), the session window 300 × 380 (C3).
  const home = Size(380, 580);
  const homeTall = Size(380, 900);
  const accept = Size(320, 520);
  const session = Size(300, 380);
  final now = DateTime.now();
  // The customer's network box: the state and this PC's IP only (owner 2026-11-13).
  final net = networkRows(server: DolphinServerState.ready, localIp: '192.168.1.24');
  final recent = [RecentSession(now.subtract(const Duration(hours: 3)), 12, 'علی رضایی')];

  testWidgets('write previews', (tester) async {
    await _loadFonts();
    // The network box's soft glow is a real blurred shadow (tests draw shadows solid by default).
    debugDisableShadows = false;
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    Widget share({bool stopped = false}) => DolphinShareView(stopped: stopped, onToggle: noop);

    await _shot(tester, '01-home-ready', homeTall, DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        network: net, recent: recent, version: '2.1.0', onStartHere: noop, onCopyIp: noop, onCopyDownload: noop, onCopyGuide: noop,
        onRequests: noop, onCallback: noop, onHealth: noop, onReport: noop, onScreenshot: noop, share: share(), onSettings: noop,
        onAbout: noop));
    await _shot(tester, '02-home-tech-coming', home, DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        coming: const TechComing('علی رضایی', null), network: net, version: '2.1.0', onHealth: noop, onReport: noop,
        onScreenshot: noop, share: share(), onSettings: noop, onAbout: noop));
    await _shot(tester, '03-home-connected', home, DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        coming: const TechComing('علی رضایی', null), connected: 1, network: net, version: '2.1.0', onHealth: noop,
        onReport: noop, onScreenshot: noop, share: share(), onSettings: noop, onAbout: noop));
    await _shot(tester, '04-home-offline-id-changed', home, DolphinHomeView(
        id: '987654321', state: DolphinServerState.offline, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        idChanged: true, onDismissIdNotice: noop, network: networkRows(server: DolphinServerState.offline, localIp: ''),
        version: '2.1.0', onHealth: noop, share: share(), onSettings: noop, onAbout: noop));
    await _shot(tester, '05-first-run', home, DolphinFirstRunView(id: '123456789', onCopy: noop, onNext: noop));
    await _shot(tester, '06-share-stopped', const Size(380, 110),
        DolphinLight(child: Padding(padding: const EdgeInsets.all(14), child: share(stopped: true))));
    await _shot(tester, '07-close-question', const Size(360, 330), DolphinCloseDialogView(onChoose: (_, __) {}, onCancel: noop));
    await _shot(tester, '08-accept-verified', accept, DolphinAcceptView(
        verdict: const TechVerdict(TechCheck.verified, 'علی رضایی'), peerName: 'علی رضایی', onAccept: (_) {}, onDeny: noop,
        phone: '021-44280505'));
    await _shot(tester, '09-session', session, DolphinSessionView(
        technician: 'علی رضایی', elapsed: const Duration(minutes: 7, seconds: 12), keyboard: true, clipboard: true, file: true,
        onPause: (_) {}, onToggle: (_, __) {}, onEnd: noop, onFrame: (_) {}));
    await _shot(tester, '10-session-paused-input-off', session, DolphinSessionView(
        technician: 'علی رضایی', elapsed: const Duration(minutes: 9), keyboard: false, clipboard: true, file: false, paused: true,
        inputOff: 'علی رضایی خاموش کرد، ۳ دقیقه پیش', onPause: (_) {}, onToggle: (_, __) {}, onEnd: noop, onFrame: (_) {},
        onChat: noop));
    await _shot(tester, '11-ended', session, DolphinEndedView(reason: DolphinEndReason.values.first, onClose: noop));

    // Plan 19: the customer app's new look (C1–C7), light and dark.
    Widget main() => DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        network: net, version: '2.2.0', onHealth: noop, onReport: noop, onScreenshot: noop, share: share(), onSettings: noop,
        onAbout: noop);
    Widget settings() => DolphinCustomerSettingsView(
        askOnClose: true,
        onAskOnClose: (_) {},
        frame: true,
        onFrame: (_) {},
        receiveFolder: r'C:\Users\Ali\Downloads\دریافتی دلفین',
        onOpenFolder: noop,
        theme: DolphinThemeChoice.system,
        onTheme: (_) {},
        updateCheck: DolphinUpdateCheckView(phase: UpdateCheckPhase.idle, onCheck: noop, onUpdate: noop),
        onClose: noop);
    Widget accepting() => DolphinAcceptView(
        verdict: const TechVerdict(TechCheck.verified, 'علی رضایی'), peerName: 'علی رضایی', onAccept: (_) {}, onDeny: noop);
    for (final dark in [false, true]) {
      DolphinCustomerTheme.apply(dark ? DolphinThemeChoice.dark : DolphinThemeChoice.light, platform: Brightness.light);
      final tag = dark ? '-dark' : '';
      await tester.pumpWidget(const SizedBox());
      await _shot(tester, dark ? '101-c1-main-dark' : '100-c1-main-light', home, main());
      await _shot(tester, '102-c2-accept$tag', accept, accepting());
      await _shot(tester, '103-c3-session-frame$tag', const Size(760, 470), _desk(DolphinSessionView(
          technician: 'علی رضایی', elapsed: const Duration(minutes: 7, seconds: 12), keyboard: true, clipboard: true, file: true,
          soundOffered: true, onPause: (_) {}, onToggle: (_, __) {}, onEnd: noop, frame: true, onFrame: (_) {})));
      // As ⚙ opens it: a dialog over the dimmed main window.
      await _shot(tester, '104-c5-settings$tag', home, Container(
          color: Colors.black54,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          child: ClipRRect(borderRadius: BorderRadius.circular(DolphinRadii.card), child: settings())));
      for (final step in [0, 1, 2]) {
        await _shot(tester, '105-c6-firstrun-${step + 1}$tag', home,
            DolphinFirstRunView(id: '123456789', onCopy: noop, onNext: noop, initialStep: step));
      }
      await _shot(tester, '106-c7-tray$tag', const Size(300, 230), _trayMenu());
    }
    DolphinCustomerTheme.reset();
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }, skip: _dir == null);

  // Plan 18 Phase 3: the technician's pieces, light and dark (DD-53).
  testWidgets('write technician previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    const screens = [
      DolphinScreen(x: 0, y: 0, width: 1920, height: 1080, pixelWidth: 1920, pixelHeight: 1080),
      DolphinScreen(x: 1920, y: 120, width: 1366, height: 768, pixelWidth: 1366, pixelHeight: 768),
    ];
    for (final dark in [false, true]) {
      final theme = DolphinTechTheme.dataFor(dark ? Brightness.dark : Brightness.light);
      final tag = dark ? 'dark' : 'light';
      await _shot(tester, '20-toolbar-$tag', const Size(1000, 64), DolphinSessionBar(
          state: const DolphinBarState(latencyMs: 45, direct: false, screens: 2, canFollow: true),
          axis: Axis.horizontal, onCtrlAltDel: noop, onLock: noop, onFiles: noop, onViewOnly: noop, onMyCursor: noop,
          onFollow: noop, onNoPicture: noop, onCollapse: noop, onScreenshot: noop, onKeyboardLayout: noop), theme: theme);
      await _shot(tester, '21-monitors-$tag', const Size(360, 240),
          Center(child: DolphinMonitorPicker(screens: screens, current: 0, primary: 0, onPick: (_) {})), theme: theme);
      await _shot(tester, '22-no-picture-$tag', const Size(440, 300),
          Center(child: DolphinNoPictureHelp(canCtrlAltDel: true, installed: true, onCtrlAltDel: noop, onWait: noop, onDisconnect: noop)),
          theme: theme);
      // The technician window's top row with the app's own name (owner 2026-11-13); Plan 19's native header.
      final search = TextEditingController();
      final idField = TextEditingController();
      final focus = FocusNode();
      await _shot(tester, '28-tech-header-$tag', const Size(1120, 56), TechHeader(
          myId: '287654321', staffName: 'علی رضایی', search: search, searchFocus: focus, onSearch: (_) {}, idField: idField,
          onConnect: noop, onDemo: noop, unread: 2, onBell: noop, themeMode: ThemeMode.system, onThemeMode: (_) {},
          onSettings: noop, onCopyId: noop, onSignOut: noop),
          theme: theme);
      await tester.pumpWidget(const SizedBox());
      search.dispose();
      idField.dispose();
      focus.dispose();
    }
    final t = DateTime(2026, 11, 13, 10, 30);
    await _shot(tester, '23-chat', const Size(360, 320), DolphinChatFrame(empty: false, child: ListView(padding: const EdgeInsets.all(8), children: [
      _bubble(DolphinChatText(text: 'سلام، برنامه‌ی حسابداری باز نمی‌شود', at: t)),
      _bubble(DolphinChatText(text: r'C:\Program Files\Dolphin\MS.exe', at: t.add(const Duration(minutes: 1)))),
      _bubble(DolphinChatText(text: 'الان بررسی می‌کنم', at: t.add(const Duration(minutes: 2)))),
    ])));
    await _shot(tester, '24-chat-empty', const Size(360, 200), DolphinChatFrame(empty: true, child: const SizedBox.expand()));
    var calls = 0;
    final start = DateTime(2026, 11, 13, 10, 0);
    await _shot(tester, '25-no-answer', const Size(380, 220),
        Center(child: DolphinWaitAccept(now: () => calls++ < 2 ? start : start.add(const Duration(seconds: 75)))),
        wait: const Duration(milliseconds: 1500));
    await _shot(tester, '26-signin-expired', const Size(400, 360), DolphinSignInExpired(onSignIn: noop));
    await _shot(tester, '27-side-strip', const Size(80, 200),
        Center(child: DolphinSideStrip(open: true, onToggle: noop, onScreenshot: noop, onKeyboard: (_) {})));
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);
  // Plan 18 Phase 4: health check, report, screenshot, stopped service, no monitor (customer x64).
  testWidgets('write phase 4 previews', (tester) async {
    await _loadFonts();
    // Real soft shadows under the dialogs (tests draw them solid by default).
    debugDisableShadows = false;
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    // As showDolphinPanel draws it: the light theme, over the dimmed window.
    Widget dialog(Widget child) => Container(
        color: Colors.black54,
        child: DolphinLight(
            paint: false,
            child: Center(
                child: Dialog(
                    insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 340), child: child)))));
    final checks = [
      serviceItem(installed: true, state: ServiceState.stopped, stopOption: false),
      registeredItem(true),
      dnsItem('remote.dolphindev.ir', isIp: false, addresses: ['185.143.233.133']),
      portItem('سرور دلفین', 21116, true),
      portItem('رله‌ی دلفین', 21117, false),
      portItem('پورتال دلفین', 443, true),
      diskItem(const []),
      displayItem(headless: false, installed: true, windowsBuild: 19045),
    ];
    await _shot(tester, '30-health-check', home, dialog(DolphinHealthView(
        items: checks, onFix: (_) {}, onSave: noop, onAgain: noop, onClose: noop,
        saved: 'گزارش روی دسکتاپ ذخیره شد:\n${healthReportName(DateTime(2026, 11, 13, 10, 30))}')));
    final note = TextEditingController(text: 'برنامه‌ی حسابداری باز نمی‌شود');
    await _shot(tester, '31-report-sent', home, dialog(DolphinUploadPanel(
        kind: UploadKind.diagnostics, phase: UploadPhase.done, note: note, onSend: noop, onClose: noop,
        message: uploadAnswer(200, '{"ok":true}').text)));
    // A made-up desktop: a taskbar and two windows.
    final screen = img.Image(width: 1280, height: 720)..clear(img.ColorRgb8(36, 99, 160));
    img.fillRect(screen, x1: 0, y1: 680, x2: 1280, y2: 720, color: img.ColorRgb8(30, 30, 40));
    img.fillRect(screen, x1: 120, y1: 90, x2: 760, y2: 520, color: img.ColorRgb8(245, 245, 245));
    img.fillRect(screen, x1: 120, y1: 90, x2: 760, y2: 120, color: img.ColorRgb8(20, 98, 224));
    img.fillRect(screen, x1: 640, y1: 260, x2: 1100, y2: 560, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(screen, x1: 660, y1: 300, x2: 1080, y2: 330, color: img.ColorRgb8(208, 60, 78));
    final png = Uint8List.fromList(img.encodePng(screen));
    // Decode it before the shot: a test frame does not wait for image codecs.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final ctx = tester.element(find.byType(SizedBox));
    await tester.runAsync(() => precacheImage(MemoryImage(png), ctx));
    await _shot(tester, '32-screenshot-confirm', home, dialog(DolphinUploadPanel(
        kind: UploadKind.screenshot, phase: UploadPhase.ready, note: TextEditingController(), png: png, onSend: noop, onClose: noop)));
    await _shot(tester, '33-service-stopped', home, DolphinHomeView(
        id: '123456789', state: DolphinServerState.stopped, onCopy: noop, onStartService: noop, phone: '021-44280505',
        siteLabel: 'support.dolphindev.ir', network: networkRows(server: DolphinServerState.stopped, localIp: '192.168.1.24'),
        version: '2.1.0'));
    await _shot(tester, '34-virtual-display', home, DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        headlessFix: headlessFix(installed: false, windowsBuild: 19045), network: net, version: '2.1.0'));
    await _shot(tester, '35-home-support-tools', homeTall, DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        network: net, version: '2.1.0', onHealth: noop, onReport: noop, onScreenshot: noop, onStartHere: noop,
        onCopyDownload: noop, onCopyGuide: noop, onRequests: noop));
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }, skip: _dir == null);

  // Plan 18 Phase 4: «بررسی نسخه‌ی تازه» (DD-20) and the remote printer (DD-41).
  testWidgets('write install and update previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    Widget about(Widget row) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const DolphinAboutHeading(version: '2.0.0'),
          const SizedBox(height: 8),
          row,
        ]));
    await _shot(tester, '40-update-check', const Size(360, 200),
        about(DolphinUpdateCheckView(phase: UpdateCheckPhase.latest, onCheck: noop, onUpdate: noop)));
    await _shot(tester, '41-update-found', const Size(360, 200),
        about(DolphinUpdateCheckView(phase: UpdateCheckPhase.found, version: '2.1.0', onCheck: noop, onUpdate: noop)));
    await _shot(tester, '42-printer', const Size(360, 260), Padding(
        padding: const EdgeInsets.all(16),
        child: DolphinPrinterCard(
            ui: PrinterUi.printerMissing, mode: SwitchMode.available, printerName: 'DolphinConnect Printer', on: true,
            onInstall: noop, onChanged: (_) {})));
    final found = ManualUpdateCheck.fromJson('{"state":"update","version":"2.1.0","lead":"",'
        '"phone":"اگر درست نشد با پشتیبانی دلفین تماس بگیرید: ۰۲۱-۴۴۲۸۰۵۰۵","downloadPage":"https://support.dolphindev.ir/download"}');
    await _shot(tester, '43-update-dialog', const Size(460, 260), DolphinUpdateView(
        check: found.screen,
        progress: const DolphinUpdateProgress(state: 'downloading', percent: 40, text: '۹٫۸ از ۲۴٫۶ مگابایت'),
        currentVersion: '2.1.0-rc.1', framed: false,
        onRetry: noop, onDownloadPage: noop, onClose: noop, onContinue: noop));
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);
  // Plan 19: the update popup at every start (customer required, technician «به‌روزرسانی» / «بعداً») and a portal theme.
  testWidgets('write plan 19 previews', (tester) async {
    await _loadFonts();
    debugDisableShadows = false;
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    const customer = DolphinUpdateCheck(
        state: 'update',
        version: '2.1.0',
        lead: 'نسخه‌ی ۲.۱.۰ آماده است. پیش از باز شدن برنامه، نسخه‌ی تازه دریافت و جایگزین می‌شود.',
        phone: 'اگر درست نشد با پشتیبانی دلفین تماس بگیرید: ۰۲۱-۴۴۲۸۰۵۰۵');
    await _shot(tester, '80-update-popup-customer', const Size(500, 440), DolphinUpdateView(
        check: customer,
        progress: const DolphinUpdateProgress(state: 'downloading', percent: 48, text: '۱۲٫۰ از ۲۴٫۶ مگابایت'),
        currentVersion: '2.1.0-rc.1',
        onRetry: noop, onDownloadPage: noop, onClose: noop, onContinue: noop));
    const tech = DolphinUpdateCheck(
        state: 'manual',
        version: '2.1.0',
        lead: 'نسخه‌ی ۲.۱.۰ برنامه‌ی کارشناس آماده است. آن را از پنل دلفین دریافت کنید و به جای این برنامه اجرا کنید.',
        downloadPage: 'https://support.dolphindev.ir/staff/me');
    for (final (name, b) in [('81-update-popup-tech', Brightness.light), ('81-update-popup-tech-dark', Brightness.dark)]) {
      await tester.pumpWidget(const SizedBox()); // a new MaterialApp theme, not an animated change
      await _shot(tester, name, const Size(560, 360), Container(
          color: Colors.black.withOpacity(0.35),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: DolphinTechUpdatePopupView(check: tech, currentVersion: '2.1.0-rc.1', onUpdate: noop, onLater: noop)),
          theme: DolphinTechTheme.dataFor(b));
    }
    // A portal theme (`dolphin-theme`): green brand, smaller radii; the same customer home as 01.
    await tester.pumpWidget(const SizedBox());
    expect(applyThemeOverrides('{"v":1,"light":{"primary":"#0F5132","primaryText":"#0F5132","background":"#F4F8F5",'
            '"surfaceAlt":"#E6F2EA","accent":"#198754","success":"#0F5132","radius":6,"radiusLarge":10}}'),
        ThemeOverrideResult.applied);
    final now = DateTime.now();
    await _shot(tester, '82-theme-override', const Size(380, 900), DolphinHomeView(
        id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505', siteLabel: 'support.dolphindev.ir',
        network: networkRows(server: DolphinServerState.ready, localIp: '192.168.1.24'),
        recent: [RecentSession(now.subtract(const Duration(hours: 3)), 12, 'علی رضایی')],
        version: '2.1.0', onStartHere: noop, onCopyIp: noop, onCopyDownload: noop, onCopyGuide: noop,
        onRequests: noop, onCallback: noop));
    applyThemeOverrides(null);
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }, skip: _dir == null);
  // Plan 18 Phase 5 (DD-11): Safe Mode restart and return.
  testWidgets('write safe mode previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    final tech = DolphinTechTheme.dataFor(Brightness.light);
    Widget dialog(Widget child) => Center(
        child: Card(margin: const EdgeInsets.all(16), child: Padding(padding: const EdgeInsets.all(20), child: child)));
    await _shot(tester, '60-safe-mode-ask-tech', const Size(480, 300),
        dialog(DolphinSafeModeAskView(kind: DolphinRestartKind.safe, onConfirm: noop, onCancel: noop)), theme: tech);
    await _shot(tester, '61-safe-mode-notice', const Size(300, 380),
        DolphinRestartNoticeView(kind: DolphinRestartKind.safe, secondsLeft: 14, onCancel: noop));
    await _shot(tester, '62-safe-mode-banner', const Size(340, 520), Column(children: [
      DolphinSafeModeBanner(onReturn: noop),
      Expanded(child: DolphinHomeView(
          id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505',
          siteLabel: 'support.dolphindev.ir', network: networkRows(server: DolphinServerState.ready, localIp: '192.168.1.24'),
          version: '2.1.0')),
    ]));
    await _shot(tester, '63-safe-mode-answer-tech', const Size(480, 220), dialog(DolphinSafeModeAnswerView(
        answer: SafeModeAnswer(SafeModeTone.ok, safeModeAnswerFromMsgBox(kDolphinSafeModeKey, 'restarting-safe',
            'رایانه‌ی مشتری در حالت امن (با شبکه) دوباره راه‌اندازی می‌شود. پس از ورود مشتری به ویندوز، دلفین کانکت خودش باز می‌شود؛ آن وقت دوباره وصل شوید.')!.text),
        onClose: noop)), theme: tech);
    await _shot(tester, '64-safe-mode-return-confirm', const Size(340, 240),
        Center(child: DolphinSafeModeReturnConfirm(onConfirm: noop, onCancel: noop)));
    await _shot(tester, '65-safe-mode-notice-normal-zero', const Size(300, 380),
        DolphinRestartNoticeView(kind: DolphinRestartKind.normal, secondsLeft: 0, onCancel: noop));
    await _shot(tester, '66-toolbar-safe-mode', const Size(1000, 64), DolphinSessionBar(
        state: const DolphinBarState(latencyMs: 45, direct: true), onCtrlAltDel: noop, onLock: noop, onFiles: noop,
        onViewOnly: noop, onMyCursor: noop, onNoPicture: noop, onScreenshot: noop, onKeyboardLayout: noop,
        safeMode: DolphinRestartKind.normal, onSafeMode: (_) {}), theme: tech);
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);
  // Plan 18 Phase 6 (DD-31): «صدای رایانه‌ی مشتری» on the technician's toolbar.
  testWidgets('write phase 6 previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    final tech = DolphinTechTheme.dataFor(Brightness.light);
    for (final (name, sound) in [
      ('70-toolbar-sound-off', DolphinSound.off),
      ('71-toolbar-sound-on', DolphinSound.on),
      ('72-sound-not-offered', DolphinSound.notOffered),
    ]) {
      await _shot(tester, name, const Size(1000, 64), DolphinSessionBar(
          state: const DolphinBarState(latencyMs: 45, direct: true), onCtrlAltDel: noop, onLock: noop, onFiles: noop,
          onViewOnly: noop, onMyCursor: noop, onNoPicture: noop, onScreenshot: noop, onKeyboardLayout: noop,
          sound: sound, onSound: noop), theme: tech);
    }
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);
  // Plan 19 (D1–D2): «ارائه دمو».
  testWidgets('write demo previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    final tech = DolphinTechTheme.dataFor(Brightness.light);
    Widget dialog(Widget child) => Center(
        child: Card(margin: const EdgeInsets.all(16), child: Padding(padding: const EdgeInsets.all(20), child: child)));
    await _shot(tester, '90-demo-tech-confirm', const Size(440, 300), dialog(DolphinDemoConfirmView(
        peerName: 'PC-RECEPTION', allScreens: false, onAllScreens: (_) {}, onStart: noop, onCancel: noop)), theme: tech);
    await _shot(tester, '91-demo-tech-bar', const Size(560, 44),
        DolphinDemoBar(peerName: 'PC-RECEPTION', elapsed: const Duration(minutes: 2, seconds: 14), onEnd: noop));
    await _shot(tester, '92-demo-customer-ask', const Size(300, 380), DolphinDemoAskView(
        technician: 'علی رضایی', canSee: true, secondsLeft: 52, phone: '021-44280505', onSee: noop, onNo: noop));
    // The window's own title bar is drawn by Windows; here a plain strip stands in for it, the picture a gradient.
    await _shot(tester, '93-demo-customer-window', const Size(640, 420), Column(children: [
      Container(
          height: 30,
          color: const Color(0xFFF0F4FB),
          alignment: Alignment.center,
          child: Text(demoWindowTitle('علی رضایی'),
              style: TextStyle(fontFamily: kDolphinFont, fontSize: 12, color: DolphinColors.muted))),
      Expanded(
          child: Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF2C4A7C), Color(0xFF4F7FBF), Color(0xFF9CC3E8)])))),
      DolphinDemoWindowBar(title: demoWindowTitle('علی رضایی'), screens: 2, current: 0, onScreen: (_) {}, onEnd: noop),
    ]));
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);

  // Plan 19 (T1–T7): the native technician window at its default 1120 × 720, with the sample data of the tests.
  testWidgets('write native technician previews', (tester) async {
    await _loadFonts();
    // Soft shadows under the bell list and the notice, as on screen (tests draw them solid by default).
    debugDisableShadows = false;
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    const win = Size(1120, 720);
    final light = DolphinTechTheme.dataFor(Brightness.light);
    final dark = DolphinTechTheme.dataFor(Brightness.dark);

    Future<TechShellModel> model({h.FakePortal? portal, bool signedIn = true, h.FakePlatform? platform, String view = 'tiles'}) async {
      late TechShellModel m;
      await tester.runAsync(() async {
        final s = h.servicesOn(portal ?? h.samplePortal(),
            launcher: h.RecLauncher(),
            prefs: MemoryPrefs({'dolphin-tech-view': view}));
        if (signedIn) {
          await h.signIn(s);
        } else {
          await s.session.load();
        }
        m = TechShellModel(s, platform ?? h.FakePlatform(), prompts: h.AnswerPrompts());
        if (signedIn) {
          await m.start();
          await h.drain(30);
        }
      });
      return m;
    }

    Future<void> done(TechShellModel m) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() => h.shutDown(m));
    }

    h.FakePlatform withSession() {
      final p = h.FakePlatform();
      p.sessions.update(['194052361'], DateTime.now().subtract(const Duration(minutes: 7, seconds: 12)));
      return p;
    }

    for (final (name, theme) in [('110-t1-tiles-light', light), ('111-t1-tiles-dark', dark)]) {
      final m = await model(platform: withSession());
      await _shot(tester, name, win, TechShell(model: m), theme: theme);
      await done(m);
    }

    var m = await model(platform: withSession(), view: 'list');
    await _shot(tester, '112-t1-list-light', win, TechShell(model: m), theme: light);
    await done(m);

    final cardPortal = h.samplePortal();
    cardPortal.on('GET /computers/pc-1', (_) => h.detailJson(h.samplePcs.first, call: h.callJson2(live: true)));
    m = await model(portal: cardPortal, platform: withSession());
    m.openCard('pc-1');
    await tester.runAsync(() => h.drain(30));
    await _shot(tester, '113-t2-card', win, TechShell(model: m), theme: light);
    await done(m);

    m = await model();
    m.go(TechSection.requests);
    await tester.runAsync(() => h.drain(30));
    await _shot(tester, '114-t3-requests', win, TechShell(model: m), theme: light);
    await done(m);

    final notePortal = h.samplePortal();
    notePortal.onSeq('GET /notifications', [
      (_) => [
            h.note('n0', 'request', 'درخواست تازه در صف', 'نصب نسخه‌ی تازه · نیک‌خودرو', ago: const Duration(hours: 1)),
            h.note('n1', 'request', 'درخواست فوری در صف', 'پارس‌کار: چاپگر حسابداری کار نمی‌کند',
                ago: const Duration(minutes: 3)),
          ],
      (_) => [h.note('n2', 'callback', '«با من تماس بگیرید»', 'ACC-02 · پارس‌کار — «برنامه باز نمی‌شود»', deviceId: 'pc-2')],
    ]);
    m = await model(portal: notePortal);
    await tester.runAsync(() async {
      await m.services.poller.poll();
      await h.drain(30);
    });
    m.toggleBell();
    await _shot(tester, '115-t4-notifications', win, TechShell(model: m), theme: light);
    // The toast shows when the bell is closed.
    m.closeBell();
    await tester.pump();
    await done(m);

    final offPortal = h.samplePortal();
    m = await model(portal: offPortal);
    offPortal.on('GET /computers', (_) => throw const SocketException('refused'));
    await tester.runAsync(() => m.dashboard.load());
    await _shot(tester, '116-t5-offline', win, TechShell(model: m), theme: light);
    await done(m);

    m = await model();
    m.go(TechSection.settings);
    await _shot(tester, '117-t6-settings', win, TechShell(model: m), theme: light);
    await done(m);

    await _shot(tester, '118-t7-stages', const Size(520, 560), Column(children: [
      Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(18), child: DolphinWaitingForPicture(
          waiting: const Text('وصل شد؛ در انتظار تصویر…'), peer: 'PC-RECEPTION', canCtrlAltDel: true, onCtrlAltDel: noop,
          onDisconnect: noop))),
      Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(18), child: DolphinSlowPicture(
          peer: 'PC-RECEPTION', canCtrlAltDel: true, onCtrlAltDel: noop, onKeepWaiting: noop, onDisconnect: noop))),
    ]), theme: light);

    m = await model(signedIn: false);
    await _shot(tester, '119-signin', win, TechShell(model: m), theme: light);
    await done(m);

    await _shot(tester, '120-end-of-call', const Size(520, 360), Center(child: TechEndOfCallView(
        pcName: 'PC-RECEPTION',
        reasons: const [CallReason('install', 'نصب برنامه'), CallReason('error', 'رفع خطا'), CallReason('training', 'آموزش'),
          CallReason('update', 'به‌روزرسانی')],
        initialReasonId: 'install',
        onEnd: (_, __) async => true,
        onLater: noop)), theme: light);
    // 2026-11-16: «سازمان تازه» (admin), its form, and the folding «اجازه‌های مشتری» strip.
    final adminPortal = h.samplePortal();
    adminPortal.on('POST /login', (_) => {
          'token': 'tok-secret-123',
          'expiresAt': DateTime.now().add(const Duration(hours: 8)).toUtc().toIso8601String(),
          'staff': {'id': 's2', 'name': 'مدیر دلفین', 'role': 'admin', 'rustdeskId': '287654321'},
        });
    adminPortal.on('GET /organizations/${h.orgGardesh['id']}', (_) => {
          'organization': {...h.orgGardesh, 'dealerCode': '1201', 'consentMode': 'click', 'active': true, 'fixedPassword': true,
            'city': 'تهران', 'phones': '021-88001122', 'contactName': 'آقای محمدی'},
          'customers': [
            {'id': 'c1', 'name': 'نمایندگی گردش‌کار', 'phone': null, 'active': true}
          ],
        });
    m = await model(portal: adminPortal);
    m.go(TechSection.organizations);
    await tester.runAsync(() async {
      await h.drain(30);
      await m.organizations.open(h.orgGardesh['id']!);
    });
    await _shot(tester, '121-orgs-admin', win, TechShell(model: m), theme: light);
    await done(m);

    for (final (name, theme) in [('140-states-tiles-light', light), ('141-states-tiles-dark', dark)]) {
      final statesPortal = h.samplePortal();
      statesPortal.on('GET /computers', (_) => h.computersPage([
            h.samplePcs[0],
            {...h.samplePcs[2], 'shareStopped': true},
            {...h.samplePcs[4], 'online': false, 'appClosed': true},
            h.samplePcs[6],
          ]));
      m = await model(portal: statesPortal);
      await _shot(tester, name, win, TechShell(model: m), theme: theme);
      await done(m);
      m = await model(portal: statesPortal, view: 'list');
      await _shot(tester, name.replaceAll('tiles', 'list'), win, TechShell(model: m), theme: theme);
      await done(m);
    }

    const addOrg = OrganizationDetail(
        OrganizationRow(
            id: '11111111-1111-4111-8111-111111111111',
            name: 'نمایندگی گردش‌کار',
            color: '#1d4ed8',
            consentMode: ConsentMode.click,
            active: true),
        customers: []);
    for (final (name, theme, org) in [
      ('142-add-pc-choose-org-light', light, null),
      ('143-add-pc-choose-org-dark', dark, null),
      ('144-add-pc-from-org-light', light, addOrg),
    ]) {
      await _shot(
          tester,
          name,
          const Size(560, 760),
          Center(
              child: TechAddPcView(
                  organization: org,
                  initialId: org == null ? '876543210' : '',
                  newPcs: const [NewPc('876543210', 'LAPTOP-NEW'), NewPc('765432198', null)],
                  searchOrganizations: (_) async => const [
                        OrganizationRow(
                            id: 'o1',
                            name: 'نمایندگی گردش‌کار',
                            color: '#1d4ed8',
                            consentMode: ConsentMode.click,
                            active: true,
                            city: 'تهران'),
                      ],
                  loadOrganization: (_) async => addOrg,
                  onAdd: (_, __, ___, ____) async => null,
                  onCancel: () {})),
          // Past the theme change's own animation, so a dark frame is not caught half way from the light one.
          theme: theme,
          before: () async {
            await tester.pump(const Duration(seconds: 1));
            await tester.pump(const Duration(seconds: 1));
          });
    }

    for (final (name, theme) in [('122-new-org-light', light), ('123-new-org-dark', dark)]) {
      await _shot(tester, name, const Size(560, 760), Center(child: TechNewOrganizationView(
          makePassword: () => 'Kp7mWq3xRt9a', onCopy: (_) async {}, onCancel: noop, onCreate: (_) async => null)),
          theme: theme, before: () async {
        await tester.enterText(find.byKey(const ValueKey('neworg-name')), 'نمایندگی کرج');
        await tester.enterText(find.byKey(const ValueKey('neworg-dealer')), '1410');
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('neworg-generate')));
        await tester.pump();
      });
    }

    Widget picture(Widget strip) => Stack(children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xFF2B3A4A))),
          strip,
        ]);
    await _shot(tester, '124-perm-strip-open', const Size(760, 160),
        picture(const DolphinPermissionStrip(permissions: {'clipboard': false})));
    await _shot(tester, '125-perm-strip-folded', const Size(760, 160),
        picture(const DolphinPermissionStrip(permissions: {'clipboard': false}, initiallyFolded: true)));
    await _shot(tester, '126-perm-strip-folded-all-on', const Size(760, 160),
        picture(const DolphinPermissionStrip(permissions: {}, initiallyFolded: true)));
    await _shot(tester, '127-perm-strip-moved-left', const Size(760, 160),
        picture(const DolphinPermissionStrip(permissions: {'file': false}, initialX: -1)));

    m = await model(platform: h.FakePlatform()..installable = true);
    await _shot(tester, '128-install-offer', win, TechShell(model: m), theme: light);
    await done(m);

    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }, skip: _dir == null);

  // Plan 19 C4: «درخواست‌ها و پیام‌ها» native, 460 × 640, light and dark.
  testWidgets('write C4 previews', (tester) async {
    await _loadFonts();
    Directory(_dir!).createSync(recursive: true);
    void noop() {}
    const win = Size(460, 640);
    final now = DateTime.now();
    final customer = CustomerInfo(
        id: 'c1', name: 'پذیرش پارس‌کار', username: 'parskar.reception', organizationId: 'o1', organizationName: 'پارس‌کار');
    final rows = [
      CustomerRequestRow(
          id: 'r1', number: 124, subject: 'چاپگر حسابداری کار نمی‌کند', product: 'نرم‌افزار حسابداری', status: 'claimed',
          updatedAt: now.subtract(const Duration(minutes: 20)), unread: true,
          lastMessage: LastMessage(true, 'علی رضایی', 'ساعت ۱۱ وصل می‌شوم، برنامه باز باشد.', now.subtract(const Duration(minutes: 20)))),
      CustomerRequestRow(
          id: 'r2', number: 119, subject: 'نصب نسخه‌ی تازه', product: 'فروشگاهی', status: 'submitted',
          updatedAt: now.subtract(const Duration(days: 1))),
      CustomerRequestRow(
          id: 'r3', number: 117, subject: 'گزارش فروش ماهانه خالی می‌آید و دکمه‌ی چاپ هم کار نمی‌کند', status: 'in_session',
          updatedAt: now.subtract(const Duration(hours: 2)),
          lastMessage: LastMessage(false, 'پذیرش', 'برنامه باز است.', now.subtract(const Duration(hours: 2)))),
    ];
    final detail = CustomerRequestDetail(
      row: rows.first,
      description: 'از صبح فاکتورها چاپ نمی‌شوند.',
      connect: const ConnectInfo(show: true, technicianName: 'علی رضایی', codeMode: true, codeState: CodeState.waiting),
      messages: [
        RequestMessage('m1', false, 'پذیرش', 'از صبح فاکتورها چاپ نمی‌شوند.', now.subtract(const Duration(minutes: 64))),
        RequestMessage('m2', true, 'علی رضایی', 'ساعت ۱۱ وصل می‌شوم، برنامه باز باشد.', now.subtract(const Duration(minutes: 20))),
      ],
      files: [RequestFile('f1', 'invoice-error.png', 284000, now.subtract(const Duration(minutes: 60)), true)],
    );
    final empty = TextEditingController();
    for (final dark in [false, true]) {
      DolphinCustomerTheme.apply(dark ? DolphinThemeChoice.dark : DolphinThemeChoice.light, platform: Brightness.light);
      final tag = dark ? '-dark' : '';
      await tester.pumpWidget(const SizedBox());
      await _shot(tester, '130-c4-signin$tag', win, CustomerSignInView(
          username: TextEditingController(text: 'parskar.reception'), password: TextEditingController(text: 'password1'),
          phone: '021-44280505', onSubmit: noop, onBack: noop));
      await _shot(tester, '131-c4-list$tag', win, CustomerListView(
          customer: customer, scope: CustomerScope.open, rows: rows, openCount: 3, now: now, onScope: (_) {}, onOpen: (_) {},
          onNew: noop, onAccount: (_) {}, onBack: noop));
      await _shot(tester, '132-c4-new$tag', win, CustomerNewRequestView(
          products: const [Product('p1', 'نرم‌افزار حسابداری'), Product('p2', 'فروشگاهی')], productId: 'p1',
          subject: TextEditingController(text: 'چاپگر حسابداری کار نمی‌کند'),
          description: TextEditingController(text: 'از صبح فاکتورها چاپ نمی‌شوند…'), id: '123456789',
          onUrgent: (_) {}, onScreenshot: (_) {}, onProduct: (_) {}, onSend: noop, onCancel: noop));
      await _shot(tester, '133-c4-request$tag', win, CustomerRequestView(
          detail: detail, now: now, message: empty, onBack: noop, onAllow: noop, onEndSession: noop, onSend: noop,
          onAttach: noop, onDownload: (_) {}, onCancelRequest: noop));
      await _shot(tester, '134-c4-account$tag', win, CustomerAccountView(
          customer: customer, current: empty, next: empty, repeat: empty, onSave: noop, onSignOut: noop, onBack: noop));
      await _shot(tester, '135-c4-home-row$tag', const Size(380, 580), DolphinHomeView(
          id: '123456789', state: DolphinServerState.ready, onCopy: noop, phone: '021-44280505',
          siteLabel: 'support.dolphindev.ir', network: net, version: '2.2.0', onHealth: noop, onReport: noop,
          onScreenshot: noop, onRequests: noop, unread: 1, requestsHint: false, onSettings: noop, onAbout: noop));
    }
    // The other states worth a look, light only.
    DolphinCustomerTheme.reset();
    await _shot(tester, '136-c4-request-click-live', win, CustomerRequestView(
        detail: CustomerRequestDetail(
            row: rows[2],
            connect: const ConnectInfo(technicianName: 'علی رضایی', sessionLive: true),
            messages: detail.messages,
            files: const []),
        now: now, message: empty, notice: 'ثبت شد. کارشناس دلفین به‌زودی وصل می‌شود.', noticeTone: NoticeTone.success,
        onBack: noop, onAllow: noop, onEndSession: noop, onSend: noop, onAttach: noop));
    await _shot(tester, '137-c4-account-forced', win, CustomerAccountView(
        customer: customer, forced: true, current: empty, next: empty, repeat: empty, error: 'رمز فعلی درست نیست.',
        onSave: noop, onSignOut: noop));
    await _shot(tester, '138-c4-signin-expired-min', const Size(349, 502), CustomerSignInView(
        username: TextEditingController(), password: TextEditingController(), expired: true,
        error: 'نام کاربری یا رمز درست نیست.', phone: '021-44280505', onSubmit: noop, onBack: noop));
    await _shot(tester, '139-c4-request-min', const Size(349, 502), CustomerRequestView(
        detail: detail, now: now, message: empty, connectedNow: true, onBack: noop, onAllow: noop, onEndSession: noop,
        onSend: noop, onAttach: noop, onDownload: (_) {}, onCancelRequest: noop));
    await tester.pumpWidget(const SizedBox());
  }, skip: _dir == null);
}
