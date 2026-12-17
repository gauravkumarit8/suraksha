/// Phone makers whose battery managers are known to stop background apps.
enum OemGroup { xiaomi, samsung, vivoOppo, generic }

OemGroup oemGroupFor(String manufacturer) {
  final m = manufacturer.toLowerCase();
  if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
    return OemGroup.xiaomi;
  }
  if (m.contains('samsung')) return OemGroup.samsung;
  for (final key in const ['vivo', 'iqoo', 'oppo', 'realme', 'oneplus']) {
    if (m.contains(key)) return OemGroup.vivoOppo;
  }
  return OemGroup.generic;
}
