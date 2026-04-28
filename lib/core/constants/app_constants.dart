class AppConstants {
  AppConstants._();

  // App
  static const String appName = 'DZExpress';
  static const String appVersion = '1.0.0';
  static const String currency = 'DZD';

  // Chargily
  static const String chargilyBaseUrl = 'https://pay.chargily.net/api/v2';
  static const String chargilyTestBaseUrl = 'https://pay.chargily.net/test/api/v2';
  static const String chargilyPaymentSuccessPath = '/checkout/success';
  static const String chargilyPaymentFailurePath = '/checkout/failure';
  static const String chargilyWebhookPath = '/api/webhooks/chargily';

  // Firebase RTDB paths
  static const String rtdbOrdersPath = 'order_updates';
  static const String rtdbConversationsPath = 'conversations';
  static const String rtdbPresencePath = 'presence';
  static const String rtdbNotificationsPath = 'notifications';

  // Storage paths
  static const String storageShopLogos = 'shops/logos';
  static const String storageShopBanners = 'shops/banners';
  static const String storageProductImages = 'products/images';
  static const String storageUserAvatars = 'users/avatars';

  // Pagination
  static const int defaultPageSize = 20;
  static const int featuredShopsLimit = 10;
  static const int featuredProductsLimit = 12;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxProductImages = 6;
  static const double maxImageSizeMb = 5.0;

  // Wilayas of Algeria
  static const List<Map<String, dynamic>> algerianWilayas = [
    {'code': 'W01', 'ar': 'أدرار', 'fr': 'Adrar'},
    {'code': 'W02', 'ar': 'الشلف', 'fr': 'Chlef'},
    {'code': 'W03', 'ar': 'الأغواط', 'fr': 'Laghouat'},
    {'code': 'W04', 'ar': 'أم البواقي', 'fr': 'Oum El Bouaghi'},
    {'code': 'W05', 'ar': 'باتنة', 'fr': 'Batna'},
    {'code': 'W06', 'ar': 'بجاية', 'fr': 'Béjaïa'},
    {'code': 'W07', 'ar': 'بسكرة', 'fr': 'Biskra'},
    {'code': 'W08', 'ar': 'بشار', 'fr': 'Béchar'},
    {'code': 'W09', 'ar': 'البليدة', 'fr': 'Blida'},
    {'code': 'W10', 'ar': 'البويرة', 'fr': 'Bouira'},
    {'code': 'W11', 'ar': 'تمنراست', 'fr': 'Tamanrasset'},
    {'code': 'W12', 'ar': 'تبسة', 'fr': 'Tébessa'},
    {'code': 'W13', 'ar': 'تلمسان', 'fr': 'Tlemcen'},
    {'code': 'W14', 'ar': 'تيارت', 'fr': 'Tiaret'},
    {'code': 'W15', 'ar': 'تيزي وزو', 'fr': 'Tizi Ouzou'},
    {'code': 'W16', 'ar': 'الجزائر', 'fr': 'Alger'},
    {'code': 'W17', 'ar': 'الجلفة', 'fr': 'Djelfa'},
    {'code': 'W18', 'ar': 'جيجل', 'fr': 'Jijel'},
    {'code': 'W19', 'ar': 'سطيف', 'fr': 'Sétif'},
    {'code': 'W20', 'ar': 'سعيدة', 'fr': 'Saïda'},
    {'code': 'W21', 'ar': 'سكيكدة', 'fr': 'Skikda'},
    {'code': 'W22', 'ar': 'سيدي بلعباس', 'fr': 'Sidi Bel Abbès'},
    {'code': 'W23', 'ar': 'عنابة', 'fr': 'Annaba'},
    {'code': 'W24', 'ar': 'قالمة', 'fr': 'Guelma'},
    {'code': 'W25', 'ar': 'قسنطينة', 'fr': 'Constantine'},
    {'code': 'W26', 'ar': 'المدية', 'fr': 'Médéa'},
    {'code': 'W27', 'ar': 'مستغانم', 'fr': 'Mostaganem'},
    {'code': 'W28', 'ar': 'المسيلة', 'fr': 'M\'Sila'},
    {'code': 'W29', 'ar': 'معسكر', 'fr': 'Mascara'},
    {'code': 'W30', 'ar': 'ورقلة', 'fr': 'Ouargla'},
    {'code': 'W31', 'ar': 'وهران', 'fr': 'Oran'},
    {'code': 'W32', 'ar': 'البيض', 'fr': 'El Bayadh'},
    {'code': 'W33', 'ar': 'إليزي', 'fr': 'Illizi'},
    {'code': 'W34', 'ar': 'برج بوعريريج', 'fr': 'Bordj Bou Arréridj'},
    {'code': 'W35', 'ar': 'بومرداس', 'fr': 'Boumerdès'},
    {'code': 'W36', 'ar': 'الطارف', 'fr': 'El Tarf'},
    {'code': 'W37', 'ar': 'تيندوف', 'fr': 'Tindouf'},
    {'code': 'W38', 'ar': 'تيسمسيلت', 'fr': 'Tissemsilt'},
    {'code': 'W39', 'ar': 'الوادي', 'fr': 'El Oued'},
    {'code': 'W40', 'ar': 'خنشلة', 'fr': 'Khenchela'},
    {'code': 'W41', 'ar': 'سوق أهراس', 'fr': 'Souk Ahras'},
    {'code': 'W42', 'ar': 'تيبازة', 'fr': 'Tipaza'},
    {'code': 'W43', 'ar': 'ميلة', 'fr': 'Mila'},
    {'code': 'W44', 'ar': 'عين الدفلى', 'fr': 'Aïn Defla'},
    {'code': 'W45', 'ar': 'النعامة', 'fr': 'Naâma'},
    {'code': 'W46', 'ar': 'عين تموشنت', 'fr': 'Aïn Témouchent'},
    {'code': 'W47', 'ar': 'غرداية', 'fr': 'Ghardaïa'},
    {'code': 'W48', 'ar': 'غليزان', 'fr': 'Relizane'},
  ];

  // Shop categories
  static const List<String> shopCategories = [
    'handmade_jewelry',
    'traditional_clothing',
    'food_beverages',
    'electronics',
    'home_decor',
    'beauty_wellness',
    'services',
    'agriculture',
    'construction',
    'education',
    'health',
    'automotive',
    'sports',
    'books_stationery',
    'other',
  ];
}
