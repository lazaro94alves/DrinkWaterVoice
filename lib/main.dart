import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  MobileAds.instance.initialize();
  runApp(const DrinkWaterVoiceApp());
}

class WorldLanguage {
  final String code;
  final String flag;
  final String nativeName;
  final String voiceLocale;
  const WorldLanguage(this.code, this.flag, this.nativeName, this.voiceLocale);
}

const List<WorldLanguage> kWorldLanguages = [
  WorldLanguage('en', '🇺🇸', 'English', 'en-US'),
  WorldLanguage('pt', '🇧🇷', 'Português', 'pt-BR'),
  WorldLanguage('es', '🇪🇸', 'Español', 'es-ES'),
  WorldLanguage('fr', '🇫🇷', 'Français', 'fr-FR'),
  WorldLanguage('de', '🇩🇪', 'Deutsch', 'de-DE'),
  WorldLanguage('it', '🇮🇹', 'Italiano', 'it-IT'),
  WorldLanguage('ru', '🇷🇺', 'Русский', 'ru-RU'),
  WorldLanguage('ar', '🇸🇦', 'العربية', 'ar-SA'),
  WorldLanguage('hi', '🇮🇳', 'हिन्दी', 'hi-IN'),
  WorldLanguage('ja', '🇯🇵', '日本語', 'ja-JP'),
  WorldLanguage('ko', '🇰🇷', '한국어', 'ko-KR'),
  WorldLanguage('zh', '🇨🇳', '中文', 'zh-CN'),
  WorldLanguage('tr', '🇹🇷', 'Türkçe', 'tr-TR'),
  WorldLanguage('pl', '🇵🇱', 'Polski', 'pl-PL'),
  WorldLanguage('nl', '🇳🇱', 'Nederlands', 'nl-NL'),
  WorldLanguage('id', '🇮🇩', 'Bahasa Indonesia', 'id-ID'),
  WorldLanguage('vi', '🇻🇳', 'Tiếng Việt', 'vi-VN'),
  WorldLanguage('th', '🇹🇭', 'ไทย', 'th-TH'),
  WorldLanguage('uk', '🇺🇦', 'Українська', 'uk-UA'),
  WorldLanguage('ro', '🇷🇴', 'Română', 'ro-RO'),
  WorldLanguage('sv', '🇸🇪', 'Svenska', 'sv-SE'),
  WorldLanguage('el', '🇬🇷', 'Ελληνικά', 'el-GR'),
  WorldLanguage('he', '🇮🇱', 'עברית', 'he-IL'),
  WorldLanguage('bn', '🇧🇩', 'বাংলা', 'bn-BD'),
  WorldLanguage('ur', '🇵🇰', 'اردو', 'ur-PK'),
  WorldLanguage('fa', '🇮🇷', 'فارسی', 'fa-IR'),
  WorldLanguage('sw', '🇰🇪', 'Kiswahili', 'sw-KE'),
  WorldLanguage('ms', '🇲🇾', 'Bahasa Melayu', 'ms-MY'),
  WorldLanguage('cs', '🇨🇿', 'Čeština', 'cs-CZ'),
  WorldLanguage('hu', '🇭🇺', 'Magyar', 'hu-HU'),
  WorldLanguage('fi', '🇫🇮', 'Suomi', 'fi-FI'),
  WorldLanguage('no', '🇳🇴', 'Norsk', 'no-NO'),
  WorldLanguage('da', '🇩🇰', 'Dansk', 'da-DK'),
];

class AppTexts {
  static const Map<String, Map<String, String>> _data = {
    'en': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Global human voice alarm that calls your name to drink water',
      'app_lang_btn': 'App reading language',
      'tap_choose': 'Tap to choose',
      'search_lang': 'Search language...',
      'name_label': 'Your name or nickname',
      'weight_label': 'Approximate weight (kg)',
      'voice_lang_btn': 'Voice language',
      'ok': 'OK',
      'invalid_input': 'Fill all 4 fields and enter a valid weight (20 to 250 kg).',
      'perm_title': 'Required Permissions',
      'perm_desc': 'Grant these 2 permissions once so the voice alarm rings on time even with screen locked.',
      'perm_notif': '1. Notifications & Alarm Alerts',
      'perm_bat': '2. Unrestricted Battery Usage',
      'bat_guide_title': 'Unrestricted Battery Usage',
      'bat_guide_msg': 'On the next screen, select "No restrictions" (or "Unrestricted") so your alarm rings on time.',
      'grant': 'Allow',
      'granted': 'Allowed',
      'continue': 'Continue',
      'table_title': 'Your Daily Water Guide (World Studies)',
      'good_water': 'Good Amount (30 mL/kg)',
      'optimal_water': 'Optimal Amount (35 mL/kg)',
      'times_day': 'Recommended times per day',
      'study_tip': 'World studies recommend drinking water spread throughout the day. Use the smart buttons below or set your times freely:',
      'btn_good_table': 'Activate Good Table',
      'btn_opt_table': 'Activate Optimal Table',
      'btn_reset_alarms': 'Reset Alarms',
      'health_note': 'General daily wellness reference. Not a substitute for medical advice.',
      'alarm_n': 'Alarm',
      'tap_time': 'Set time',
      'dup_time': 'This time is already set on another alarm.',
      'confirm_or_remove': 'Confirm all alarms or remove the ones you do not want to use to save.',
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
      'confirm_off_msg': 'Are you sure you want to turn off the alarm?',
      'ringing_title': 'Time to Drink Water!',
      'stop_this_alarm': 'Turn Off Alarm',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Your hydration alarm cycle finished. Tap to reactivate.',
    },
    'pt': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Alarme com voz humana global que chama pelo seu nome para beber água',
      'app_lang_btn': 'Idioma de leitura do aplicativo',
      'tap_choose': 'Toque para escolher',
      'search_lang': 'Pesquisar idioma...',
      'name_label': 'Seu nome ou apelido',
      'weight_label': 'Peso aproximado (kg)',
      'voice_lang_btn': 'Idioma da voz do aplicativo',
      'ok': 'OK',
      'invalid_input': 'Preencha os 4 campos obrigatórios e digite um peso válido (20 a 250 kg).',
      'perm_title': 'Permissões Necessárias',
      'perm_desc': 'Libere estas 2 permissões uma única vez para o alarme tocar na hora certa mesmo com a tela bloqueada.',
      'perm_notif': '1. Notificações e Alertas de Alarme',
      'perm_bat': '2. Uso Irrestrito de Bateria',
      'bat_guide_title': 'Uso Irrestrito de Bateria',
      'bat_guide_msg': 'Na próxima tela, selecione "Nenhuma restrição" (ou "Sem restrições") para o alarme tocar sempre na hora certa.',
      'grant': 'Permitir',
      'granted': 'Permitido',
      'continue': 'Continuar',
      'table_title': 'Sua Tabela Diária de Água (Estudos Mundiais)',
      'good_water': 'Quantidade Boa (30 mL/kg)',
      'optimal_water': 'Quantidade Ótima (35 mL/kg)',
      'times_day': 'Vezes recomendadas por dia',
      'study_tip': 'Estudos mundiais indicam beber água distribuída ao longo do dia. Use os botões inteligentes abaixo ou edite livremente:',
      'btn_good_table': 'Ativar Tabela Boa',
      'btn_opt_table': 'Ativar Tabela Ótima',
      'btn_reset_alarms': 'Reiniciar Alarmes',
      'health_note': 'Referência geral de bem-estar diário. Não substitui orientação médica.',
      'alarm_n': 'Alarme',
      'tap_time': 'Definir hora',
      'dup_time': 'Esse horário já foi escolhido em outro alarme.',
      'confirm_or_remove': 'Confirme todos os alarmes ou remova os que não deseja usar para salvar.',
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
      'confirm_off_msg': 'Tem certeza que quer desligar o alarme?',
      'ringing_title': 'Hora de Beber Água!',
      'stop_this_alarm': 'Desligar Alarme',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Seu ciclo de alarmes de água terminou. Toque para reativar.',
    },
    'es': {
      'app_title': 'Drink Water Voice Alarm',
      'subtitle': 'Alarma con voz humana global que te llama por tu nombre para beber agua',
      'app_lang_btn': 'Idioma de lectura de la aplicación',
      'tap_choose': 'Toca para elegir',
      'search_lang': 'Buscar idioma...',
      'name_label': 'Tu nombre o apodo',
      'weight_label': 'Peso aproximado (kg)',
      'voice_lang_btn': 'Idioma de la voz',
      'ok': 'OK',
      'invalid_input': 'Completa los 4 campos obligatorios e ingresa un peso válido (20 a 250 kg).',
      'perm_title': 'Permisos Necesarios',
      'perm_desc': 'Concede estos 2 permisos una sola vez para que la alarma suene puntual incluso con la pantalla bloqueada.',
      'perm_notif': '1. Notificaciones y Alertas de Alarma',
      'perm_bat': '2. Uso Sin Restricciones de Batería',
      'bat_guide_title': 'Uso Sin Restricciones de Batería',
      'bat_guide_msg': 'En la siguiente pantalla, selecciona "Sin restricciones" para que la alarma suene siempre puntual.',
      'grant': 'Permitir',
      'granted': 'Permitido',
      'continue': 'Continuar',
      'table_title': 'Tu Tabla Diaria de Agua (Estudios Mundiales)',
      'good_water': 'Cantidad Buena (30 mL/kg)',
      'optimal_water': 'Cantidad Óptima (35 mL/kg)',
      'times_day': 'Veces recomendadas al día',
      'study_tip': 'Estudios mundiales indican beber agua repartida durante el día. Usa los botones inteligentes abajo o edita libremente:',
      'btn_good_table': 'Activar Tabla Buena',
      'btn_opt_table': 'Activar Tabla Óptima',
      'btn_reset_alarms': 'Reiniciar Alarmas',
      'health_note': 'Referencia general de bienestar diario. No sustituye consejo médico.',
      'alarm_n': 'Alarma',
      'tap_time': 'Definir hora',
      'dup_time': 'Este horario ya fue elegido en otra alarma.',
      'confirm_or_remove': 'Confirma todas las alarmas o elimina las que no deseas usar para guardar.',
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
      'confirm_off_msg': '¿Seguro que quieres apagar la alarma?',
      'ringing_title': '¡Hora de Beber Agua!',
      'stop_this_alarm': 'Apagar Alarma',
      'expired_title': 'Drink Water Voice Alarm',
      'expired_body': 'Tu ciclo de alarmas de agua terminó. Toca para reactivar.',
    },
  };
  static const Map<String, Map<String, String>> _extra = {
    'fr': {
      'subtitle': 'Alarme vocale mondiale qui appelle votre nom pour boire de l’eau',
      'app_lang_btn': 'Langue de lecture de l’application',
      'tap_choose': 'Appuyez pour choisir',
      'name_label': 'Votre nom ou surnom',
      'weight_label': 'Poids approximatif (kg)',
      'voice_lang_btn': 'Langue de la voix',
      'table_title': 'Votre Guide Quotidien d’Eau (Études Mondiales)',
      'good_water': 'Quantité Bonne (30 mL/kg)',
      'optimal_water': 'Quantité Optimale (35 mL/kg)',
      'times_day': 'Fois recommandées par jour',
      'btn_good_table': 'Activer Table Bonne',
      'btn_opt_table': 'Activer Table Optimale',
      'btn_reset_alarms': 'Réinitialiser Alarmes',
      'confirm_or_remove': 'Confirmez toutes les alarmes ou supprimez celles que vous ne voulez pas utiliser.',
      'plan_1': 'Regardez 1 pub et activez cette séquence d’alarmes',
      'plan_3': 'Regardez 3 pubs et activez cette séquence pendant 3 jours',
      'plan_7': 'Regardez 5 pubs et activez cette séquence pendant 7 jours',
      'next_ad_btn': 'Pub suivante',
      'cancel': 'Annuler',
      'restart_app': 'Redémarrer',
      'turn_off_all': 'Éteindre l’alarme',
      'confirm_off_msg': 'Voulez-vous vraiment éteindre l’alarme ?',
    },
    'de': {
      'subtitle': 'Weltweiter Sprachalarm, der Ihren Namen zum Wassertrinken ruft',
      'app_lang_btn': 'Lesesprache der App',
      'tap_choose': 'Tippen zum Auswählen',
      'name_label': 'Ihr Name oder Spitzname',
      'weight_label': 'Ungefähres Gewicht (kg)',
      'voice_lang_btn': 'Sprache der Stimme',
      'table_title': 'Ihr Täglicher Wasserplan (Weltweite Studien)',
      'good_water': 'Gute Menge (30 mL/kg)',
      'optimal_water': 'Optimale Menge (35 mL/kg)',
      'times_day': 'Empfohlene Male pro Tag',
      'btn_good_table': 'Gute Tabelle Aktivieren',
      'btn_opt_table': 'Optimale Tabelle Aktivieren',
      'btn_reset_alarms': 'Alarme Zurücksetzen',
      'confirm_or_remove': 'Bestätigen Sie alle Alarme oder entfernen Sie nicht benötigte Alarme.',
      'plan_1': '1 Anzeige ansehen und diese Alarmfolge aktivieren',
      'plan_3': '3 Anzeigen ansehen und diese Folge für 3 Tage aktivieren',
      'plan_7': '5 Anzeigen ansehen und diese Folge für 7 Tage aktivieren',
      'next_ad_btn': 'Nächste Anzeige',
      'cancel': 'Abbrechen',
      'restart_app': 'Neustart',
      'turn_off_all': 'Alarm ausschalten',
      'confirm_off_msg': 'Möchten Sie den Alarm wirklich ausschalten?',
    },
    'it': {
      'subtitle': 'Sveglia vocale globale che chiama il tuo nome per bere acqua',
      'app_lang_btn': 'Lingua di lettura dell’app',
      'tap_choose': 'Tocca per scegliere',
      'name_label': 'Il tuo nome o soprannome',
      'weight_label': 'Peso approssimativo (kg)',
      'voice_lang_btn': 'Lingua della voce',
      'table_title': 'La Tua Tabella Giornaliera dell’Acqua (Studi Mondiali)',
      'good_water': 'Quantità Buona (30 mL/kg)',
      'optimal_water': 'Quantità Ottimale (35 mL/kg)',
      'times_day': 'Volte consigliate al giorno',
      'btn_good_table': 'Attiva Tabella Buona',
      'btn_opt_table': 'Attiva Tabella Ottimale',
      'btn_reset_alarms': 'Ripristina Sveglie',
      'confirm_or_remove': 'Conferma tutte le sveglie o rimuovi quelle che non desideri usare.',
      'plan_1': 'Guarda 1 annuncio e attiva questa sequenza di sveglie',
      'plan_3': 'Guarda 3 annunci e attiva questa sequenza per 3 giorni',
      'plan_7': 'Guarda 5 annunci e attiva questa sequenza per 7 giorni',
      'next_ad_btn': 'Prossimo annuncio',
      'cancel': 'Annulla',
      'restart_app': 'Riavvia',
      'turn_off_all': 'Spegni Sveglia',
      'confirm_off_msg': 'Sei sicuro di voler spegnere la sveglia?',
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
  bool _ready = false;
  int _startScreen = 0;

  String _appLang = '';
  String _voiceLang = '';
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

    _appLang = prefs.getString('app_lang') ?? '';
    _voiceLang = prefs.getString('voice_lang') ?? '';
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Drink Water Voice Alarm',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFE6F7F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          primary: const Color(0xFF1E88E5),
          secondary: const Color(0xFF1B8A5A),
          surface: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        useMaterial3: true,
      ),
      home: !_ready
          ? const Scaffold(backgroundColor: Color(0xFFE6F7F0), body: SizedBox.shrink())
          : MainFlowHost(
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

  void _openLanguagePicker({required bool isAppReadingLang}) {
    String query = '';
    String tempSelected = isAppReadingLang ? _appLang : _voiceLang;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
                  height: MediaQuery.of(ctx).size.height * 0.68,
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
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final lang = filtered[idx];
                            final val = isAppReadingLang ? lang.code : lang.voiceLocale;
                            final isSel = tempSelected == val;
                            return ListTile(
                              leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                              title: Text(
                                lang.nativeName,
                                style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.normal),
                              ),
                              trailing: isSel
                                  ? const Icon(Icons.check_circle, color: Color(0xFF1B8A5A))
                                  : null,
                              onTap: () => setModal(() => tempSelected = val),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tempSelected.isNotEmpty
                                ? const Color(0xFF1B8A5A)
                                : Colors.grey.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: tempSelected.isEmpty
                              ? null
                              : () {
                                  setState(() {
                                    if (isAppReadingLang) {
                                      _appLang = tempSelected;
                                    } else {
                                      _voiceLang = tempSelected;
                                    }
                                  });
                                  Navigator.pop(ctx);
                                },
                          child: Text(tr('ok'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

  bool get _isSetupValid {
    final nameOk = _nameCtrl.text.trim().isNotEmpty;
    final w = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    return _appLang.isNotEmpty && _voiceLang.isNotEmpty && nameOk && w >= 20 && w <= 250;
  }

  Future<void> _submitSetupScreen() async {
    if (!_isSetupValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('invalid_input'))));
      return;
    }
    final name = _nameCtrl.text.trim();
    final weight = double.parse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final needed = _optimalCount(weight);
    if (_alarmTimes.length != needed) {
      _alarmTimes = List<String>.filled(needed, '');
      _backupAlarmTimes = _generateDaytimeSchedule(needed);
    }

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
    final appLangObj = _appLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.code == _appLang, orElse: () => kWorldLanguages.first);
    final voiceLangObj = _voiceLang.isEmpty
        ? null
        : kWorldLanguages.firstWhere((l) => l.voiceLocale == _voiceLang, orElse: () => kWorldLanguages.first);
    final canProceed = _isSetupValid;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('drink_water_icon_512x512.png', width: 92, height: 92),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr('app_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 4),
        Text(
          tr('subtitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347)),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: Text(appLangObj?.flag ?? '🌐', style: const TextStyle(fontSize: 26)),
            title: Text(tr('app_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              appLangObj != null ? appLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: appLangObj != null ? const Color(0xFF1B8A5A) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _openLanguagePicker(isAppReadingLang: true),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameCtrl,
          maxLength: 25,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('name_label'),
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF1E88E5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _weightCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: tr('weight_label'),
            prefixIcon: const Icon(Icons.monitor_weight_outlined, color: Color(0xFF1B8A5A)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Text(voiceLangObj?.flag ?? '🗣️', style: const TextStyle(fontSize: 26)),
            title: Text(tr('voice_lang_btn'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(
              voiceLangObj != null ? voiceLangObj.nativeName : tr('tap_choose'),
              style: TextStyle(
                color: voiceLangObj != null ? const Color(0xFF1E88E5) : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _openLanguagePicker(isAppReadingLang: false),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canProceed ? const Color(0xFF1E88E5) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: canProceed ? _submitSetupScreen : null,
            child: Text(tr('ok'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Future<void> _openBatteryUnrestrictedWithGuide() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('bat_guide_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(tr('bat_guide_msg')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8A5A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('continue')),
          ),
        ],
      ),
    );
    await _ch.invokeMethod('requestBatteryUnrestricted');
    await Future.delayed(const Duration(milliseconds: 500));
    await _refreshPermissionsAndState();
  }

  Widget _buildPermissionsScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const Icon(Icons.verified_user_rounded, size: 64, color: Color(0xFF1E88E5)),
        const SizedBox(height: 12),
        Text(
          tr('perm_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 8),
        Text(tr('perm_desc'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            title: Text(tr('perm_notif'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _notifGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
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
            title: Text(tr('perm_bat'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _batGranted ? const Color(0xFF1B8A5A) : const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              onPressed: _openBatteryUnrestrictedWithGuide,
              child: Text(_batGranted ? tr('granted') : tr('grant')),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: (_notifGranted && _batGranted) ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: (_notifGranted && _batGranted) ? () => setState(() => _screen = 2) : null,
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
    setState(() {
      _alarmTimes[index] = formatted;
      _backupAlarmTimes = List<String>.from(_alarmTimes);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _removeOrClearAlarm(int index) async {
    setState(() {
      if (_alarmTimes[index].isNotEmpty) {
        _alarmTimes[index] = '';
      } else if (_alarmTimes.length > 1) {
        _alarmTimes.removeAt(index);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _applySmartTable(int count) async {
    final generated = _generateDaytimeSchedule(count);
    setState(() {
      _alarmTimes = generated;
      _backupAlarmTimes = List<String>.from(generated);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Future<void> _resetAlarmsToBackup() async {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final fallback = _generateDaytimeSchedule(_optimalCount(weight));
    final restored = _backupAlarmTimes.isNotEmpty ? List<String>.from(_backupAlarmTimes) : fallback;
    setState(() => _alarmTimes = restored);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('alarm_times', _alarmTimes);
  }

  Widget _buildTimesScreen() {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 70.0;
    final goodLiters = (weight * 30.0) / 1000.0;
    final optLiters = (weight * 35.0) / 1000.0;
    final goodTimes = _goodCount(weight);
    final optTimes = _optimalCount(weight);
    final allFilled = _alarmTimes.isNotEmpty && _alarmTimes.every((t) => t.contains(':'));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('table_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0D3B2E))),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('good_water')),
                    Text('${goodLiters.toStringAsFixed(2)} L ($goodTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('optimal_water')),
                    Text('${optLiters.toStringAsFixed(2)} L ($optTimes x)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('health_note'), style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(tr('btn_good_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(goodTimes),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B8A5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(tr('btn_opt_table'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _applySmartTable(optTimes),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: Text(tr('btn_reset_alarms')),
          onPressed: _resetAlarmsToBackup,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _alarmTimes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.85,
          ),
          itemBuilder: (_, i) {
            final val = _alarmTimes[i];
            return InkWell(
              onTap: () => _pickAlarmTime(i),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${tr('alarm_n')} ${i + 1}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          InkWell(
                            onTap: () => _removeOrClearAlarm(i),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close_rounded, size: 18, color: Color(0xFFD32F2F)),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        val.isEmpty ? tr('tap_time') : val,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: val.isEmpty ? Colors.grey : const Color(0xFF1B8A5A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: allFilled ? const Color(0xFF1B8A5A) : Colors.grey.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (!allFilled) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('confirm_or_remove'))));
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
                      backgroundColor: const Color(0xFF1B8A5A),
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
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        const Icon(Icons.notifications_active_rounded, size: 58, color: Color(0xFF1B8A5A)),
        const SizedBox(height: 10),
        Text(
          tr('ads_title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF0D3B2E)),
        ),
        const SizedBox(height: 6),
        Text(tr('ads_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF2C5347))),
        const SizedBox(height: 20),
        _adOptionCard(tr('plan_1'), const Color(0xFF1B8A5A), () => _startRewardedSequence(requiredAds: 1, daysCount: 1)),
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

  Future<void> _confirmAndTurnOffAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
          tr('confirm_off_msg'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('cancel'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(tr('ok'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _ch.invokeMethod('cancelAllAlarms');
    if (!mounted) return;
    setState(() => _screen = 2);
  }

  Widget _buildActiveScreen() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Card(
          color: const Color(0xFFDDF5EA),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF1B8A5A), width: 2),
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
                    Icon(Icons.check_circle_rounded, size: 54, color: Color(0xFF1B8A5A)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tr('active_status'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B8A5A)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_nameCtrl.text.trim()} • ${tr('next_alarm')}: $_nextAlarmFormatted',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0D3B2E)),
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
                Text('${tr('volume')}: ${(_volume * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  value: _volume,
                  activeColor: const Color(0xFF1E88E5),
                  onChanged: (v) async {
                    setState(() => _volume = v);
                    await _ch.invokeMethod('setMediaVolume', {'level': v});
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF1E88E5)),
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
            onPressed: _confirmAndTurnOffAll,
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
            Expanded(child: body),
            const AdBannerBox(),
          ],
        ),
      ),
    );
  }
}
