import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class TripData {
  int? id;
  String date;
  double income;
  double totalExpenses;
  double netProfit;
  double crewShare;
  double salaryPerPerson;
  String expenseItemsJson;

  TripData({
    this.id,
    required this.date,
    required this.income,
    required this.totalExpenses,
    required this.netProfit,
    required this.crewShare,
    required this.salaryPerPerson,
    required this.expenseItemsJson,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'income': income,
      'totalExpenses': totalExpenses,
      'netProfit': netProfit,
      'crewShare': crewShare,
      'salaryPerPerson': salaryPerPerson,
      'expenseItemsJson': expenseItemsJson,
    };
  }

  factory TripData.fromMap(Map<String, dynamic> map) {
    return TripData(
      id: map['id'],
      date: map['date'],
      income: map['income'],
      totalExpenses: map['totalExpenses'],
      netProfit: map['netProfit'],
      crewShare: map['crewShare'],
      salaryPerPerson: map['salaryPerPerson'],
      expenseItemsJson: map['expenseItemsJson'],
    );
  }
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dinadi_boat.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE trips (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      income REAL NOT NULL,
      totalExpenses REAL NOT NULL,
      netProfit REAL NOT NULL,
      crewShare REAL NOT NULL,
      salaryPerPerson REAL NOT NULL,
      expenseItemsJson TEXT NOT NULL
    )
    ''');
  }

  Future<int> createTrip(TripData trip) async {
    final db = await instance.database;
    return await db.insert('trips', trip.toMap());
  }

  Future<List<TripData>> getAllTrips() async {
    final db = await instance.database;
    final result = await db.query('trips', orderBy: 'date DESC');
    return result.map((json) => TripData.fromMap(json)).toList();
  }

  Future<int> deleteTrip(int id) async {
    final db = await instance.database;
    return await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}
