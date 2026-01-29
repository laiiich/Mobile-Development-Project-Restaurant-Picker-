import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Common
      'app_name': 'What should I eat?',
      'done': 'Done',
      'close': 'Close',
      'cancel': 'Cancel',
      'ok': 'OK',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'search': 'Search',
      'clear': 'Clear',
      'undo': 'Undo',
      
      // Bottom Navigation
      'nav_home': 'Home',
      'nav_recent': 'Recent',
      'nav_favorites': 'Favorites',
      'nav_profile': 'Profile',
      
      // Splash Screen
      'splash_title': 'Random Pick',
      'splash_subtitle': 'Your next meal, by chance.',
      
      // Onboarding Screen
      'onboarding_title1': 'Set Your Craving',
      'onboarding_subtitle1': 'Filter by price, cuisine, or district in Hong Kong.',
      'onboarding_title2': 'One Tap, One Pick',
      'onboarding_subtitle2': 'Let fate choose — no more decision fatigue.',
      'onboarding_title3': 'Go Straight There',
      'onboarding_subtitle3': 'Tap \'Direction\' to navigate instantly.',
      'get_started': 'Get Started',
      
      // Auth Screen
      'welcome_back': 'Welcome Back',
      'email': 'Email',
      'password': 'Password',
      'login': 'Login',
      'or_continue_with': 'or continue with',
      'new_here': 'New here? Create an account',
      
      // Home Screen
      'hi_guest': 'Hi, Guest!',
      'search_hint': 'Search by name or cuisine...',
      'cafe': 'Café',
      'fine_dining': 'Fine Dining',
      'casual': 'Casual',
      'fast_food': 'Fast Food',
      'your_favorites': 'Your Favorites',
      'no_favorites_yet': 'No favorites yet',
      'trending_in_hk': 'Trending in HK',
      'pick_now': 'Pick Now',
      
      // Favorites Screen
      'my_favorites': 'My Favorites',
      'no_favorites_title': 'No favorites yet',
      'no_favorites_subtitle': 'Start picking and tap the heart to save',
      'removed_from_favorites': 'removed from favorites',
      'will_be_removed': 'will be removed when you leave this page',
      'clear_all_favorites': 'Clear All Favorites?',
      'clear_all_message': 'This will remove all restaurants from your favorites.',
      'clear_all': 'Clear All',
      
      // Result Screen
      'no_restaurant': 'No restaurant provided.',
      'address': 'Address',
      'hours': 'Hours',
      'open_now': 'Open now • Closes 10:30 PM',
      'get_direction': 'Get Direction',
      'pick_another': 'Pick Another One',
      
      // Profile Screen
      'profile': 'Profile',
      'guest_user': 'Guest User',
      'picks': 'Picks',
      'visited': 'Visited',
      'account': 'Account',
      'edit_profile': 'Edit Profile',
      'update_profile': 'Update your name, photo, and bio',
      'change_password': 'Change Password',
      'update_password': 'Update your password',
      'preferences': 'Preferences',
      'language': 'Language',
      'dark_mode': 'Dark Mode',
      'enabled': 'Enabled',
      'disabled': 'Disabled',
      'theme_color': 'Theme Color',
      'choose_color': 'Choose your app color',
      'notifications': 'Notifications',
      'manage_notifications': 'Manage notification preferences',
      'about': 'About',
      'about_app': 'About App',
      'version': 'Version 1.0.0',
      'privacy_policy': 'Privacy Policy',
      'read_privacy': 'Read our privacy policy',
      'help_support': 'Help & Support',
      'get_help': 'Get help or report an issue',
      'log_out': 'Log Out',
      'log_out_confirm': 'Are you sure you want to log out?',
      'logged_out': 'Logged out successfully',
      
      // Settings Screen
      'settings': 'Settings',
      'appearance': 'Appearance',
      'light_mode': 'Light Mode',
      'language_region': 'Language & Region',
      'push_notifications': 'Push Notifications',
      'receive_notifications': 'Receive notifications about new restaurants',
      'sound': 'Sound',
      'play_sound': 'Play sound for notifications',
      'location': 'Location',
      'location_services': 'Location Services',
      'allow_location': 'Allow app to access your location',
      'privacy_security': 'Privacy & Security',
      'terms_of_service': 'Terms of Service',
      'clear_cache': 'Clear Cache',
      'free_storage': 'Free up storage space',
      'rate_app': 'Rate This App',
      'thank_you': 'Thank you for your feedback!',
      'clear_cache_title': 'Clear Cache',
      'clear_cache_message': 'This will clear all cached data. Your favorites will not be affected.',
      'cache_cleared': 'Cache cleared successfully',
      
      // Dialogs
      'select_language': 'Select Language',
      'about_app_title': 'About What Should I Eat?',
      'about_app_desc': 'An app that helps you decide where to eat in Hong Kong.',
      'about_app_tagline': 'Never struggle with "where to eat" again!',
      'privacy_intro': 'We value your privacy. This app collects minimal data necessary for functionality.',
      'privacy_point1': '• Location data is only used to find nearby restaurants',
      'privacy_point2': '• We do not share your personal information with third parties',
      'privacy_point3': '• All preferences are stored locally on your device',
      'terms_intro': 'By using this app, you agree to our terms of service. This app is provided as-is for restaurant discovery purposes. Restaurant information may not always be up-to-date.',
      'help_how_to': 'How to use:',
      'help_step1': '• Tap "Pick Now" to get a random restaurant',
      'help_step2': '• Browse trending restaurants on the home screen',
      'help_step3': '• Add favorites by tapping the heart icon',
      'help_step4': '• Swipe left on favorites to remove them',
      'help_need_more': 'Need more help?',
      'help_contact': 'Contact us at: support@whatshouldIeat.hk',
      
      // Theme colors
      'orange': 'Orange',
      'pink': 'Pink',
      'purple': 'Purple',
      'teal': 'Teal',
      'blue': 'Blue',
      'theme_updated': 'Theme color updated',
      'dark_mode_enabled': 'Dark mode enabled',
      'dark_mode_disabled': 'Dark mode disabled',
      
      // Recent Picks Screen
      'recent_picks': 'Recent Picks',
      'no_recent_picks': 'No Recent Picks',
      'use_pick_for_me': 'Use "Pick for Me" to get random suggestions',
      'clear_history': 'Clear History',
      'clear_history_confirm': 'Are you sure you want to clear all recent picks?',
      
      // Collections Screen
      'collections': 'Collections',
      'create_collection': 'Create Collection',
      'use_template': 'Use Template',
      'collection_templates': 'Collection Templates',
      'choose_icon': 'Choose Icon:',
      'choose_collection_color': 'Choose Color:',
      'collection_name': 'Collection Name',
      'collection_description': 'Description (optional)',
      'enter_collection_name': 'Please enter a collection name',
      'collection_deleted': 'Collection deleted',
      'delete_collection': 'Delete Collection',
      'delete_collection_confirm': 'Delete "{0}"? This will not delete the restaurants.',
      'collection_created': '{0} created',
      
      // Visit History Screen
      'visit_history': 'Visit History',
      'visit_deleted': 'Visit deleted',
      'visit_statistics': 'Visit Statistics',
      'total_visits': 'Total Visits',
      'average_rating': 'Average Rating',
      'favorite_cuisine': 'Favorite Cuisine',
      'edit_visit': 'Edit Visit',
      'delete_visit': 'Delete Visit',
      'delete_visit_confirm': 'Are you sure you want to delete this visit?',
      'edit_visit_to': 'Edit Visit to {0}',
      'rating': 'Rating',
      'notes': 'Notes',
      'visit_updated': 'Visit updated successfully',
      'error_updating_visit': 'Error updating visit: {0}',
      'no_visits_yet': 'No visits yet',
      'log_visits_message': 'Log your restaurant visits to see them here',
      'view_statistics': 'View Statistics',
      
      // Statistics Screen
      'dining_statistics': 'Dining Statistics',
      'no_statistics': 'No statistics yet',
      'visit_restaurants_message': 'Visit restaurants to see your dining stats',
      'unique_restaurants': 'Unique Restaurants',
      'favorite_cuisines': 'Favorite Cuisines',
      'favorite_districts': 'Favorite Districts',
      'price_range_distribution': 'Price Range Distribution',
      'visits': 'visits',
      
      // Comparison Screen
      'compare_restaurants': 'Compare Restaurants',
      'no_restaurants_selected': 'No restaurants selected for comparison',
      'pick_this_one': 'Pick This One',
      
      // Profile Screen
      'activity': 'Activity',
      'view_visit_history': 'View your restaurant visits',
      'see_dining_insights': 'See your dining insights',
      'data_sync': 'Data Sync',
      'sync_data': 'Sync Data',
      'last_synced': 'Last synced: {0}',
      'not_synced_yet': 'Not synced yet',
      
      // Filter/Sort
      'showing_x_of_y_restaurants': 'Showing {0} of {1} restaurants',
      'showing_x_of_y_restaurant': 'Showing {0} of {1} restaurant',
      'x_restaurants_found': '{0} restaurants found',
      'x_restaurant_found': '{0} restaurant found',
      'filters': 'Filters',
      'filters_count': 'Filters ({0})',
      'sort': 'Sort',
      'sort_by': 'Sort by',
      'name_a_z': 'Name (A-Z)',
      'name_z_a': 'Name (Z-A)',
      'rating_high_low': 'Rating (High-Low)',
      'rating_low_high': 'Rating (Low-High)',
      'district_a_z': 'District (A-Z)',
      'minimum_rating': 'Minimum Rating',
      'any': 'Any',
      'price_range': 'Price Range',
      'district': 'District',
      'cuisine': 'Cuisine',
      'quick_filters': 'Quick Filters',
      'open_now_filter': 'Open Now',
      'show_only_open': 'Show only currently open restaurants',
      'visited_only': 'Visited Only',
      'show_only_visited': 'Show only restaurants you\'ve visited',
      'not_visited': 'Not Visited',
      'show_only_not_visited': 'Show only restaurants you haven\'t visited',
      'recently_added_favorites': 'Recently Added to Favorites',
      'show_favorites_x_days': 'Show favorites added in the last {0} days',
      'just_now': 'Just now',
      'minutes_ago': '{0}m ago',
      'hours_ago': '{0}h ago',
      'days_ago': '{0}d ago',
      
      // Error messages
      'error': 'Error: {0}',
    },
    'zh_TW': {
      // Common
      'app_name': '唔知食乜好?',
      'done': '完成',
      'close': '關閉',
      'cancel': '取消',
      'ok': '確定',
      'save': '儲存',
      'delete': '刪除',
      'edit': '編輯',
      'search': '搜尋',
      'clear': '清除',
      'undo': '復原',
      
      // Bottom Navigation
      'nav_home': '主頁',
      'nav_recent': '最近',
      'nav_favorites': '我的最愛',
      'nav_profile': '個人檔案',
      
      // Splash Screen
      'splash_title': '隨機選擇',
      'splash_subtitle': '讓機會決定你的下一餐',
      
      // Onboarding Screen
      'onboarding_title1': '設定你的喜好',
      'onboarding_subtitle1': '按價格、菜式或香港地區篩選。',
      'onboarding_title2': '一按即選',
      'onboarding_subtitle2': '讓命運選擇 — 不再有選擇困難。',
      'onboarding_title3': '直接前往',
      'onboarding_subtitle3': '點擊「導航」即可立即前往。',
      'get_started': '開始使用',
      
      // Auth Screen
      'welcome_back': '歡迎回來',
      'email': '電郵',
      'password': '密碼',
      'login': '登入',
      'or_continue_with': '或繼續使用',
      'new_here': '新用戶？建立帳戶',
      
      // Home Screen
      'hi_guest': '你好，訪客！',
      'search_hint': '按名稱或菜式搜尋...',
      'cafe': '咖啡廳',
      'fine_dining': '高級餐廳',
      'casual': '休閒餐廳',
      'fast_food': '快餐',
      'your_favorites': '你的最愛',
      'no_favorites_yet': '暫無最愛',
      'trending_in_hk': '香港熱門',
      'pick_now': '立即選擇',
      
      // Favorites Screen
      'my_favorites': '我的最愛',
      'no_favorites_title': '暫無最愛',
      'no_favorites_subtitle': '開始選擇並點擊愛心以儲存',
      'removed_from_favorites': '已從最愛中移除',
      'will_be_removed': '將在離開此頁面時移除',
      'clear_all_favorites': '清除所有最愛？',
      'clear_all_message': '這將移除所有餐廳從你的最愛。',
      'clear_all': '全部清除',
      
      // Result Screen
      'no_restaurant': '沒有提供餐廳。',
      'address': '地址',
      'hours': '營業時間',
      'open_now': '現正營業 • 晚上10:30關門',
      'get_direction': '取得路線',
      'pick_another': '再選一個',
      
      // Profile Screen
      'profile': '個人檔案',
      'guest_user': '訪客用戶',
      'picks': '選擇次數',
      'visited': '已到訪',
      'account': '帳戶',
      'edit_profile': '編輯個人檔案',
      'update_profile': '更新你的名稱、相片和簡介',
      'change_password': '更改密碼',
      'update_password': '更新你的密碼',
      'preferences': '偏好設定',
      'language': '語言',
      'dark_mode': '深色模式',
      'enabled': '已啟用',
      'disabled': '已停用',
      'theme_color': '主題顏色',
      'choose_color': '選擇你的應用程式顏色',
      'notifications': '通知',
      'manage_notifications': '管理通知偏好設定',
      'about': '關於',
      'about_app': '關於應用程式',
      'version': '版本 1.0.0',
      'privacy_policy': '私隱政策',
      'read_privacy': '閱讀我們的私隱政策',
      'help_support': '幫助與支援',
      'get_help': '取得幫助或報告問題',
      'log_out': '登出',
      'log_out_confirm': '你確定要登出嗎？',
      'logged_out': '已成功登出',
      
      // Settings Screen
      'settings': '設定',
      'appearance': '外觀',
      'light_mode': '淺色模式',
      'language_region': '語言與地區',
      'push_notifications': '推送通知',
      'receive_notifications': '接收關於新餐廳的通知',
      'sound': '聲音',
      'play_sound': '播放通知聲音',
      'location': '位置',
      'location_services': '位置服務',
      'allow_location': '允許應用程式存取你的位置',
      'privacy_security': '私隱與安全',
      'terms_of_service': '服務條款',
      'clear_cache': '清除快取',
      'free_storage': '釋放儲存空間',
      'rate_app': '為此應用程式評分',
      'thank_you': '感謝你的反饋！',
      'clear_cache_title': '清除快取',
      'clear_cache_message': '這將清除所有快取資料。你的最愛不會受到影響。',
      'cache_cleared': '快取已成功清除',
      
      // Dialogs
      'select_language': '選擇語言',
      'about_app_title': '關於唔知食乜好？',
      'about_app_desc': '幫你決定在香港食乜好的應用程式。',
      'about_app_tagline': '不再為「食什麼」而煩惱！',
      'privacy_intro': '我們重視你的私隱。此應用程式僅收集功能所需的最少資料。',
      'privacy_point1': '• 位置資料僅用於尋找附近的餐廳',
      'privacy_point2': '• 我們不會與第三方分享你的個人資料',
      'privacy_point3': '• 所有偏好設定都儲存在你的裝置上',
      'terms_intro': '使用此應用程式即表示你同意我們的服務條款。此應用程式按原樣提供，用於餐廳探索目的。餐廳資訊可能並非總是最新的。',
      'help_how_to': '使用方法：',
      'help_step1': '• 點擊「立即選擇」以獲取隨機餐廳',
      'help_step2': '• 在主頁瀏覽熱門餐廳',
      'help_step3': '• 點擊愛心圖示以新增最愛',
      'help_step4': '• 向左滑動以移除最愛',
      'help_need_more': '需要更多幫助？',
      'help_contact': '聯絡我們：support@whatshouldIeat.hk',
      
      // Theme colors
      'orange': '橙色',
      'pink': '粉紅色',
      'purple': '紫色',
      'teal': '青綠色',
      'blue': '藍色',
      'theme_updated': '主題顏色已更新',
      'dark_mode_enabled': '深色模式已啟用',
      'dark_mode_disabled': '深色模式已停用',
      
      // Recent Picks Screen
      'recent_picks': '最近選擇',
      'no_recent_picks': '沒有最近選擇',
      'use_pick_for_me': '使用「為我選擇」取得隨機建議',
      'clear_history': '清除歷史記錄',
      'clear_history_confirm': '你確定要清除所有最近選擇嗎？',
      
      // Collections Screen
      'collections': '收藏集',
      'create_collection': '建立收藏集',
      'use_template': '使用範本',
      'collection_templates': '收藏集範本',
      'choose_icon': '選擇圖示：',
      'choose_collection_color': '選擇顏色：',
      'collection_name': '收藏集名稱',
      'collection_description': '描述（選填）',
      'enter_collection_name': '請輸入收藏集名稱',
      'collection_deleted': '收藏集已刪除',
      'delete_collection': '刪除收藏集',
      'delete_collection_confirm': '刪除「{0}」？這不會刪除餐廳。',
      'collection_created': '已建立 {0}',
      
      // Visit History Screen
      'visit_history': '到訪記錄',
      'visit_deleted': '到訪記錄已刪除',
      'visit_statistics': '到訪統計',
      'total_visits': '總到訪次數',
      'average_rating': '平均評分',
      'favorite_cuisine': '最愛菜式',
      'edit_visit': '編輯到訪記錄',
      'delete_visit': '刪除到訪記錄',
      'delete_visit_confirm': '你確定要刪除此到訪記錄嗎？',
      'edit_visit_to': '編輯到訪 {0} 的記錄',
      'rating': '評分',
      'notes': '備註',
      'visit_updated': '到訪記錄已成功更新',
      'error_updating_visit': '更新到訪記錄時發生錯誤：{0}',
      'no_visits_yet': '暫無到訪記錄',
      'log_visits_message': '記錄你的餐廳到訪以在此查看',
      'view_statistics': '查看統計',
      
      // Statistics Screen
      'dining_statistics': '用餐統計',
      'no_statistics': '暫無統計資料',
      'visit_restaurants_message': '到訪餐廳以查看你的用餐統計',
      'unique_restaurants': '不同餐廳數量',
      'favorite_cuisines': '最愛菜式',
      'favorite_districts': '最愛地區',
      'price_range_distribution': '價格範圍分佈',
      'visits': '次到訪',
      
      // Comparison Screen
      'compare_restaurants': '比較餐廳',
      'no_restaurants_selected': '沒有選擇要比較的餐廳',
      'pick_this_one': '選擇這個',
      
      // Profile Screen
      'activity': '活動',
      'view_visit_history': '查看你的餐廳到訪記錄',
      'see_dining_insights': '查看你的用餐見解',
      'data_sync': '資料同步',
      'sync_data': '同步資料',
      'last_synced': '上次同步：{0}',
      'not_synced_yet': '尚未同步',
      
      // Filter/Sort
      'showing_x_of_y_restaurants': '顯示 {0} 間，共 {1} 間餐廳',
      'showing_x_of_y_restaurant': '顯示 {0} 間，共 {1} 間餐廳',
      'x_restaurants_found': '找到 {0} 間餐廳',
      'x_restaurant_found': '找到 {0} 間餐廳',
      'filters': '篩選',
      'filters_count': '篩選 ({0})',
      'sort': '排序',
      'sort_by': '排序方式',
      'name_a_z': '名稱 (A-Z)',
      'name_z_a': '名稱 (Z-A)',
      'rating_high_low': '評分 (高至低)',
      'rating_low_high': '評分 (低至高)',
      'district_a_z': '地區 (A-Z)',
      'minimum_rating': '最低評分',
      'any': '任何',
      'price_range': '價格範圍',
      'district': '地區',
      'cuisine': '菜式',
      'quick_filters': '快速篩選',
      'open_now_filter': '現正營業',
      'show_only_open': '只顯示現正營業的餐廳',
      'visited_only': '只顯示已到訪',
      'show_only_visited': '只顯示你已到訪的餐廳',
      'not_visited': '只顯示未到訪',
      'show_only_not_visited': '只顯示你未到訪的餐廳',
      'recently_added_favorites': '最近加入最愛',
      'show_favorites_x_days': '顯示最近 {0} 天加入的最愛',
      'just_now': '剛剛',
      'minutes_ago': '{0} 分鐘前',
      'hours_ago': '{0} 小時前',
      'days_ago': '{0} 天前',
      
      // Error messages
      'error': '錯誤：{0}',
    },
    'zh_CN': {
      // Common
      'app_name': '吃什么好呢?',
      'done': '完成',
      'close': '关闭',
      'cancel': '取消',
      'ok': '确定',
      'save': '保存',
      'delete': '删除',
      'edit': '编辑',
      'search': '搜索',
      'clear': '清除',
      'undo': '撤销',
      
      // Bottom Navigation
      'nav_home': '主页',
      'nav_recent': '最近',
      'nav_favorites': '我的收藏',
      'nav_profile': '个人资料',
      
      // Splash Screen
      'splash_title': '随机选择',
      'splash_subtitle': '让机会决定你的下一餐',
      
      // Onboarding Screen
      'onboarding_title1': '设定你的喜好',
      'onboarding_subtitle1': '按价格、菜式或香港地区筛选。',
      'onboarding_title2': '一按即选',
      'onboarding_subtitle2': '让命运选择 — 不再有选择困难。',
      'onboarding_title3': '直接前往',
      'onboarding_subtitle3': '点击「导航」即可立即前往。',
      'get_started': '开始使用',
      
      // Auth Screen
      'welcome_back': '欢迎回来',
      'email': '邮箱',
      'password': '密码',
      'login': '登录',
      'or_continue_with': '或继续使用',
      'new_here': '新用户？创建账户',
      
      // Home Screen
      'hi_guest': '你好，访客！',
      'search_hint': '按名称或菜式搜索...',
      'cafe': '咖啡厅',
      'fine_dining': '高级餐厅',
      'casual': '休闲餐厅',
      'fast_food': '快餐',
      'your_favorites': '你的收藏',
      'no_favorites_yet': '暂无收藏',
      'trending_in_hk': '香港热门',
      'pick_now': '立即选择',
      
      // Favorites Screen
      'my_favorites': '我的收藏',
      'no_favorites_title': '暂无收藏',
      'no_favorites_subtitle': '开始选择并点击爱心以保存',
      'removed_from_favorites': '已从收藏中移除',
      'will_be_removed': '将在离开此页面时移除',
      'clear_all_favorites': '清除所有收藏？',
      'clear_all_message': '这将移除所有餐厅从你的收藏。',
      'clear_all': '全部清除',
      
      // Result Screen
      'no_restaurant': '没有提供餐厅。',
      'address': '地址',
      'hours': '营业时间',
      'open_now': '现正营业 • 晚上10:30关门',
      'get_direction': '获取路线',
      'pick_another': '再选一个',
      
      // Profile Screen
      'profile': '个人资料',
      'guest_user': '访客用户',
      'picks': '选择次数',
      'visited': '已访问',
      'account': '账户',
      'edit_profile': '编辑个人资料',
      'update_profile': '更新你的名称、照片和简介',
      'change_password': '更改密码',
      'update_password': '更新你的密码',
      'preferences': '偏好设置',
      'language': '语言',
      'dark_mode': '深色模式',
      'enabled': '已启用',
      'disabled': '已停用',
      'theme_color': '主题颜色',
      'choose_color': '选择你的应用程序颜色',
      'notifications': '通知',
      'manage_notifications': '管理通知偏好设置',
      'about': '关于',
      'about_app': '关于应用程序',
      'version': '版本 1.0.0',
      'privacy_policy': '隐私政策',
      'read_privacy': '阅读我们的隐私政策',
      'help_support': '帮助与支持',
      'get_help': '获取帮助或报告问题',
      'log_out': '退出登录',
      'log_out_confirm': '你确定要退出登录吗？',
      'logged_out': '已成功退出登录',
      
      // Settings Screen
      'settings': '设置',
      'appearance': '外观',
      'light_mode': '浅色模式',
      'language_region': '语言与地区',
      'push_notifications': '推送通知',
      'receive_notifications': '接收关于新餐厅的通知',
      'sound': '声音',
      'play_sound': '播放通知声音',
      'location': '位置',
      'location_services': '位置服务',
      'allow_location': '允许应用程序访问你的位置',
      'privacy_security': '隐私与安全',
      'terms_of_service': '服务条款',
      'clear_cache': '清除缓存',
      'free_storage': '释放存储空间',
      'rate_app': '为此应用程序评分',
      'thank_you': '感谢你的反馈！',
      'clear_cache_title': '清除缓存',
      'clear_cache_message': '这将清除所有缓存数据。你的收藏不会受到影响。',
      'cache_cleared': '缓存已成功清除',
      
      // Dialogs
      'select_language': '选择语言',
      'about_app_title': '关于吃什么好呢？',
      'about_app_desc': '帮你决定在香港吃什么好的应用程序。',
      'about_app_tagline': '不再为「吃什么」而烦恼！',
      'privacy_intro': '我们重视你的隐私。此应用程序仅收集功能所需的最少数据。',
      'privacy_point1': '• 位置数据仅用于查找附近的餐厅',
      'privacy_point2': '• 我们不会与第三方分享你的个人信息',
      'privacy_point3': '• 所有偏好设置都存储在你的设备上',
      'terms_intro': '使用此应用程序即表示你同意我们的服务条款。此应用程序按原样提供，用于餐厅探索目的。餐厅信息可能并非总是最新的。',
      'help_how_to': '使用方法：',
      'help_step1': '• 点击「立即选择」以获取随机餐厅',
      'help_step2': '• 在主页浏览热门餐厅',
      'help_step3': '• 点击爱心图标以添加收藏',
      'help_step4': '• 向左滑动以移除收藏',
      'help_need_more': '需要更多帮助？',
      'help_contact': '联系我们：support@whatshouldIeat.hk',
      
      // Theme colors
      'orange': '橙色',
      'pink': '粉红色',
      'purple': '紫色',
      'teal': '青绿色',
      'blue': '蓝色',
      'theme_updated': '主题颜色已更新',
      'dark_mode_enabled': '深色模式已启用',
      'dark_mode_disabled': '深色模式已停用',
      
      // Recent Picks Screen
      'recent_picks': '最近选择',
      'no_recent_picks': '没有最近选择',
      'use_pick_for_me': '使用“为我选择”获取随机建议',
      'clear_history': '清除历史记录',
      'clear_history_confirm': '你确定要清除所有最近选择吗？',
      
      // Collections Screen
      'collections': '收藏集',
      'create_collection': '创建收藏集',
      'use_template': '使用模板',
      'collection_templates': '收藏集模板',
      'choose_icon': '选择图标：',
      'choose_collection_color': '选择颜色：',
      'collection_name': '收藏集名称',
      'collection_description': '描述（可选）',
      'enter_collection_name': '请输入收藏集名称',
      'collection_deleted': '收藏集已删除',
      'delete_collection': '删除收藏集',
      'delete_collection_confirm': '删除「{0}」？这不会删除餐厅。',
      'collection_created': '已创建 {0}',
      
      // Visit History Screen
      'visit_history': '访问记录',
      'visit_deleted': '访问记录已删除',
      'visit_statistics': '访问统计',
      'total_visits': '总访问次数',
      'average_rating': '平均评分',
      'favorite_cuisine': '最爱菜式',
      'edit_visit': '编辑访问记录',
      'delete_visit': '删除访问记录',
      'delete_visit_confirm': '你确定要删除此访问记录吗？',
      'edit_visit_to': '编辑访问 {0} 的记录',
      'rating': '评分',
      'notes': '备注',
      'visit_updated': '访问记录已成功更新',
      'error_updating_visit': '更新访问记录时发生错误：{0}',
      'no_visits_yet': '暂无访问记录',
      'log_visits_message': '记录你的餐厅访问以在此查看',
      'view_statistics': '查看统计',
      
      // Statistics Screen
      'dining_statistics': '用餐统计',
      'no_statistics': '暂无统计数据',
      'visit_restaurants_message': '访问餐厅以查看你的用餐统计',
      'unique_restaurants': '不同餐厅数量',
      'favorite_cuisines': '最爱菜式',
      'favorite_districts': '最爱地区',
      'price_range_distribution': '价格范围分布',
      'visits': '次访问',
      
      // Comparison Screen
      'compare_restaurants': '比较餐厅',
      'no_restaurants_selected': '没有选择要比较的餐厅',
      'pick_this_one': '选择这个',
      
      // Profile Screen
      'activity': '活动',
      'view_visit_history': '查看你的餐厅访问记录',
      'see_dining_insights': '查看你的用餐见解',
      'data_sync': '数据同步',
      'sync_data': '同步数据',
      'last_synced': '上次同步：{0}',
      'not_synced_yet': '尚未同步',
      
      // Filter/Sort
      'showing_x_of_y_restaurants': '显示 {0} 间，共 {1} 间餐厅',
      'showing_x_of_y_restaurant': '显示 {0} 间，共 {1} 间餐厅',
      'x_restaurants_found': '找到 {0} 间餐厅',
      'x_restaurant_found': '找到 {0} 间餐厅',
      'filters': '筛选',
      'filters_count': '筛选 ({0})',
      'sort': '排序',
      'sort_by': '排序方式',
      'name_a_z': '名称 (A-Z)',
      'name_z_a': '名称 (Z-A)',
      'rating_high_low': '评分 (高至低)',
      'rating_low_high': '评分 (低至高)',
      'district_a_z': '地区 (A-Z)',
      'minimum_rating': '最低评分',
      'any': '任何',
      'price_range': '价格范围',
      'district': '地区',
      'cuisine': '菜式',
      'quick_filters': '快速筛选',
      'open_now_filter': '现正营业',
      'show_only_open': '只显示现正营业的餐厅',
      'visited_only': '只显示已访问',
      'show_only_visited': '只显示你已访问的餐厅',
      'not_visited': '只显示未访问',
      'show_only_not_visited': '只显示你未访问的餐厅',
      'recently_added_favorites': '最近加入收藏',
      'show_favorites_x_days': '显示最近 {0} 天加入的收藏',
      'just_now': '刚刚',
      'minutes_ago': '{0} 分钟前',
      'hours_ago': '{0} 小时前',
      'days_ago': '{0} 天前',
      
      // Error messages
      'error': '错误：{0}',
    },
  };

  String translate(String key) {
    String languageCode = locale.languageCode;
    String? countryCode = locale.countryCode;
    
    // Handle Chinese variants
    String localeKey = languageCode;
    if (languageCode == 'zh') {
      if (countryCode == 'TW' || countryCode == 'HK') {
        localeKey = 'zh_TW';
      } else {
        localeKey = 'zh_CN';
      }
    }
    
    return _localizedValues[localeKey]?[key] ?? _localizedValues['en']?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
