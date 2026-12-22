import 'data/bus_service.dart';
import 'data/timetable.dart';

/// All interface text. Text that is not on the Teldeniya Bus website was
/// written for this app, so ask a native reader to check the Sinhala and Tamil.
class Strings {
  const Strings._(this.lang, this._text);

  factory Strings.of(AppLang lang) => Strings._(lang, _all[lang]!);

  final AppLang lang;
  final Map<String, String> _text;

  String call(String key) => _text[key] ?? _all[AppLang.en]![key] ?? key;

  String stop(BusStop stop) => _stops[stop]!.of(lang);
  String stopTitle(BusStop stop) =>
      this('stopTitle').replaceAll('{s}', _stops[stop]!.of(lang));
  String stopNameEn(BusStop stop) => _stops[stop]!.en;

  String direction(Direction d) => _directions[d]!.of(lang);
  String towards(Direction d) => this(d == Direction.kandy ? 'toKandy' : 'toMahi');

  String busClass(String code) => this('class_$code');

  String from(String place) => this('from').replaceAll('{x}', place);
  String services(int n) => lang == AppLang.en && n == 1
      ? '1 service'
      : this('services').replaceAll('{n}', '$n');
  String fromTime(String t) => this('fromTime').replaceAll('{t}', t);
  String countFrom(int n, String t) =>
      this('countFrom').replaceAll('{n}', '$n').replaceAll('{t}', t);
  String firstTomorrow(String t) =>
      this('firstTomorrow').replaceAll('{t}', t);
  String timeAt(BusStop stop) =>
      this('timeAt').replaceAll('{s}', _stops[stop]!.of(lang));

  String get diganaNote =>
      this('diganaNote').replaceAll('{m}', '$teldeniyaToDiganaMinutes');

  /// Short wait, such as "10 min" or "1h 25m".
  String wait(int minutes) {
    if (minutes <= 0) return this('dueNow');
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final key = h == 0 ? 'waitM' : (m == 0 ? 'waitH' : 'waitHM');
    return this(key).replaceAll('{h}', '$h').replaceAll('{m}', '$m');
  }

  /// Longer wait for chips, such as "In 10 min" or "Departed".
  String countdown(int minutes) {
    if (minutes < 0) return this('departed');
    if (minutes == 0) return this('dueNow');
    return this('inWait').replaceAll('{w}', wait(minutes));
  }

  static const _stops = {
    BusStop.teldeniya: LocalText('Teldeniya', 'තෙල්දෙණිය', 'தெல்தெனிய'),
    BusStop.digana: LocalText('Digana', 'දිගන', 'திகன'),
  };

  static const _directions = {
    Direction.kandy: LocalText('Kandy', 'මහනුවර', 'கண்டி'),
    Direction.mahi: LocalText('Mahiyangana', 'මහියංගණය', 'மஹியங்கனை'),
  };

  static const _all = <AppLang, Map<String, String>>{
    AppLang.en: {
      'appName': 'My Transport.SL',
      'country': 'SRI LANKA',
      'welcomeLabel': 'LONG DISTANCE TIMETABLE',
      'welcomeTitle': 'Your next bus,\nat a glance.',
      'welcomeBody':
          'See upcoming arrivals and browse the full timetable in either direction.',
      'openTimetable': 'Open timetable',
      'disclaimer': 'Timetable estimates, not live tracking.',
      'stopTitle': '{s} Bus Stop',
      'slTime': 'Sri Lanka time',
      'services': '{n} services',
      'estArrivals': 'EST. ARRIVALS',
      'viewFull': 'View full timetable',
      'timetableOnly': 'Timetable only',
      'timetableOnlyBody': 'Times come from the timetable, not live tracking.',
      'diganaNote':
          'Digana times are estimated from Teldeniya times (about {m} min apart).',
      'home': 'Home',
      'timetable': 'Timetable',
      'now': 'Now',
      'allDay': 'All day',
      'pickTime': 'Pick time',
      'fromTime': 'From {t}',
      'countFrom': '{n} from {t}',
      'published': 'Published time',
      'estimated': 'Estimated time',
      'notLive': 'Scheduled times, not live',
      'notLiveBody': 'The timetable is shown in Sri Lanka time (UTC+05:30).',
      'none': 'No more buses today in this direction.',
      'firstTomorrow': 'First bus tomorrow: {t}',
      'tomorrow': 'Tomorrow',
      'allTimes': 'All times',
      'details': 'Service details',
      'from': 'From {x}',
      'timeAt': 'TIME AT {s}',
      'route': 'Route overview',
      'origin': 'Origin',
      'yourStop': 'Your stop',
      'destination': 'Destination',
      'notTracking': 'Not live tracking',
      'estimateBody': 'This service time is an estimate from the timetable.',
      'publishedBody': 'This is the published time, not a live position.',
      'toKandy': 'Towards Kandy',
      'toMahi': 'Towards Mahiyangana',
      'class_lux': 'Luxury',
      'class_semi': 'Semi',
      'class_norm': 'Normal',
      'class_ctb': 'CTB',
      'departed': 'Departed',
      'dueNow': 'Due now',
      'inWait': 'In {w}',
      'waitM': '{m} min',
      'waitH': '{h}h',
      'waitHM': '{h}h {m}m',
      'language': 'Language',
      'changeStop': 'Change stop',
      'back': 'Back',
    },
    AppLang.si: {
      'country': 'ශ්‍රී ලංකා',
      'welcomeLabel': 'දුර ගමන් බස් කාලසටහන',
      'welcomeTitle': 'ඔබේ ඊළඟ බස් එක\nඑක බැල්මකින්.',
      'welcomeBody': 'ඉදිරියට එන බස් සහ දෙපැත්තේම සම්පූර්ණ කාලසටහන බලන්න.',
      'openTimetable': 'කාලසටහන බලන්න',
      'disclaimer': 'කාලසටහන් ඇස්තමේන්තු පමණි. සජීවී තොරතුරු නොවේ.',
      'stopTitle': '{s} බස් නැවතුම',
      'slTime': 'ශ්‍රී ලංකා වේලාව',
      'services': 'බස් වාර {n}',
      'estArrivals': 'ඇස්තමේන්තුගත',
      'viewFull': 'සම්පූර්ණ කාලසටහන',
      'timetableOnly': 'කාලසටහන පමණි',
      'timetableOnlyBody': 'වේලාවන් කාලසටහනෙනි. සජීවී තොරතුරු නොවේ.',
      'diganaNote':
          'දිගන වේලාවන් තෙල්දෙණිය වේලාවන්ගෙන් ඇස්තමේන්තු කර ඇත (මිනිත්තු {m}ක පමණ වෙනසක්).',
      'home': 'මුල් පිටුව',
      'timetable': 'කාලසටහන',
      'now': 'දැන්',
      'allDay': 'මුළු දිනය',
      'pickTime': 'වේලාව තෝරන්න',
      'fromTime': '{t} සිට',
      'countFrom': '{t} සිට බස් {n}',
      'published': 'ප්‍රකාශිත වේලාව',
      'estimated': 'ඇස්තමේන්තුගත වේලාව',
      'notLive': 'සජීවී තොරතුරු නොවේ',
      'notLiveBody': 'කාලසටහන ශ්‍රී ලංකා වේලාවෙන් (UTC+05:30) පෙන්වයි.',
      'none': 'මෙම දිශාවට අද තවත් බස් නැත.',
      'firstTomorrow': 'හෙට පළමු බස් එක: {t}',
      'tomorrow': 'හෙට',
      'allTimes': 'සියලු වේලා',
      'details': 'බස් විස්තර',
      'from': '{x} සිට',
      'timeAt': '{s} වේලාව',
      'route': 'ගමන් මාර්ගය',
      'origin': 'ආරම්භය',
      'yourStop': 'ඔබේ නැවතුම',
      'destination': 'ගමනාන්තය',
      'notTracking': 'සජීවී තොරතුරු නොවේ',
      'estimateBody': 'මෙය කාලසටහන අනුව ඇස්තමේන්තුගත වේලාවකි.',
      'publishedBody': 'මෙය ප්‍රකාශිත වේලාවයි. සජීවී ස්ථානය නොවේ.',
      'toKandy': 'මහනුවර දෙසට',
      'toMahi': 'මහියංගණය දෙසට',
      'class_lux': 'සුඛෝපභෝගී',
      'class_semi': 'අර්ධ සුඛෝපභෝගී',
      'class_norm': 'සාමාන්‍ය',
      'class_ctb': 'ලංගම',
      'departed': 'පිටත් විය',
      'dueNow': 'දැන්',
      'inWait': 'තව {w}',
      'waitM': 'මිනි. {m}',
      'waitH': 'පැය {h}',
      'waitHM': 'පැය {h} මිනි. {m}',
      'language': 'භාෂාව',
      'changeStop': 'නැවතුම වෙනස් කරන්න',
      'back': 'ආපසු',
    },
    AppLang.ta: {
      'country': 'இலங்கை',
      'welcomeLabel': 'தூர சேவை நேர அட்டவணை',
      'welcomeTitle': 'உங்கள் அடுத்த பேருந்து\nஒரே பார்வையில்.',
      'welcomeBody':
          'வரவிருக்கும் பேருந்துகளையும் இரு திசைகளின் முழு நேர அட்டவணையையும் பாருங்கள்.',
      'openTimetable': 'நேர அட்டவணை',
      'disclaimer': 'அட்டவணை மதிப்பீடுகள் மட்டுமே. நேரலை அல்ல.',
      'stopTitle': '{s} பேருந்து நிறுத்தம்',
      'slTime': 'இலங்கை நேரம்',
      'services': '{n} சேவைகள்',
      'estArrivals': 'மதிப்பீடு',
      'viewFull': 'முழு நேர அட்டவணை',
      'timetableOnly': 'நேர அட்டவணை மட்டும்',
      'timetableOnlyBody': 'நேரங்கள் அட்டவணையிலிருந்து. நேரலை அல்ல.',
      'diganaNote':
          'திகன நேரங்கள் தெல்தெனிய நேரங்களிலிருந்து மதிப்பிடப்பட்டவை (சுமார் {m} நிமிட வித்தியாசம்).',
      'home': 'முகப்பு',
      'timetable': 'நேர அட்டவணை',
      'now': 'இப்போது',
      'allDay': 'முழு நாள்',
      'pickTime': 'நேரம் தேர்வு',
      'fromTime': '{t} முதல்',
      'countFrom': '{t} முதல் {n}',
      'published': 'வெளியிடப்பட்ட நேரம்',
      'estimated': 'மதிப்பிடப்பட்ட நேரம்',
      'notLive': 'அட்டவணை நேரங்கள், நேரலை அல்ல',
      'notLiveBody': 'நேர அட்டவணை இலங்கை நேரத்தில் (UTC+05:30) காட்டப்படுகிறது.',
      'none': 'இந்த திசையில் இன்று மேலும் பேருந்துகள் இல்லை.',
      'firstTomorrow': 'நாளை முதல் பேருந்து: {t}',
      'tomorrow': 'நாளை',
      'allTimes': 'எல்லா நேரங்கள்',
      'details': 'சேவை விவரங்கள்',
      'from': '{x} இலிருந்து',
      'timeAt': '{s} நேரம்',
      'route': 'பயணப் பாதை',
      'origin': 'புறப்படும் இடம்',
      'yourStop': 'உங்கள் நிறுத்தம்',
      'destination': 'சேருமிடம்',
      'notTracking': 'நேரலை அல்ல',
      'estimateBody': 'இது அட்டவணையின்படி மதிப்பிடப்பட்ட நேரம்.',
      'publishedBody': 'இது வெளியிடப்பட்ட நேரம். நேரலை இருப்பிடம் அல்ல.',
      'toKandy': 'கண்டி நோக்கி',
      'toMahi': 'மஹியங்கனை நோக்கி',
      'class_lux': 'சொகுசு',
      'class_semi': 'அரைச் சொகுசு',
      'class_norm': 'சாதாரணம்',
      'class_ctb': 'இ.போ.ச.',
      'departed': 'புறப்பட்டது',
      'dueNow': 'இப்போது',
      'inWait': 'இன்னும் {w}',
      'waitM': '{m} நிமி.',
      'waitH': '{h} மணி',
      'waitHM': '{h} மணி {m} நிமி.',
      'language': 'மொழி',
      'changeStop': 'நிறுத்தத்தை மாற்று',
      'back': 'பின்செல்',
    },
  };
}
