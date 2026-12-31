import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const DrinkWaterVoiceApp());
}

class WorldLanguage {
  final String code;
  final String nativeName;
  final String voiceLocale;
  const WorldLanguage(this.code, this.nativeName, this.voiceLocale);
}

const List<WorldLanguage> kWorldLanguages = [
  WorldLanguage('en', 'English', 'en-US'),
  WorldLanguage('pt', 'Português', 'pt-BR'),
  WorldLanguage('es', 'Español', 'es-ES'),
  WorldLanguage('fr', 'Français', 'fr-FR'),
  WorldLanguage('de', 'Deutsch', 'de-DE'),
  WorldLanguage('it', 'Italiano', 'it-IT'),
  WorldLanguage('ru', 'Русский', 'ru-RU'),
  WorldLanguage('ar', 'العربية', 'ar-SA'),
  WorldLanguage('hi', 'हिन्दी', 'hi-IN'),
  WorldLanguage('ja', '日本語', 'ja-JP'),
  WorldLanguage('ko', '한국어', 'ko-KR'),
  WorldLanguage('zh', '中文', 'zh-CN'),
  WorldLanguage('tr', 'Türkçe', 'tr-TR'),
  WorldLanguage('pl', 'Polski', 'pl-PL'),
  WorldLanguage('nl', 'Nederlands', 'nl-NL'),
  WorldLanguage('id', 'Bahasa Indonesia', 'id-ID'),
  WorldLanguage('vi', 'Tiếng Việt', 'vi-VN'),
  WorldLanguage('th', 'ไทย', 'th-TH'),
  WorldLanguage('uk', 'Українська', 'uk-UA'),
  WorldLanguage('ro', 'Română', 'ro-RO'),
  WorldLanguage('sv', 'Svenska', 'sv-SE'),
  WorldLanguage('el', 'Ελληνικά', 'el-GR'),
  WorldLanguage('he', 'עברית', 'he-IL'),
  WorldLanguage('bn', 'বাংলা', 'bn-BD'),
  WorldLanguage('ur', 'اردو', 'ur-PK'),
  WorldLanguage('fa', 'فارسی', 'fa-IR'),
  WorldLanguage('sw', 'Kiswahili', 'sw-KE'),
  WorldLanguage('ms', 'Bahasa Melayu', 'ms-MY'),
  WorldLanguage('cs', 'Čeština', 'cs-CZ'),
  WorldLanguage('hu', 'Magyar', 'hu-HU'),
  WorldLanguage('fi', 'Suomi', 'fi-FI'),
  WorldLanguage('no', 'Norsk', 'no-NO'),
  WorldLanguage('da', 'Dansk', 'da-DK'),
];

class AppTexts {
  static const Map<String, Map<String, String>> _data = {
    'en': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Global human voice alarm that calls your name to drink water',
      'select_lang': 'Choose your language (Screen + Voice)',
      'all_langs': 'All World Languages (33+)',
      'search_lang': 'Search language...',
      'name_label': 'Your name or nickname',
      'weight_label': 'Approximate weight (kg)',
      'voice_lang_btn': 'Voice language',
      'ok': 'OK',
      'privacy': 'Privacy Policy',
      'invalid_input': 'Enter your name and a valid weight (20 to 250 kg).',
      'perm_title': 'Required Permissions',
      'perm_desc': 'Grant these 2 permissions once so the voice alarm rings on time even with screen locked.',
      'perm_notif': '1. Notifications & Alarm Alerts',
      'perm_bat': '2. Unrestricted Battery Usage',
      'grant': 'Allow',
      'granted': 'Allowed',
      'continue': 'Continue',
      'table_title': 'Your Daily Water Guide (World Studies)',
      'good_water': 'Good Amount (30 mL/kg)',
      'optimal_water': 'Optimal Amount (35 mL/kg)',
      'times_day': 'Recommended times per day',
      'study_tip': 'World studies recommend drinking water spread throughout the day (for example, every 30 minutes or 1 hour). Set your alarm times freely below:',
      'health_note': 'General daily wellness reference. Not a substitute for medical advice.',
      'alarm_n': 'Alarm',
      'tap_time': 'Tap to set time',
      'dup_time': 'This time is already set on another alarm.',
      'fill_all_times': 'Please set all alarm times before continuing.',
      'ads_title': 'Activate Alarm Sequence',
      'ads_sub': 'Internet required to load rewarded ads. Once active, alarms work 100% offline.',
      'plan_1': 'Watch 1 ad & activate this alarm sequence',
      'plan_3': 'Watch 3 ads & activate this sequence for 3 days',
      'plan_7': 'Watch 5 ads & activate this sequence for 7 days',
      'edit_times': 'Edit Alarm Times',
      'no_net': 'No internet connection. Connect to load the ad and activate.',
      'ad_loading': 'Loading ad...',
      'next_ad_msg': 'Watch the next ad to activate your alarm cycle',
      'next_ad_btn': 'Next ad',
      'cancel': 'Cancel',
      'active_status': 'Water Voice Alarm Active',
      'next_alarm': 'Next alarm',
      'volume': 'Voice Volume',
      'test_alarm': 'Test Alarm (Melody + Voice)',
      'restart_app': 'Restart',
      'turn_off_all': 'Turn Off Alarm',
      'ringing_title': 'Time to Drink Water!',
      'stop_this_alarm': 'Turn Off Alarm',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Your hydration alarm cycle finished. Tap to reactivate.',
    },
    'pt': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Alarme com voz humana global que chama pelo seu nome para beber água',
      'select_lang': 'Escolha seu idioma (Tela + Voz)',
      'all_langs': 'Todos os Idiomas Mundiais (33+)',
      'search_lang': 'Pesquisar idioma...',
      'name_label': 'Seu nome ou apelido',
      'weight_label': 'Peso aproximado (kg)',
      'voice_lang_btn': 'Idioma da voz',
      'ok': 'OK',
      'privacy': 'Política de Privacidade',
      'invalid_input': 'Digite seu nome e um peso aproximado válido (20 a 250 kg).',
      'perm_title': 'Permissões Necessárias',
      'perm_desc': 'Libere estas 2 permissões uma única vez para o alarme tocar na hora certa mesmo com a tela bloqueada.',
      'perm_notif': '1. Notificações e Alertas de Alarme',
      'perm_bat': '2. Uso Irrestrito de Bateria',
      'grant': 'Permitir',
      'granted': 'Permitido',
      'continue': 'Continuar',
      'table_title': 'Sua Tabela Diária de Água (Estudos Mundiais)',
      'good_water': 'Quantidade Boa (30 mL/kg)',
      'optimal_water': 'Quantidade Ótima (35 mL/kg)',
      'times_day': 'Vezes recomendadas por dia',
      'study_tip': 'Estudos mundiais indicam que você deve beber água distribuída ao longo do dia (por exemplo, de meia em meia hora ou a cada 1 hora). Escolha seus horários livremente abaixo:',
      'health_note': 'Referência geral de bem-estar diário. Não substitui orientação médica.',
      'alarm_n': 'Alarme',
      'tap_time': 'Toque para definir hora',
      'dup_time': 'Esse horário já foi escolhido em outro alarme.',
      'fill_all_times': 'Preencha todos os horários dos alarmes antes de continuar.',
      'ads_title': 'Ativar Sequência de Alarmes',
      'ads_sub': 'Internet obrigatória para carregar os anúncios. Depois de ativado, funciona 100% offline.',
      'plan_1': 'Assista 1 anúncio e ative essa sequência de alarmes',
      'plan_3': 'Assista 3 anúncios e ative essa sequência por 3 dias',
      'plan_7': 'Assista 5 anúncios e ative essa sequência por 7 dias',
      'edit_times': 'Editar Horários dos Alarmes',
      'no_net': 'Sem conexão com a internet. Conecte-se para carregar o anúncio e ativar.',
      'ad_loading': 'Carregando anúncio...',
      'next_ad_msg': 'Assista ao próximo anúncio para ativar seu ciclo de alarmes',
      'next_ad_btn': 'Próximo anúncio',
      'cancel': 'Cancelar',
      'active_status': 'Alarme de Voz Ativo',
      'next_alarm': 'Próximo alarme',
      'volume': 'Volume da Voz',
      'test_alarm': 'Testar Alarme (Toque + Voz)',
      'restart_app': 'Reiniciar',
      'turn_off_all': 'Desligar Alarme',
      'ringing_title': 'Hora de Beber Água!',
      'stop_this_alarm': 'Desligar Alarme',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Seu ciclo de alarmes de água terminou. Toque para reativar.',
    },
    'es': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Alarma con voz humana global que te llama por tu nombre para beber agua',
      'select_lang': 'Elige tu idioma (Pantalla + Voz)',
      'all_langs': 'Todos los Idiomas Mundiales (33+)',
      'search_lang': 'Buscar idioma...',
      'name_label': 'Tu nombre o apodo',
      'weight_label': 'Peso aproximado (kg)',
      'voice_lang_btn': 'Idioma de la voz',
      'ok': 'OK',
      'privacy': 'Política de Privacidad',
      'invalid_input': 'Ingresa tu nombre y un peso aproximado válido (20 a 250 kg).',
      'perm_title': 'Permisos Necesarios',
      'perm_desc': 'Concede estos 2 permisos una sola vez para que la alarma suene puntual incluso con la pantalla bloqueada.',
      'perm_notif': '1. Notificaciones y Alertas de Alarma',
      'perm_bat': '2. Uso Sin Restricciones de Batería',
      'grant': 'Permitir',
      'granted': 'Permitido',
      'continue': 'Continuar',
      'table_title': 'Tu Tabla Diaria de Agua (Estudios Mundiales)',
      'good_water': 'Cantidad Buena (30 mL/kg)',
      'optimal_water': 'Cantidad Óptima (35 mL/kg)',
      'times_day': 'Veces recomendadas al día',
      'study_tip': 'Estudios mundiales indican que debes beber agua repartida durante el día (por ejemplo, cada media hora o cada 1 hora). Elige tus horarios libremente abajo:',
      'health_note': 'Referencia general de bienestar diario. No sustituye consejo médico.',
      'alarm_n': 'Alarma',
      'tap_time': 'Toca para definir hora',
      'dup_time': 'Este horario ya fue elegido en otra alarma.',
      'fill_all_times': 'Completa todos los horarios de las alarmas antes de continuar.',
      'ads_title': 'Activar Secuencia de Alarmas',
      'ads_sub': 'Se requiere internet para cargar los anuncios. Una vez activo, funciona 100% sin conexión.',
      'plan_1': 'Mira 1 anuncio y activa esta secuencia de alarmas',
      'plan_3': 'Mira 3 anuncios y activa esta secuencia por 3 días',
      'plan_7': 'Mira 5 anuncios y activa esta secuencia por 7 días',
      'edit_times': 'Editar Horarios de Alarmas',
      'no_net': 'Sin conexión a internet. Conéctate para cargar el anuncio y activar.',
      'ad_loading': 'Cargando anuncio...',
      'next_ad_msg': 'Mira el siguiente anuncio para activar tu ciclo de alarmas',
      'next_ad_btn': 'Siguiente anuncio',
      'cancel': 'Cancelar',
      'active_status': 'Alarma de Voz Activa',
      'next_alarm': 'Próxima alarma',
      'volume': 'Volumen de Voz',
      'test_alarm': 'Probar Alarma (Tono + Voz)',
      'restart_app': 'Reiniciar',
      'turn_off_all': 'Apagar Alarma',
      'ringing_title': '¡Hora de Beber Agua!',
      'stop_this_alarm': 'Apagar Alarma',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Tu ciclo de alarmas de agua terminó. Toca para reactivar.',
    },
  };
  static const Map<String, Map<String, String>> _extra = {
    'fr': {
      'subtitle': 'Alarme vocale mondiale qui appelle votre nom pour boire de l’eau',
      'select_lang': 'Choisissez votre langue (Écran + Voix)',
      'name_label': 'Votre nom ou surnom',
      'weight_label': 'Poids approximatif (kg)',
      'table_title': 'Votre Guide Quotidien d’Eau (Études Mondiales)',
      'good_water': 'Quantité Bonne (30 mL/kg)',
      'optimal_water': 'Quantité Optimale (35 mL/kg)',
      'times_day': 'Fois recommandées par jour',
      'plan_1': 'Regardez 1 pub et activez cette séquence d’alarmes',
      'plan_3': 'Regardez 3 pubs et activez cette séquence pendant 3 jours',
      'plan_7': 'Regardez 5 pubs et activez cette séquence pendant 7 jours',
      'next_ad_btn': 'Pub suivante',
      'cancel': 'Annuler',
      'restart_app': 'Redémarrer',
      'turn_off_all': 'Éteindre l’alarme',
    },
    'de': {
      'subtitle': 'Weltweiter Sprachalarm, der Ihren Namen zum Wassertrinken ruft',
      'select_lang': 'Wählen Sie Ihre Sprache (Bildschirm + Stimme)',
      'name_label': 'Ihr Name oder Spitzname',
      'weight_label': 'Ungefähres Gewicht (kg)',
      'table_title': 'Ihr Täglicher Wasserplan (Weltweite Studien)',
      'good_water': 'Gute Menge (30 mL/kg)',
      'optimal_water': 'Optimale Menge (35 mL/kg)',
      'times_day': 'Empfohlene Male pro Tag',
      'plan_1': '1 Anzeige ansehen und diese Alarmfolge aktivieren',
      'plan_3': '3 Anzeigen ansehen und diese Folge für 3 Tage aktivieren',
      'plan_7': '5 Anzeigen ansehen und diese Folge für 7 Tage aktivieren',
      'next_ad_btn': 'Nächste Anzeige',
      'cancel': 'Abbrechen',
      'restart_app': 'Neustart',
      'turn_off_all': 'Alarm ausschalten',
    },
    'it': {
      'subtitle': 'Sveglia vocale globale che chiama il tuo nome per bere acqua',
      'select_lang': 'Scegli la tua lingua (Schermo + Voce)',
      'name_label': 'Il tuo nome o soprannome',
      'weight_label': 'Peso approssimativo (kg)',
      'table_title': 'La Tua Tabella Giornaliera dell’Acqua (Studi Mondiali)',
      'good_water': 'Quantità Buona (30 mL/kg)',
      'optimal_water': 'Quantità Ottimale (35 mL/kg)',
      'times_day': 'Volte consigliate al giorno',
      'plan_1': 'Guarda 1 annuncio e attiva questa sequenza di sveglie',
      'plan_3': 'Guarda 3 annunci e attiva questa sequenza per 3 giorni',
      'plan_7': 'Guarda 5 annunci e attiva questa sequenza per 7 giorni',
      'next_ad_btn': 'Prossimo annuncio',
      'cancel': 'Annulla',
      'restart_app': 'Riavvia',
      'turn_off_all': 'Spegni Sveglia',
    },
  };

  static String t(String langCode, String key) {
    final base = _data[langCode] ?? _extra[langCode];
    if (base != null && base.containsKey(key)) return base[key]!;
    return _data['en']![key] ?? key;
  }
}

class AdBannerBox extends StatefulWidget {
  const AdBannerBox({super.key});
  @override
  State<AdBannerBox> createState() => _AdBannerBoxState();
}

class _AdBannerBoxState extends State<AdBannerBox> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      adUnitId: 'ca-app-pub-1196327630205654/9046362603',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) return const SizedBox(height: 52);
    return SizedBox(
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}

class DrinkWaterVoiceApp extends StatefulWidget {
  const DrinkWaterVoiceApp({super.key});
  @override
  State<DrinkWaterVoiceApp> createState() => _DrinkWaterVoiceAppState();
}

class _DrinkWaterVoiceAppState extends State<DrinkWaterVoiceApp> {
  static const MethodChannel _ch = MethodChannel('com.lazaro.drinkwatervoice/native');
  bool _isDark = true;
  bool _ready = false;
  int _startScreen = 0; // 0=Setup, 1=Permissions, 2=Times, 3=Ads, 4=Active

  String _appLang = 'en';
  String _voiceLang = 'en-US';
  String _userName = '';
  double _weightKg = 0;
  List<String> _alarmTimes = [];
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'onSystemVolumeChanged' && mounted) {
        setState(() => _volume = (call.arguments as num).toDouble());
      }
    });
    _bootApp();
  }

  Future<void> _bootApp() async {
    final results = await Future.wait([
      SharedPreferences.getInstance(),
      _ch.invokeMethod('applySmartMaxVolume'),
      _ch.invokeMethod('getCycleState'),
      _ch.invokeMethod('isBatteryUnrestricted'),
      Permission.notification.isGranted,
    ]);

    final prefs = results[0] as SharedPreferences;
    final vol = (results[1] as num?)?.toDouble() ?? 1.0;
    final cycle = Map<String, dynamic>.from(results[2] as Map);
    final batOk = (results[3] as bool?) ?? false;
    final notifOk = (results[4] as bool?) ?? false;

    _isDark = prefs.getBool('is_dark') ?? true;
    _appLang = prefs.getString('app_lang') ?? 'en';
    _voiceLang = prefs.getString('voice_lang') ?? 'en-US';
    _userName = prefs.getString('user_name') ?? '';
    _weightKg = prefs.getDouble('weight_kg') ?? 0;
    _alarmTimes = prefs.getStringList('alarm_times') ?? [];
    final setupDone = prefs.getBool('setup_completed') ?? false;
    final isActive = (cycle['active'] as bool?) ?? false;
    final hadPrev = (cycle['hadPreviousCycle'] as bool?) ?? false;

    int target = 0;
    if (!setupDone) {
      target = 0;
    } else if (!notifOk || !batOk) {
      target = 1;
    } else if (isActive) {
      target = 4;
    } else if (hadPrev && _alarmTimes.isNotEmpty) {
      target = 3;
    } else {
      target = 2;
    }

    if (mounted) {
      precacheImage(const AssetImage('drink_water_icon_512x512.png'), context);
      setState(() {
        _volume = vol;
        _startScreen = target;
        _ready = true;
      });
    }
  }

  void _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _isDark = !_isDark);
    await prefs.setBool('is_dark', _isDark);
  }

  @override
  Widget build(BuildContext context) {
    final bg = _isDark ? const Color(0xFF0B141A) : const Color(0xFFF3F8F6);
    final fg = _isDark ? Colors.white : const Color(0xFF102027);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Drink Water Voice Alarm',
      theme: ThemeData(
        brightness: _isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: bg,
        colorSchemeSeed: const Color(0xFF1E88E5),
        useMaterial3: true,
      ),
      home: !_ready
          ? Scaffold(backgroundColor: const Color(0xFF0B141A), body: const SizedBox.shrink())
          : MainFlowHost(
              isDark: _isDark,
              fgColor: fg,
              onToggleTheme: _toggleTheme,
              initialScreen: _startScreen,
              initAppLang: _appLang,
              initVoiceLang: _voiceLang,
              initName: _userName,
              initWeight: _weightKg,
              initTimes: _alarmTimes,
              initVolume: _volume,
            ),
    );
  }
}

class MainFlowHost extends StatefulWidget {
  final bool isDark;
  final Color fgColor;
  final VoidCallback onToggleTheme;
  final int initialScreen;
  final String initAppLang;
  final String initVoiceLang;
  final String initName;
  final double initWeight;
  final List<String> initTimes;
  final double initVolume;

  const MainFlowHost({
    super.key,
    required this.isDark,
    required this.fgColor,
    required this.onToggleTheme,
    required this.initialScreen,
    required this.initAppLang,
    required this.initVoiceLang,
    required this.initName,
    required this.initWeight,
    required this.initTimes,
    required this.initVolume,
  });

  @override
  State<MainFlowHost> createState() => _MainFlowHostState();
}

class _MainFlowHostState extends State<MainFlowHost> with WidgetsBindingObserver {
  static const MethodChannel _ch = MethodChannel('com.lazaro.drinkwatervoice/native');
  late int _screen;
  late String _appLang;
  late String _voiceLang;
  late TextEditingController _nameCtrl;
  late TextEditingController _weightCtrl;
  late List<String> _alarmTimes;
  late double _volume;

  bool _notifGranted = false;
  bool _batGranted = false;
  String _nextAlarmFormatted = '--:--';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _screen = widget.initialScreen;
    _appLang = widget.initAppLang;
    _voiceLang = widget.initVoiceLang;
    _nameCtrl = TextEditingController(text: widget.initName);
    _weightCtrl = TextEditingController(
      text: widget.initWeight > 0 ? widget.initWeight.toStringAsFixed(0) : '',
    );
    _alarmTimes = List<String>.from(widget.initTimes);
    _volume = widget.initVolume;
    _refreshPermissionsAndState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionsAndState();
    }
  }

  Future<void> _refreshPermissionsAndState() async {
    final nOk = await Permission.notification.isGranted;
    final bOk = (await _ch.invokeMethod('isBatteryUnrestricted') as bool?) ?? false;
    final cycle = Map<String, dynamic>.from(await _ch.invokeMethod('getCycleState') as Map);
    final isActive = (cycle['active'] as bool?) ?? false;
    final nextTs = (cycle['nextAlarmTs'] as num?)?.toInt() ?? 0;

    String nextStr = '--:--';
    if (nextTs > 0) {
      final dt = DateTime.fromMillisecondsSinceEpoch(nextTs);
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      nextStr = '$hh:$mm';
    }

    if (!mounted) return;
    setState(() {
      _notifGranted = nOk;
      _batGranted = bOk;
      _nextAlarmFormatted = nextStr;
      if (_screen == 4 && !isActive) {
        _screen = 3;
      }
    });
  }

  int _recommendedCount(double kg) {
    final optimalMl = kg * 35.0;
    final count = (optimalMl / 250.0).round();
    return count.clamp(3, 35);
  }

  void _syncAlarmSlots(double kg) {
    final needed = _recommendedCount(kg);
    if (_alarmTimes.length > needed) {
      _alarmTimes = _alarmTimes.sublist(0, needed);
    } else {
      while (_alarmTimes.length < needed) {
        _alarmTimes.add('');
      }
    }
  }

  String tr(String key) => AppTexts.t(_appLang, key);
  void _openLanguagePicker({required bool syncScreenLang}) {
    String query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.isDark ? const Color(0xFF132029) : Colors.white,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final filtered = kWorldLanguages.where((l) {
              return l.nativeName.toLowerCase().contains(query.toLowerCase()) ||
                  l.code.toLowerCase().contains(query.toLowerCase());
            }).toList();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.65,
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: tr('search_lang'),
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (v) => setModal(() => query = v),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final lang = filtered[idx];
                            return ListTile(
                              title: Text(lang.nativeName),
                              trailing: (syncScreenLang ? _appLang == lang.code : _voiceLang == lang.voiceLocale)
                                  ? const Icon(Icons.check_circle, color: Color(0xFF2E7D32))
                                  : null,
                              onTap: () {
                                setState(() {
                                  if (syncScreenLang) {
                                    _appLang = lang.code;
                                    _voiceLang = lang.voiceLocale;
                                  } else {
                                    _voiceLang = lang.voiceLocale;
                                  }
                                });
                                Navigator.pop(ctx);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitSetupScreen() async {
    final name = _nameCtrl.text.trim();
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    if (name.isEmpty || weight < 20 || weight > 250) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('invalid_input'))));
      return;
    }
    _syncAlarmSlots(weight);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', _appLang);
    await prefs.setString('voice_lang', _voiceLang);
    await prefs.setString('user_name', name);
    await prefs.setDouble('weight_kg', weight);
    await prefs.setStringList('alarm_times', _alarmTimes);
    await prefs.setBool('setup_completed', true);

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() {
      _screen = (_notifGranted && _batGranted) ? 2 : 1;
    });
  }

  Widget _buildSetupScreen() {
    final currentLangObj = kWorldLanguages.firstWhere(
      (l) => l.code == _appLang,
      orElse: () => kWorldLanguages.first,
    );
    final currentVoiceObj = kWorldLanguages.firstWhere(
      (l) => l.voiceLocale == _voiceLang,
      orElse: () => currentLangObj,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('drink_water_icon_512x512.png', width: 92, height: 92),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr('app_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(tr('subtitle'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 18),
        Text(tr('select_lang'), style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: ['en', 'pt', 'es'].map((code) {
            final label = code == 'en' ? 'English' : (code == 'pt' ? 'Português' : 'Español');
            final sel = _appLang == code;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sel ? const Color(0xFF2E7D32) : null,
                    foregroundColor: sel ? Colors.white : null,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    final found = kWorldLanguages.firstWhere((l) => l.code == code);
                    setState(() {
                      _appLang = found.code;
                      _voiceLang = found.voiceLocale;
                    });
                  },
                  child: Text(label, style: const TextStyle(fontSize: 13)),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.public),
          label: Text('${tr('all_langs')}: ${currentLangObj.nativeName}'),
          onPressed: () => _openLanguagePicker(syncScreenLang: true),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _nameCtrl,
          maxLength: 25,
          decoration: InputDecoration(
            labelText: tr('name_label'),
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _weightCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr('weight_label'),
            prefixIcon: const Icon(Icons.monitor_weight_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.record_voice_over),
          label: Text('${tr('voice_lang_btn')}: ${currentVoiceObj.nativeName}'),
          onPressed: () => _openLanguagePicker(syncScreenLang: false),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _submitSetupScreen,
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
  Widget _buildPermissionsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        const Icon(Icons.verified_user_rounded, size: 64, color: Color(0xFF1E88E5)),
        const SizedBox(height: 12),
        Text(
          tr('perm_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(tr('perm_desc'), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            title: Text(tr('perm_notif')),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _notifGranted ? const Color(0xFF2E7D32) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await Permission.notification.request();
                await _refreshPermissionsAndState();
              },
              child: Text(_notifGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            title: Text(tr('perm_bat')),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _batGranted ? const Color(0xFF2E7D32) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await _ch.invokeMethod('requestBatteryUnrestricted');
                await Future.delayed(const Duration(milliseconds: 500));
                await _refreshPermissionsAndState();
              },
              child: Text(_batGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: (_notifGranted && _batGranted)
                ? () => setState(() => _screen = 2)
                : null,
            child: Text(tr('continue'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Future<void> _pickAlarmTime(int index) async {
    TimeOfDay initial = const TimeOfDay(hour: 8, minute: 0);
    if (_alarmTimes[index].contains(':')) {
      final p = _alarmTimes[index].split(':');
      initial = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(ctx)),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final alreadyExists = _alarmTimes.asMap().entries.any((e) => e.key != index && e.value == formatted);
    if (alreadyExists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('dup_time'))));
      return;
    }
    setState(() => _alarmTimes[index] = formatted);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Widget _buildTimesScreen() {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final goodLiters = (weight * 30.0) / 1000.0;
    final optLiters = (weight * 35.0) / 1000.0;
    final count = _alarmTimes.length;
    final allFilled = _alarmTimes.isNotEmpty && _alarmTimes.every((t) => t.contains(':'));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          color: widget.isDark ? const Color(0xFF132631) : const Color(0xFFE3F2FD),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('table_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('good_water')),
                    Text('${goodLiters.toStringAsFixed(2)} L', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('optimal_water')),
                    Text(
                      '${optLiters.toStringAsFixed(2)} L',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('times_day')),
                    Text('$count x', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('health_note'), style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E88E5).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF1E88E5)),
          ),
          child: Text(tr('study_tip'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const SizedBox(height: 12),
        ...List.generate(count, (i) {
          final val = _alarmTimes[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.alarm, color: Color(0xFF1E88E5)),
              title: Text('${tr('alarm_n')} ${i + 1}'),
              trailing: Text(
                val.isEmpty ? tr('tap_time') : val,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: val.isEmpty ? Colors.grey : const Color(0xFF2E7D32),
                ),
              ),
              onTap: () => _pickAlarmTime(i),
            ),
          );
        }),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () {
              if (!allFilled) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('fill_all_times'))));
                return;
              }
              setState(() => _screen = 3);
            },
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Future<void> _startRewardedSequence({required int requiredAds, required int daysCount}) async {
    final online = (await _ch.invokeMethod('hasInternet') as bool?) ?? false;
    if (!online) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('no_net'))));
      return;
    }

    int watched = 0;
    while (watched < requiredAds) {
      if (watched > 0) {
        if (!mounted) return;
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(tr('next_ad_msg'), style: const TextStyle(fontSize: 15))),
                const SizedBox(width: 8),
                Text(
                  '$watched / $requiredAds',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text('${tr('next_ad_btn')} (${watched + 1}/$requiredAds)'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(tr('cancel'), style: const TextStyle(color: Color(0xFFD32F2F))),
                  ),
                ),
              ],
            ),
          ),
        );
        if (proceed != true) return;
      }

      final earned = await _loadAndShowSingleRewardedAd();
      if (!earned) return;
      watched++;
    }

    await _ch.invokeMethod('scheduleWaterAlarms', {
      'times': _alarmTimes,
      'daysCount': daysCount,
      'userName': _nameCtrl.text.trim(),
      'voiceLang': _voiceLang,
      'appLang': _appLang,
      'stopBtnLabel': tr('stop_this_alarm'),
      'ringingTitle': tr('ringing_title'),
      'expiredTitle': tr('expired_title'),
      'expiredBody': tr('expired_body'),
    });

    await _refreshPermissionsAndState();
    if (!mounted) return;
    setState(() => _screen = 4);
  }

  Future<bool> _loadAndShowSingleRewardedAd() async {
    if (!mounted) return false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(tr('ad_loading'))),
          ],
        ),
      ),
    );

    final completer = Completer<bool>();
    RewardedAd.load(
      adUnitId: 'ca-app-pub-1196327630205654/7754170924',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          bool rewarded = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (a) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(rewarded);
            },
            onAdFailedToShowFullScreenContent: (a, _) {
              a.dispose();
              if (!completer.isCompleted) completer.complete(false);
            },
          );
          ad.show(onUserEarnedReward: (_, __) {
            rewarded = true;
          });
        },
        onAdFailedToLoad: (_) {
          if (mounted) {
            Navigator.of(context, rootNavigator: true).pop();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('no_net'))));
          }
          if (!completer.isCompleted) completer.complete(false);
        },
      ),
    );
    return completer.future;
  }
  Widget _buildAdsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        const Icon(Icons.notifications_active_rounded, size: 58, color: Color(0xFF2E7D32)),
        const SizedBox(height: 10),
        Text(
          tr('ads_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(tr('ads_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 20),
        _adOptionCard(tr('plan_1'), const Color(0xFF2E7D32), () => _startRewardedSequence(requiredAds: 1, daysCount: 1)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_3'), const Color(0xFF1E88E5), () => _startRewardedSequence(requiredAds: 3, daysCount: 3)),
        const SizedBox(height: 12),
        _adOptionCard(tr('plan_7'), const Color(0xFF00897B), () => _startRewardedSequence(requiredAds: 5, daysCount: 7)),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_calendar),
          label: Text(tr('edit_times')),
          onPressed: () => setState(() => _screen = 2),
        ),
      ],
    );
  }

  Widget _adOptionCard(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const Icon(Icons.play_circle_fill_rounded, size: 28),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildActiveScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Card(
          color: widget.isDark ? const Color(0xFF12271D) : const Color(0xFFE8F5E9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF2E7D32), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.alarm_on_rounded, size: 54, color: Color(0xFF1E88E5)),
                    SizedBox(width: 12),
                    Icon(Icons.check_circle_rounded, size: 54, color: Color(0xFF2E7D32)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tr('active_status'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_nameCtrl.text.trim()} • ${tr('next_alarm')}: $_nextAlarmFormatted',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tr('volume')}: ${(_volume * 100).round()}%'),
                Slider(
                  value: _volume,
                  onChanged: (v) async {
                    setState(() => _volume = v);
                    await _ch.invokeMethod('setMediaVolume', {'level': v});
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(tr('test_alarm')),
                    onPressed: () async {
                      await _ch.invokeMethod('testAlarmOnce', {
                        'userName': _nameCtrl.text.trim(),
                        'voiceLang': _voiceLang,
                        'stopBtnLabel': tr('stop_this_alarm'),
                        'ringingTitle': tr('ringing_title'),
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr('restart_app'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _ch.invokeMethod('cancelAllAlarms');
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('setup_completed', false);
              if (!mounted) return;
              setState(() => _screen = 0);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.alarm_off_rounded),
            label: Text(tr('turn_off_all'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _ch.invokeMethod('cancelAllAlarms');
              if (!mounted) return;
              setState(() => _screen = 2);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_screen) {
      case 0:
        body = _buildSetupScreen();
        break;
      case 1:
        body = _buildPermissionsScreen();
        break;
      case 2:
        body = _buildTimesScreen();
        break;
      case 3:
        body = _buildAdsScreen();
        break;
      default:
        body = _buildActiveScreen();
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
                    onPressed: widget.onToggleTheme,
                  ),
                ],
              ),
            ),
            Expanded(child: body),
            const AdBannerBox(),
          ],
        ),
      ),
    );
  }
}
