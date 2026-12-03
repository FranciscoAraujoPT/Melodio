import 'package:timeago/timeago.dart' as timeago;

/// European Portuguese relative times ("há 2 horas") for chat timestamps.
class PtPtMessages implements timeago.LookupMessages {
  @override
  String prefixAgo() => 'há';
  @override
  String prefixFromNow() => 'daqui a';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
  @override
  String lessThanOneMinute(int seconds) => 'momentos';
  @override
  String aboutAMinute(int minutes) => 'um minuto';
  @override
  String minutes(int minutes) => '$minutes minutos';
  @override
  String aboutAnHour(int minutes) => 'uma hora';
  @override
  String hours(int hours) => '$hours horas';
  @override
  String aDay(int hours) => 'um dia';
  @override
  String days(int days) => '$days dias';
  @override
  String aboutAMonth(int days) => 'um mês';
  @override
  String months(int months) => '$months meses';
  @override
  String aboutAYear(int year) => 'um ano';
  @override
  String years(int years) => '$years anos';
  @override
  String wordSeparator() => ' ';
}

bool _registered = false;

/// Registers the messages once; returns the locale name to use.
String ptTimeagoLocale() {
  if (!_registered) {
    timeago.setLocaleMessages('pt_PT', PtPtMessages());
    _registered = true;
  }
  return 'pt_PT';
}
