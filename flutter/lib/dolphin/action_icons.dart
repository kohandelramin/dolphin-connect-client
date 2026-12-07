import 'package:flutter/material.dart';

/// docs/design/DESIGN.md «Buttons»: a button is an icon and its words; the same action has the same icon everywhere.
/// First keyword found in the label wins.
const _kActionIcons = <(String, IconData)>[
  ('پایان دمو', Icons.stop_circle_outlined),
  ('پایان تماس', Icons.call_end),
  ('پایان', Icons.power_settings_new),
  ('گرفتن جلسه', Icons.swap_horiz),
  ('برداشتن و تماس', Icons.call),
  ('برداشتن عکس', Icons.delete_outline),
  ('برداشتن درخواست', Icons.back_hand_outlined),
  ('دوباره', Icons.refresh),
  ('بررسی', Icons.refresh),
  ('ادامه', Icons.arrow_back),
  ('بعدی', Icons.arrow_back),
  ('انصراف', Icons.close),
  ('بستن', Icons.close),
  ('لغو', Icons.close),
  ('رد کردن', Icons.skip_previous),
  ('نه', Icons.close),
  ('رد', Icons.close),
  ('بعداً', Icons.schedule),
  ('منتظر', Icons.schedule),
  ('صبر', Icons.schedule),
  ('ورود', Icons.login),
  ('خروج', Icons.logout),
  ('ذخیره', Icons.check),
  ('ثبت رمز', Icons.key),
  ('تغییر رمز', Icons.key),
  ('ثبت', Icons.check),
  ('کپی', Icons.content_copy),
  ('چاپ', Icons.print),
  ('فرستادن', Icons.send),
  ('پیام', Icons.chat_bubble_outline),
  ('صفحه‌ی دانلود', Icons.download),
  ('دریافت', Icons.download),
  ('نصب', Icons.install_desktop),
  ('دمو', Icons.co_present_outlined),
  ('دیدن', Icons.visibility_outlined),
  ('نمایش', Icons.visibility_outlined),
  ('پنهان', Icons.visibility_off_outlined),
  ('تاریخچه', Icons.history),
  ('افزودن', Icons.add),
  ('ساختن رمز', Icons.auto_fix_high),
  ('ساختن', Icons.add),
  ('روشن', Icons.power_settings_new),
  ('خاموش', Icons.power_off),
  ('غیرفعال', Icons.block),
  ('فعال', Icons.check_circle_outline),
  ('کنار گذاشتن', Icons.archive_outlined),
  ('برگرداندن', Icons.restore),
  ('نگه داشتن', Icons.push_pin_outlined),
  ('پیروی', Icons.autorenew),
  ('تغییر', Icons.edit_outlined),
  ('جابه‌جا', Icons.drive_file_move_outline),
  ('جایگزین', Icons.swap_horiz),
  ('سپردن', Icons.person_add_alt),
  ('شروع', Icons.play_arrow),
  ('اتصال', Icons.cast_connected),
  ('وصل', Icons.cast_connected),
  ('اجازه', Icons.check),
  ('پذیرفتن', Icons.check),
  ('تماس', Icons.call),
  ('رایانه', Icons.computer),
  ('پاک', Icons.close),
  ('صفحه‌ی اصلی', Icons.home_outlined),
  ('راهنما', Icons.help_outline),
  ('نسخه', Icons.download),
  ('درخواست', Icons.inbox_outlined),
  ('انتخاب', Icons.check),
  ('باز کردن', Icons.folder_open),
  ('بیشتر', Icons.expand_more),
  ('متوجه', Icons.check),
  ('باشه', Icons.check),
  ('بله', Icons.check),
  ('باز', Icons.open_in_new),
];

IconData? actionIcon(String label) {
  for (final (word, icon) in _kActionIcons) {
    // «رد» and «نه» are whole words; the rest may be part of a longer label.
    if (word.length <= 2 ? label.split(' ').contains(word) : label.contains(word)) return icon;
  }
  return null;
}

/// The icon and the words, as a Material button's child: the button keeps its own type, size and colours.
class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final icon = actionIcon(text);
    if (icon == null) return Text(text);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18),
      const SizedBox(width: 6),
      Flexible(child: Text(text)),
    ]);
  }
}
