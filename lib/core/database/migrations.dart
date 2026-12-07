import 'package:basket_run/core/constants/db_tables.dart';

/// Ordered SQLite schema migrations.
/// Never edit a shipped migration; append a new version instead.
const Map<int, List<String>> dbMigrations = {
  1: [
    '''
    CREATE TABLE ${DbTables.users} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      phone TEXT NOT NULL,
      email TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DbTables.addresses} (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      label TEXT NOT NULL,
      street TEXT NOT NULL,
      city TEXT NOT NULL,
      notes TEXT,
      is_default INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      FOREIGN KEY (user_id) REFERENCES ${DbTables.users}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.categories} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE ${DbTables.products} (
      id TEXT PRIMARY KEY,
      category_id TEXT NOT NULL,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      icon TEXT NOT NULL,
      barcode TEXT NOT NULL,
      rating REAL NOT NULL DEFAULT 4.8,
      review_count INTEGER NOT NULL DEFAULT 0,
      stock_qty INTEGER NOT NULL DEFAULT 0,
      is_organic INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (category_id) REFERENCES ${DbTables.categories}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.productVariants} (
      id TEXT PRIMARY KEY,
      product_id TEXT NOT NULL,
      label TEXT NOT NULL,
      subtitle TEXT NOT NULL,
      price_cents INTEGER NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (product_id) REFERENCES ${DbTables.products}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.cartItems} (
      id TEXT PRIMARY KEY,
      product_id TEXT NOT NULL,
      variant_id TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      substitution_pref TEXT NOT NULL DEFAULT 'similar_brand',
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (product_id) REFERENCES ${DbTables.products}(id) ON DELETE CASCADE,
      FOREIGN KEY (variant_id) REFERENCES ${DbTables.productVariants}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.shoppingLists} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DbTables.shoppingListItems} (
      id TEXT PRIMARY KEY,
      list_id TEXT NOT NULL,
      product_id TEXT NOT NULL,
      variant_id TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      substitution_pref TEXT NOT NULL DEFAULT 'similar_brand',
      FOREIGN KEY (list_id) REFERENCES ${DbTables.shoppingLists}(id) ON DELETE CASCADE,
      FOREIGN KEY (product_id) REFERENCES ${DbTables.products}(id) ON DELETE CASCADE,
      FOREIGN KEY (variant_id) REFERENCES ${DbTables.productVariants}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.orders} (
      id TEXT PRIMARY KEY,
      order_number TEXT NOT NULL,
      status TEXT NOT NULL,
      address_snapshot TEXT NOT NULL,
      slot_date TEXT NOT NULL,
      slot_window TEXT NOT NULL,
      payment_method TEXT NOT NULL,
      subtotal_cents INTEGER NOT NULL,
      delivery_fee_cents INTEGER NOT NULL,
      total_cents INTEGER NOT NULL,
      shopper_note TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DbTables.orderItems} (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      product_id TEXT NOT NULL,
      variant_id TEXT NOT NULL,
      product_name TEXT NOT NULL,
      variant_label TEXT NOT NULL,
      icon TEXT NOT NULL,
      unit_price_cents INTEGER NOT NULL,
      quantity INTEGER NOT NULL,
      substitution_pref TEXT NOT NULL DEFAULT 'similar_brand',
      FOREIGN KEY (order_id) REFERENCES ${DbTables.orders}(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE ${DbTables.supportMessages} (
      id TEXT PRIMARY KEY,
      order_id TEXT,
      sender TEXT NOT NULL,
      text TEXT NOT NULL,
      card_type TEXT,
      card_payload TEXT,
      created_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DbTables.supportTickets} (
      id TEXT PRIMARY KEY,
      order_id TEXT,
      subject TEXT NOT NULL,
      status TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
    ''',
    'CREATE INDEX idx_products_category ON ${DbTables.products}(category_id)',
    'CREATE INDEX idx_products_barcode ON ${DbTables.products}(barcode)',
    'CREATE INDEX idx_variants_product ON ${DbTables.productVariants}(product_id)',
    'CREATE INDEX idx_cart_product_variant ON ${DbTables.cartItems}(product_id, variant_id)',
    'CREATE INDEX idx_orders_created_at ON ${DbTables.orders}(created_at)',
  ],
  2: [
    '''
    UPDATE ${DbTables.users}
    SET name = 'Jordan Miller', email = 'jordan.miller@basketrun.app'
    WHERE name = 'Usama Channar'
    ''',
    '''
    UPDATE ${DbTables.supportMessages}
    SET text = 'Hi Jordan! 👋 I’m Basket Buddy, your 24/7 grocery support assistant. How can I help with Order #BR-1048 today?'
    WHERE id = 'msg_welcome_1'
    ''',
  ],
};
