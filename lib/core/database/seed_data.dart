import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/constants/db_tables.dart';
import 'package:sqflite/sqflite.dart';

/// Populates the local SQLite database with realistic demo data on first run.
Future<void> seedInitialData(DatabaseExecutor db, int nowMs) async {
  final existingCategories = await db.query(DbTables.categories, limit: 1);
  if (existingCategories.isNotEmpty) {
    return;
  }

  // 1. Demo User & Addresses
  await db.insert(DbTables.users, {
    'id': AppConstants.demoUserId,
    'name': 'Jordan Miller',
    'phone': '+1 (415) 890-4421',
    'email': 'jordan.miller@basketrun.app',
    'created_at': nowMs,
    'updated_at': nowMs,
  });

  await db.insert(DbTables.addresses, {
    'id': 'addr_home',
    'user_id': AppConstants.demoUserId,
    'label': 'Home',
    'street': '742 Evergreen Terrace, Apt 4B',
    'city': 'San Francisco, CA 94107',
    'notes': 'Gate code #4821 · Leave at front porch',
    'is_default': 1,
    'created_at': nowMs,
  });

  await db.insert(DbTables.addresses, {
    'id': 'addr_office',
    'user_id': AppConstants.demoUserId,
    'label': 'Office',
    'street': '550 Market St, Floor 6',
    'city': 'San Francisco, CA 94104',
    'notes': 'Drop off with lobby reception',
    'is_default': 0,
    'created_at': nowMs,
  });

  // 2. Categories
  final categories = [
    {'id': 'cat_fruits', 'name': 'Fruits', 'icon': '🍓', 'sort_order': 1},
    {'id': 'cat_veggies', 'name': 'Veggies', 'icon': '🥑', 'sort_order': 2},
    {'id': 'cat_dairy', 'name': 'Dairy', 'icon': '🥛', 'sort_order': 3},
    {'id': 'cat_bakery', 'name': 'Bakery', 'icon': '🥖', 'sort_order': 4},
    {'id': 'cat_meat', 'name': 'Meat', 'icon': '🥩', 'sort_order': 5},
    {'id': 'cat_drinks', 'name': 'Drinks', 'icon': '🧃', 'sort_order': 6},
    {'id': 'cat_pantry', 'name': 'Pantry', 'icon': '🍝', 'sort_order': 7},
    {'id': 'cat_snacks', 'name': 'Snacks', 'icon': '🥨', 'sort_order': 8},
  ];
  for (final cat in categories) {
    await db.insert(DbTables.categories, cat);
  }

  // 3. Products & Variants (includes in-stock, low-stock, and out-of-stock)
  final products = [
    {
      'id': 'prod_avocado',
      'category_id': 'cat_veggies',
      'name': 'Organic Hass Avocados',
      'description': 'Hand-picked California Hass avocados. Creamy texture, ready to eat in 1–2 days.',
      'icon': '🥑',
      'barcode': '049000010011',
      'rating': 4.9,
      'review_count': 128,
      'stock_qty': 18,
      'is_organic': 1,
    },
    {
      'id': 'prod_milk',
      'category_id': 'cat_dairy',
      'name': 'Organic Whole Milk',
      'description': 'Pasture-raised grass-fed whole milk, gently pasteurized for rich farm-fresh taste.',
      'icon': '🥛',
      'barcode': '049000028904',
      'rating': 4.8,
      'review_count': 94,
      'stock_qty': 3, // Low stock
      'is_organic': 1,
    },
    {
      'id': 'prod_strawberries',
      'category_id': 'cat_fruits',
      'name': 'Organic Strawberries',
      'description':
          'Sweet sun-ripened coastal berries picked at peak sweetness.',
      'icon': '🍓',
      'barcode': '049000030025',
      'rating': 4.7,
      'review_count': 61,
      'stock_qty': 0, // Out of stock
      'is_organic': 1,
    },
    {
      'id': 'prod_sourdough',
      'category_id': 'cat_bakery',
      'name': 'Sourdough Country Loaf',
      'description': 'Naturally leavened 24-hour fermented artisan sourdough baked fresh every morning.',
      'icon': '🥖',
      'barcode': '049000040032',
      'rating': 4.9,
      'review_count': 210,
      'stock_qty': 12,
      'is_organic': 0,
    },
    {
      'id': 'prod_eggs',
      'category_id': 'cat_dairy',
      'name': 'Free-Range Brown Eggs',
      'description': 'Grade A large brown eggs from pasture-raised hens with deep golden yolks.',
      'icon': '🥚',
      'barcode': '049000050049',
      'rating': 4.8,
      'review_count': 142,
      'stock_qty': 14,
      'is_organic': 1,
    },
    {
      'id': 'prod_bananas',
      'category_id': 'cat_fruits',
      'name': 'Fair-Trade Bananas',
      'description': 'Naturally sweet, potassium-rich bananas ideal for smoothies and snacks.',
      'icon': '🍌',
      'barcode': '049000060056',
      'rating': 4.6,
      'review_count': 87,
      'stock_qty': 25,
      'is_organic': 1,
    },
    {
      'id': 'prod_broccoli',
      'category_id': 'cat_veggies',
      'name': 'Crisp Broccoli Crowns',
      'description': 'Vibrant green crowns harvested fresh for roasting, steaming, or stir-fries.',
      'icon': '🥦',
      'barcode': '049000070063',
      'rating': 4.7,
      'review_count': 53,
      'stock_qty': 4, // Low stock
      'is_organic': 1,
    },
    {
      'id': 'prod_chicken',
      'category_id': 'cat_meat',
      'name': 'Air-Chilled Chicken Breast',
      'description':
          'Boneless, skinless chicken breasts raised without antibiotics.',
      'icon': '🍗',
      'barcode': '049000080070',
      'rating': 4.8,
      'review_count': 76,
      'stock_qty': 10,
      'is_organic': 0,
    },
    {
      'id': 'prod_oj',
      'category_id': 'cat_drinks',
      'name': 'Cold-Pressed Orange Juice',
      'description':
          '100% pure Valencia oranges pressed daily with zero added sugar.',
      'icon': '🧃',
      'barcode': '049000090087',
      'rating': 4.9,
      'review_count': 115,
      'stock_qty': 9,
      'is_organic': 1,
    },
    {
      'id': 'prod_pasta',
      'category_id': 'cat_pantry',
      'name': 'Bronze-Die Rigatoni',
      'description': 'Italian durum wheat pasta extruded through bronze dies to hold sauce.',
      'icon': '🍝',
      'barcode': '049000100094',
      'rating': 4.8,
      'review_count': 64,
      'stock_qty': 20,
      'is_organic': 0,
    },
    {
      'id': 'prod_pretzels',
      'category_id': 'cat_snacks',
      'name': 'Sea Salt Sourdough Pretzels',
      'description': 'Kettle-baked crunchy twists dusted with flaky Mediterranean sea salt.',
      'icon': '🥨',
      'barcode': '049000110101',
      'rating': 4.6,
      'review_count': 48,
      'stock_qty': 16,
      'is_organic': 0,
    },
    {
      'id': 'prod_croissant',
      'category_id': 'cat_bakery',
      'name': 'All-Butter Croissants',
      'description': 'Flaky, golden French-style croissants laminated with cultured butter.',
      'icon': '🥐',
      'barcode': '049000120118',
      'rating': 4.9,
      'review_count': 133,
      'stock_qty': 7,
      'is_organic': 0,
    },
  ];
  for (final prod in products) {
    await db.insert(DbTables.products, prod);
  }

  final variants = [
    // Avocados
    {
      'id': 'var_avo_250',
      'product_id': 'prod_avocado',
      'label': '250g',
      'subtitle': '1–2 pcs',
      'price_cents': 240,
      'is_default': 0,
    },
    {
      'id': 'var_avo_500',
      'product_id': 'prod_avocado',
      'label': '500g',
      'subtitle': '3 pcs',
      'price_cents': 450,
      'is_default': 1,
    },
    {
      'id': 'var_avo_1kg',
      'product_id': 'prod_avocado',
      'label': '1 kg',
      'subtitle': '6 pcs · Save 9%',
      'price_cents': 820,
      'is_default': 0,
    },
    // Milk
    {
      'id': 'var_milk_1l',
      'product_id': 'prod_milk',
      'label': '1 Liter',
      'subtitle': 'Carton',
      'price_cents': 380,
      'is_default': 1,
    },
    {
      'id': 'var_milk_2l',
      'product_id': 'prod_milk',
      'label': '2 Liters',
      'subtitle': 'Family jug',
      'price_cents': 690,
      'is_default': 0,
    },
    // Strawberries
    {
      'id': 'var_berry_400',
      'product_id': 'prod_strawberries',
      'label': '400g',
      'subtitle': 'Punnet',
      'price_cents': 520,
      'is_default': 1,
    },
    // Sourdough
    {
      'id': 'var_bread_600',
      'product_id': 'prod_sourdough',
      'label': '600g',
      'subtitle': 'Whole loaf',
      'price_cents': 490,
      'is_default': 1,
    },
    {
      'id': 'var_bread_sliced',
      'product_id': 'prod_sourdough',
      'label': '600g Sliced',
      'subtitle': 'Thick cut',
      'price_cents': 510,
      'is_default': 0,
    },
    // Eggs
    {
      'id': 'var_eggs_6',
      'product_id': 'prod_eggs',
      'label': '6 count',
      'subtitle': 'Half dozen',
      'price_cents': 310,
      'is_default': 0,
    },
    {
      'id': 'var_eggs_12',
      'product_id': 'prod_eggs',
      'label': '12 count',
      'subtitle': 'Dozen',
      'price_cents': 540,
      'is_default': 1,
    },
    // Bananas
    {
      'id': 'var_ban_500',
      'product_id': 'prod_bananas',
      'label': '500g',
      'subtitle': '4–5 pcs',
      'price_cents': 180,
      'is_default': 1,
    },
    {
      'id': 'var_ban_1kg',
      'product_id': 'prod_bananas',
      'label': '1 kg',
      'subtitle': 'Bunch',
      'price_cents': 320,
      'is_default': 0,
    },
    // Broccoli
    {
      'id': 'var_broc_400',
      'product_id': 'prod_broccoli',
      'label': '400g',
      'subtitle': '2 crowns',
      'price_cents': 290,
      'is_default': 1,
    },
    // Chicken
    {
      'id': 'var_chk_500',
      'product_id': 'prod_chicken',
      'label': '500g',
      'subtitle': '2 breasts',
      'price_cents': 790,
      'is_default': 1,
    },
    {
      'id': 'var_chk_1kg',
      'product_id': 'prod_chicken',
      'label': '1 kg',
      'subtitle': 'Value pack',
      'price_cents': 1450,
      'is_default': 0,
    },
    // OJ
    {
      'id': 'var_oj_500',
      'product_id': 'prod_oj',
      'label': '500 ml',
      'subtitle': 'Chilled bottle',
      'price_cents': 420,
      'is_default': 1,
    },
    {
      'id': 'var_oj_1l',
      'product_id': 'prod_oj',
      'label': '1 Liter',
      'subtitle': 'Family bottle',
      'price_cents': 740,
      'is_default': 0,
    },
    // Pasta
    {
      'id': 'var_pasta_500',
      'product_id': 'prod_pasta',
      'label': '500g',
      'subtitle': 'Box',
      'price_cents': 340,
      'is_default': 1,
    },
    // Pretzels
    {
      'id': 'var_pretz_250',
      'product_id': 'prod_pretzels',
      'label': '250g',
      'subtitle': 'Resealable bag',
      'price_cents': 360,
      'is_default': 1,
    },
    // Croissant
    {
      'id': 'var_crois_4',
      'product_id': 'prod_croissant',
      'label': '4-pack',
      'subtitle': 'Bakery box',
      'price_cents': 650,
      'is_default': 1,
    },
  ];
  for (final v in variants) {
    await db.insert(DbTables.productVariants, v);
  }

  // 4. Pre-seeded Reusable Shopping Lists
  await db.insert(DbTables.shoppingLists, {
    'id': 'list_weekly',
    'name': 'Weekly Essentials',
    'icon': '🥬',
    'created_at': nowMs - 86400000 * 5,
    'updated_at': nowMs - 86400000,
  });
  await db.insert(DbTables.shoppingLists, {
    'id': 'list_brunch',
    'name': 'Sunday Brunch',
    'icon': '🥐',
    'created_at': nowMs - 86400000 * 10,
    'updated_at': nowMs - 86400000 * 2,
  });

  final listItems = [
    {
      'id': 'li_1',
      'list_id': 'list_weekly',
      'product_id': 'prod_avocado',
      'variant_id': 'var_avo_500',
      'quantity': 2,
      'substitution_pref': 'similar_brand',
    },
    {
      'id': 'li_2',
      'list_id': 'list_weekly',
      'product_id': 'prod_milk',
      'variant_id': 'var_milk_1l',
      'quantity': 1,
      'substitution_pref': 'refund',
    },
    {
      'id': 'li_3',
      'list_id': 'list_weekly',
      'product_id': 'prod_sourdough',
      'variant_id': 'var_bread_600',
      'quantity': 1,
      'substitution_pref': 'call_me',
    },
    {
      'id': 'li_4',
      'list_id': 'list_weekly',
      'product_id': 'prod_eggs',
      'variant_id': 'var_eggs_12',
      'quantity': 1,
      'substitution_pref': 'similar_brand',
    },
    {
      'id': 'li_5',
      'list_id': 'list_brunch',
      'product_id': 'prod_croissant',
      'variant_id': 'var_crois_4',
      'quantity': 1,
      'substitution_pref': 'similar_brand',
    },
    {
      'id': 'li_6',
      'list_id': 'list_brunch',
      'product_id': 'prod_oj',
      'variant_id': 'var_oj_1l',
      'quantity': 1,
      'substitution_pref': 'refund',
    },
  ];
  for (final li in listItems) {
    await db.insert(DbTables.shoppingListItems, li);
  }

  // 5. Demo Orders (1 active + 1 delivered past order for One-Tap Reorder)
  await db.insert(DbTables.orders, {
    'id': 'ord_active_1048',
    'order_number': 'BR-1048',
    'status': 'packing',
    'address_snapshot': 'Home · 742 Evergreen Terrace, Apt 4B',
    'slot_date': 'Today',
    'slot_window': '4:00 – 6:00 PM',
    'payment_method': 'Visa •••• 4242',
    'subtotal_cents': 1770,
    'delivery_fee_cents': 0,
    'total_cents': 1770,
    'shopper_note': 'Shopper Alex: Picked ripe Hass avocados per your rule.',
    'created_at': nowMs - 3600000,
    'updated_at': nowMs - 900000,
  });

  await db.insert(DbTables.orderItems, {
    'id': 'oi_1',
    'order_id': 'ord_active_1048',
    'product_id': 'prod_avocado',
    'variant_id': 'var_avo_500',
    'product_name': 'Organic Hass Avocados',
    'variant_label': '500g',
    'icon': '🥑',
    'unit_price_cents': 450,
    'quantity': 2,
    'substitution_pref': 'similar_brand',
  });
  await db.insert(DbTables.orderItems, {
    'id': 'oi_2',
    'order_id': 'ord_active_1048',
    'product_id': 'prod_milk',
    'variant_id': 'var_milk_1l',
    'product_name': 'Organic Whole Milk',
    'variant_label': '1 Liter',
    'icon': '🥛',
    'unit_price_cents': 380,
    'quantity': 1,
    'substitution_pref': 'refund',
  });
  await db.insert(DbTables.orderItems, {
    'id': 'oi_3',
    'order_id': 'ord_active_1048',
    'product_id': 'prod_sourdough',
    'variant_id': 'var_bread_600',
    'product_name': 'Sourdough Country Loaf',
    'variant_label': '600g',
    'icon': '🥖',
    'unit_price_cents': 490,
    'quantity': 1,
    'substitution_pref': 'call_me',
  });

  await db.insert(DbTables.orders, {
    'id': 'ord_past_1042',
    'order_number': 'BR-1042',
    'status': 'delivered',
    'address_snapshot': 'Home · 742 Evergreen Terrace, Apt 4B',
    'slot_date': 'Nov 28',
    'slot_window': '6:00 – 8:00 PM',
    'payment_method': 'Apple Pay',
    'subtotal_cents': 1970,
    'delivery_fee_cents': 299,
    'total_cents': 2269,
    'shopper_note': 'Delivered at front porch.',
    'created_at': nowMs - 86400000 * 9,
    'updated_at': nowMs - 86400000 * 9,
  });

  await db.insert(DbTables.orderItems, {
    'id': 'oi_4',
    'order_id': 'ord_past_1042',
    'product_id': 'prod_eggs',
    'variant_id': 'var_eggs_12',
    'product_name': 'Free-Range Brown Eggs',
    'variant_label': '12 count',
    'icon': '🥚',
    'unit_price_cents': 540,
    'quantity': 1,
    'substitution_pref': 'similar_brand',
  });
  await db.insert(DbTables.orderItems, {
    'id': 'oi_5',
    'order_id': 'ord_past_1042',
    'product_id': 'prod_chicken',
    'variant_id': 'var_chk_500',
    'product_name': 'Air-Chilled Chicken Breast',
    'variant_label': '500g',
    'icon': '🍗',
    'unit_price_cents': 790,
    'quantity': 1,
    'substitution_pref': 'refund',
  });
  await db.insert(DbTables.orderItems, {
    'id': 'oi_6',
    'order_id': 'ord_past_1042',
    'product_id': 'prod_croissant',
    'variant_id': 'var_crois_4',
    'product_name': 'All-Butter Croissants',
    'variant_label': '4-pack',
    'icon': '🥐',
    'unit_price_cents': 650,
    'quantity': 1,
    'substitution_pref': 'similar_brand',
  });

  // 6. Initial Support Bot Greeting
  await db.insert(DbTables.supportMessages, {
    'id': 'msg_welcome_1',
    'order_id': 'ord_active_1048',
    'sender': 'bot',
    'text': 'Hi Jordan! 👋 I’m Basket Buddy, your 24/7 grocery support assistant. How can I help with Order #BR-1048 today?',
    'card_type': null,
    'card_payload': null,
    'created_at': nowMs - 60000,
  });
}
