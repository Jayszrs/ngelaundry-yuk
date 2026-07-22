class DatabaseTables {
  static const users = '''
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  username TEXT UNIQUE,
  password_hash TEXT,
  role TEXT,
  is_active INTEGER,
  created_at TEXT,
  updated_at TEXT
)''';

  static const customers = '''
CREATE TABLE customers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  name TEXT,
  phone TEXT,
  address TEXT,
  notes TEXT,
  created_at TEXT,
  updated_at TEXT
)''';

  static const serviceCategories = '''
CREATE TABLE service_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  description TEXT,
  is_active INTEGER,
  created_at TEXT,
  updated_at TEXT
)''';

  static const services = '''
CREATE TABLE services (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category_id INTEGER,
  name TEXT,
  unit TEXT,
  price REAL,
  estimated_hours INTEGER,
  is_active INTEGER,
  created_at TEXT,
  updated_at TEXT
)''';

  static const laundryOrders = '''
CREATE TABLE laundry_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_number TEXT UNIQUE,
  customer_id INTEGER,
  cashier_id INTEGER,
  status TEXT,
  payment_status TEXT,
  subtotal REAL,
  discount_type TEXT,
  discount_value REAL,
  discount_total REAL,
  tax_percent REAL,
  tax_total REAL,
  grand_total REAL,
  paid_amount REAL,
  change_amount REAL,
  remaining_amount REAL,
  payment_method TEXT,
  notes TEXT,
  created_at TEXT,
  due_at TEXT,
  completed_at TEXT,
  updated_at TEXT
)''';

  static const orderItems = '''
CREATE TABLE order_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER,
  service_id INTEGER,
  category_name TEXT,
  service_name TEXT,
  item_name TEXT,
  unit TEXT,
  quantity REAL,
  unit_price REAL,
  subtotal REAL,
  notes TEXT,
  created_at TEXT
)''';

  static const payments = '''
CREATE TABLE payments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER,
  amount REAL,
  method TEXT,
  payment_status TEXT,
  paid_at TEXT,
  created_by INTEGER,
  notes TEXT
)''';

  static const settings = '''
CREATE TABLE settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  key TEXT UNIQUE,
  value TEXT,
  updated_at TEXT
)''';

  static const auditLogs = '''
CREATE TABLE audit_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  username TEXT,
  role TEXT,
  action TEXT,
  description TEXT,
  created_at TEXT
)''';
}
