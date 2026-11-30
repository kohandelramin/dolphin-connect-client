import 'package:flutter/material.dart';

import '../digits.dart';
import '../tech/api.dart';
import '../tech/repository.dart';
import '../tech/state.dart' show errorText;
import 'widgets.dart';

/// «افزودن رایانه»: adds a PC that has opened Dolphin Connect to an organization, as the organization's page on the
/// portal does. Opened from an organization (it is fixed) or from «تازه باز شده» (the PC is filled in and the
/// organization is chosen here). It never connects to the PC.
class TechAddPcView extends StatefulWidget {
  /// The organization with its customer accounts, when the form is opened from it.
  final OrganizationDetail? organization;

  /// The PC chosen on «تازه باز شده».
  final String initialId;

  /// PCs that opened the app in the last ten minutes and have no organization.
  final List<NewPc> newPcs;

  final Future<List<OrganizationRow>> Function(String query) searchOrganizations;
  final Future<OrganizationDetail> Function(String id) loadOrganization;

  /// Null when it was added (the dialog closes), else the Persian reason shown in the form.
  final Future<String?> Function(String organizationId, String rustdeskId, String label, String? customerUserId) onAdd;
  final VoidCallback onCancel;

  const TechAddPcView(
      {super.key,
      this.organization,
      this.initialId = '',
      this.newPcs = const [],
      required this.searchOrganizations,
      required this.loadOrganization,
      required this.onAdd,
      required this.onCancel});

  @override
  State<TechAddPcView> createState() => _TechAddPcViewState();
}

class _TechAddPcViewState extends State<TechAddPcView> {
  late final _id = TextEditingController(text: widget.initialId);
  final _label = TextEditingController();
  final _search = TextEditingController();
  final _debounce = Debouncer();
  late OrganizationDetail? _org = widget.organization;
  List<OrganizationRow> _found = const [];
  String? _customerId;
  bool _busy = false;
  String? _error;
  int _searches = 0;

  @override
  void initState() {
    super.initState();
    if (widget.organization == null) _find('');
  }

  @override
  void dispose() {
    _debounce.cancel();
    _id.dispose();
    _label.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _find(String query) async {
    final n = ++_searches;
    try {
      final rows = await widget.searchOrganizations(query);
      if (mounted && n == _searches) setState(() => _found = rows);
    } catch (e) {
      if (mounted && n == _searches) setState(() => _error = errorText(e));
    }
  }

  Future<void> _choose(String id) async {
    try {
      final detail = await widget.loadOrganization(id);
      if (!mounted) return;
      setState(() {
        _org = detail;
        _customerId = null;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _submit() async {
    final org = _org;
    if (org == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final problem = await widget.onAdd(org.organization.id, _id.text, _label.text, _customerId);
    if (!mounted) return;
    if (problem != null) {
      setState(() {
        _busy = false;
        _error = problem;
      });
    }
  }

  Widget _title(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4, top: 10),
        child: Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokensOf(context).text)),
      );

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final org = _org;
    final style = TextStyle(color: t.text, fontSize: 13);
    return Container(
      key: const ValueKey('tech-add-pc'),
      width: 460,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: t.surface, border: Border.all(color: t.line), borderRadius: BorderRadius.circular(t.radiusLarge)),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('افزودن رایانه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: t.text)),
          const SizedBox(height: 4),
          const TechHint('دلفین کانکت باید در ده دقیقه‌ی گذشته روی رایانه‌ی مشتری باز بوده باشد.'),
          _title(context, 'شناسه‌ی رایانه'),
          TextField(
            key: const ValueKey('addpc-id'),
            controller: _id,
            enabled: !_busy,
            textDirection: TextDirection.ltr,
            maxLength: 40,
            style: style,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            decoration: techField(context, hint: '123 456 789')
                .copyWith(counterText: '', hintTextDirection: TextDirection.ltr),
          ),
          if (widget.newPcs.isNotEmpty) ...[
            const SizedBox(height: 6),
            const TechHint('تازه باز شده (از مشتری آخر شناسه را بپرسید):'),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in widget.newPcs)
                TechChip(newPcLine(p),
                    key: ValueKey('addpc-new-${p.rustdeskId}'),
                    selected: _id.text == p.rustdeskId,
                    onTap: _busy ? null : () => setState(() => _id.text = p.rustdeskId)),
            ]),
          ],
          _title(context, 'سازمان'),
          if (org != null)
            Row(children: [
              Expanded(child: Text(org.organization.name, style: style.copyWith(fontWeight: FontWeight.w800))),
              if (widget.organization == null)
                TechButton('تغییر', onPressed: _busy ? null : () => setState(() => _org = null)),
            ])
          else ...[
            TextField(
              key: const ValueKey('addpc-org-search'),
              controller: _search,
              style: style,
              onChanged: (v) => _debounce(() => _find(v)),
              decoration: techField(context, hint: 'جستجوی نام، شهر یا کد نمایندگی'),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 170,
              child: _found.isEmpty
                  ? const TechHint('سازمانی پیدا نشد.')
                  : ListView(children: [
                      for (final r in _found)
                        InkWell(
                          key: ValueKey('addpc-org-${r.id}'),
                          onTap: () => _choose(r.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                            child: Text([r.name, if (r.city != null) r.city!].join(' · '), style: style),
                          ),
                        ),
                    ]),
            ),
          ],
          _title(context, 'برچسب (اختیاری)'),
          TextField(
            key: const ValueKey('addpc-label'),
            controller: _label,
            enabled: !_busy,
            maxLength: 60,
            style: style,
            onSubmitted: (_) => _submit(),
            decoration: techField(context, hint: 'مثلاً پذیرش').copyWith(counterText: ''),
          ),
          if (org != null && org.customers.isNotEmpty) ...[
            _title(context, 'رایانه‌ی کدام مشتری؟ (اختیاری)'),
            DropdownButtonFormField<String>(
              key: const ValueKey('addpc-customer'),
              value: _customerId ?? '',
              dropdownColor: t.surface,
              style: style.copyWith(fontFamily: DefaultTextStyle.of(context).style.fontFamily),
              decoration: techField(context),
              items: [
                const DropdownMenuItem(value: '', child: Text('—')),
                for (final c in org.customers) DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: _busy ? null : (v) => setState(() => _customerId = (v ?? '').isEmpty ? null : v),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 12.5, color: t.warning)),
          ],
          const SizedBox(height: 14),
          Row(children: [
            TechButton('افزودن',
                key: const ValueKey('addpc-submit'),
                kind: TechButtonKind.primary,
                onPressed: _busy || org == null || _id.text.trim().isEmpty ? null : _submit),
            const SizedBox(width: 8),
            TechButton('انصراف', onPressed: _busy ? null : widget.onCancel),
          ]),
        ]),
      ),
    );
  }
}

/// «LAPTOP-NEW · آخر شناسه ۲۱۰»: the customer is asked only for the last digits.
String newPcLine(NewPc p) {
  final host = (p.hostname ?? '').trim();
  final id = p.rustdeskId;
  final tail = id.length <= 3 ? id : id.substring(id.length - 3);
  return '${host.isEmpty ? 'بدون نام' : host} · آخر شناسه ${faDigits(tail)}';
}
