import 'dart:io';

import 'package:favourite_places_12/models/place.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:path_provider/path_provider.dart' as syspaths;
import "package:path/path.dart" as path;
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sqflite.dart';

Future<Database> _getDatabase() async {
  final dbPath = await sql
      .getDatabasesPath(); //yields the path of the database on the device.
  final db = await sql.openDatabase(
    path.join(
      dbPath,
      "places.db",
    ), //opens a database named places.db(ending should be .db) in the dbPath.
    //If the places.db is not an existing db, it gets created and opened in this line of code only.
    onCreate: (db, version) {
      //this fn gets executed when the above places.db database is created for the
      //first time. So if the places.db is not found and its creating in the above line of code, in that case
      //this fn gets executed. And this fn is executed to do some initial setup work.
      // Now for that to perform that work, you should actually return a future in your function. So here, we
      //should return something. And that something should in the end be the result of executing a so-called
      //database query. A query that should be executed initially when the database is created to make sure it's
      //configured appropriately. For that, we can use this db value which we're getting as paramter inside onCreate fn, which in the end
      //gives us access to the database that was just created.
      return db.execute(
        "CREATE TABLE user_places(id TEXT PRIMARY KEY, title TEXT, image TEXT, lat REAL, lng REAL, address TEXT)",
      ); //This string is a query and the name user_places is upto u. Inside parenthesis, we shld give the columns or the fields that make up this table. IN that we have given id of type TEXT which will be our PRIMARY KEY which is the unique identifier of an entry in that table. Also evn image type also given as TEXT because we are storing only the image path and not the entirefile. For lat and lng, we have given type as REAL since in sql, for number with decimal value we use REAL as type.
    },
    version: 1,

    //       📘 SQFLITE DATABASE VERSION – FULL EXPLANATION (FOR BEGINNERS)
    // 🔹 What is the version parameter?
    // In openDatabase(), the version: parameter represents the schema version of your database.

    // openDatabase(
    //   pathToDB,
    //   version: 1,
    //   onCreate: ...,
    // );

    // A “schema” means:
    // table names
    // table structure
    // column names & types
    // number of tables

    // version is just a number (1, 2, 3…) that tells sqflite what version of the database structure your app expects.

    // 🔹 Why do we need versioning?
    // Apps evolve.
    // You might later want to:
    // add a new column
    // remove a column
    // create another table
    // rename something

    // If users already installed your app earlier, their local SQLite database won't magically update itself.
    // So sqflite needs a way to:
    // know old database version
    // compare with new version
    // and then decide how to update the structure
    // This is done using version, onCreate, and onUpgrade.

    // 🔹 When is onCreate() called?
    // onCreate() runs ONLY when the database is created for the first time.
    // This happens if:
    // the database file (places.db) does not exist anywhere in the device
    // OR the user freshly installed the app
    // Example:
    // onCreate: (db, version) {
    //   return db.execute(
    //     "CREATE TABLE user_places(id TEXT PRIMARY KEY, title TEXT, image TEXT, lat REAL, lng REAL, address TEXT)"
    //   );
    // };
    // This creates your tables.

    // 🔹 What if you later want to change the database?
    // Let’s say your first version was:
    // version: 1
    // And you used:
    // CREATE TABLE user_places(id TEXT PRIMARY KEY, title TEXT)
    // Later you decide:
    // “I need to add lat, lng, and address columns.”
    // You CANNOT change the original table creation query, because existing users already have version 1 installed.
    // So you increase version to 2:
    // version: 2,
    // Now sqflite will trigger:
    // ✔️ onUpgrade(oldVersion, newVersion)
    // This runs automatically when:
    // new version > old version
    // Example:
    // onUpgrade: (db, oldVersion, newVersion) async {
    //   if (oldVersion == 1) {
    //     await db.execute("ALTER TABLE user_places ADD COLUMN lat REAL");
    //     await db.execute("ALTER TABLE user_places ADD COLUMN lng REAL");
    //     await db.execute("ALTER TABLE user_places ADD COLUMN address TEXT");
    //   }
    // }
    // This upgrades old users’ tables without deleting their existing data.

    // 🔹 What is onDowngrade()?
    // Called if:
    // new version < old version
    // This normally doesn't happen unless you manually downgrade.
    // Most apps either ignore it or use:
    // onDowngrade: onDatabaseDowngradeDelete,
    // This drops the existing DB and recreates it.

    // 🔹 Summary of How Versioning Works
    // Situation	What happens
    // Database file does NOT exist	onCreate() runs
    // Database exists AND newVersion > oldVersion	onUpgrade() runs
    // Database exists AND newVersion < oldVersion	onDowngrade() runs
    // Database exists AND version is same	Nothing runs
    // 🔹 A Complete Example Setup (Copy–Paste Template)
    // final database = await openDatabase(
    //   path.join(dbPath, "places.db"),
    //   version: 2,

    //   onCreate: (db, version) async {
    //     // Called only once — first install
    //     await db.execute("""
    //       CREATE TABLE user_places(
    //         id TEXT PRIMARY KEY,
    //         title TEXT,
    //         image TEXT,
    //         lat REAL,
    //         lng REAL,
    //         address TEXT
    //       )
    //     """);
    //   },

    //   onUpgrade: (db, oldVersion, newVersion) async {
    //     // Called only when oldVersion < newVersion

    //     if (oldVersion == 1) {
    //       // Upgrading from version 1 → 2
    //       await db.execute("ALTER TABLE user_places ADD COLUMN lat REAL");
    //       await db.execute("ALTER TABLE user_places ADD COLUMN lng REAL");
    //       await db.execute("ALTER TABLE user_places ADD COLUMN address TEXT");
    //     }
    //   },

    //   onDowngrade: onDatabaseDowngradeDelete,
    // );

    // 🔹 Final Quick Revision

    // version = schema version of your DB
    // onCreate = run once when database is first created
    // onUpgrade = run when version increases
    // Add new columns using ALTER TABLE
    // Never delete user data unless using onDatabaseDowngradeDelete
    // Always bump the version number when you modify table structure
  );
  return db;
}

class UserPlacesNotifier extends StateNotifier<List<Place>> {
  UserPlacesNotifier() : super(const []);

  Future<void> loadPlaces() async {
    final db = await _getDatabase();
    final data = await db.query(
      "user_places",
    ); //getting the data from this database
    final places = data
        .map(
          (row) => Place(
            id:
                row["id"]
                    as String, // this is posssible now because inside Place class constructor fn, we have given an id variable also other than default geenrating value for id using uuid. Its done to solve this issue. Now we can assign the id value from the database to the id by creating an id like that.
            title: row["title"] as String,
            image: File(row["image"] as String),
            location: PlaceLocation(
              latitude: row["lat"] as double,
              longitude: row["lng"] as double,
              address: row["address"] as String,
            ),
          ),
        )
        .toList();

    state = places;
  }

  void addPlace(String title, File image, PlaceLocation location) async {
    final appDir = await syspaths.getApplicationDocumentsDirectory();
    final filename = path.basename(image.path);
    final copiedImage = await image.copy("${appDir.path}/$filename");
    //✅ Line 12: getApplicationDocumentsDirectory()
    // What it does
    // Asks the OS (Android/iOS) for a safe folder inside your app where you can store files permanently.
    // This folder belongs only to your app and won’t be deleted unless the user uninstalls your app.
    // Why it’s needed
    // Because the image file you get from the user could be in a temporary folder that may be deleted at any time.
    // So you must save a copy inside your app’s private storage.
    // Think of it like:
    // “Give me a safe, permanent folder for my app to store things.”

    // ✅ Line 13: path.basename(image.path)
    // What it does
    // Extracts only the filename from the full file path.
    // Example:
    // If image.path is:
    // /storage/emulated/0/DCIM/Camera/IMG_20250120_152030.jpg
    // Then:
    // path.basename(image.path)
    // returns:
    // IMG_20250120_152030.jpg
    // Why it’s needed
    // When copying the file, you want to keep the same filename, not the entire folder path.
    // Think of it like:
    // “From the full path, give me just the name of the file.”

    // ✅ Line 14: image.copy("${appDir.path}/$filename")
    // What it does
    // Creates a new copy of the image inside your app's documents directory.
    // So if your app directory is:
    // /data/user/0/com.example.app/documents
    // The image gets copied to:
    // /data/user/0/com.example.app/documents/IMG_20250120_152030.jpg
    // Why it’s needed
    // Because the original image might be temporary.
    // To ensure the image is permanently stored, you copy it to your own folder.
    // Think of it like:
    // “Take the selected photo and store a permanent copy inside my app.”
    final newPlace = Place(
      title: title,
      image: copiedImage,
      location: location,
    );

    final db = await _getDatabase();
    db.insert("user_places", {
      //inserting or assgning values to the columns in the database created above.
      "id": newPlace
          .id, //key name should be same as the column name in the db(user_places) created above
      "title": newPlace.title,
      "image": newPlace.image.path,
      "lat": newPlace.location.latitude,
      "lng": newPlace.location.longitude,
      "address": newPlace.location.address,
    });
    state = [...state, newPlace];
  }

  Future<void> removePlace(String placeId) async {
    final db = await _getDatabase();
    await db.delete("user_places", where: "id = ?", whereArgs: [placeId]);
    state = state.where((place) => place.id != placeId).toList();
  }
}

final userPlacesProvider = StateNotifierProvider((ref) => UserPlacesNotifier());

// 📘 SQFLITE — DATABASE VERSION, ONCREATE, ONUPGRADE (BEGINNER-FRIENDLY NOTES)

// (Copy–Paste Ready Revision Sheet)

// 🔥 1. What is SQLite?

// SQLite is a local database stored inside your app.
// It stores data in tables (rows + columns) just like MySQL or PostgreSQL.

// Example:
// A table called user_places might have:

// | id | title | image | lat | lng | address |

// 🔥 2. What is openDatabase()?

// This function opens or creates a local database file.

// Example:

// openDatabase(
//   pathToDB,
//   version: 1,
//   onCreate: ...,
// );

// If the database doesn’t exist, it gets created.
// If it exists, sqflite checks the version to see if an upgrade is needed.

// 🔥 3. What does version: mean?

// version represents the schema version.

// ➡️ Schema = table structure
// (columns, table names, field types, etc.)

// Example:

// version: 1

// This means:

// “My database structure is currently version 1.”

// Sqflite saves this number inside the database file so it knows what structure the user already has.

// 🔥 4. When does onCreate() run?

// onCreate() runs ONLY ONCE in the entire life of the app —
// → the first time the database file is created.

// Example:

// onCreate: (db, version) {
//   return db.execute("""
//     CREATE TABLE user_places(
//       id TEXT PRIMARY KEY,
//       title TEXT,
//       image TEXT,
//       lat REAL,
//       lng REAL,
//       address TEXT
//     )
//   """);
// };

// This is where you:

// ✔ create tables
// ✔ setup initial structure
// ✔ define columns & types

// It will NOT run again when you restart the app.

// 🔥 5. Why do we need a version number?

// Because apps change over time.

// You may later want to:

// add a new column

// change column type

// add/remove a table

// restructure your data

// Users who installed the old version of the app still have the old DB.

// To update their database without deleting their saved data, sqflite uses:

// ✔ onUpgrade
// ✔ onDowngrade
// ✔ version comparison
// 🔥 6. When does onUpgrade() run?

// onUpgrade() runs when you increase the version number.

// Example:

// You originally had:

// version: 1

// Later you update your code to:

// version: 2

// Now sqflite compares:

// Old version stored in DB → 1

// New version in code → 2

// Since 2 > 1, it triggers:

// onUpgrade(db, oldVersion, newVersion)

// Meaning:

// “The app schema changed. I need to update the existing user’s database.”

// 🔥 7. Example of using onUpgrade()
// onUpgrade: (db, oldVersion, newVersion) async {
//   if (oldVersion == 1) {
//     await db.execute("ALTER TABLE user_places ADD COLUMN lat REAL");
//     await db.execute("ALTER TABLE user_places ADD COLUMN lng REAL");
//     await db.execute("ALTER TABLE user_places ADD COLUMN address TEXT");
//   }
// }

// What this does:

// It modifies the existing table

// Without deleting user data

// Only when upgrading from version 1 → 2

// 🔥 8. When does onDowngrade() run?

// When the new version in your code is lower than the version already stored on the device.

// Example:

// Device has version 3
// Code has version 2

// This rarely happens, usually only during testing.

// Most apps use:

// onDowngrade: onDatabaseDowngradeDelete

// Which deletes and recreates the DB.

// 🔥 9. Full Comprehensive Example (Copy-Paste Template)
// final db = await openDatabase(
//   path.join(dbPath, "places.db"),
//   version: 2,

//   // Called only once when database does not exist
//   onCreate: (db, version) async {
//     await db.execute("""
//       CREATE TABLE user_places(
//         id TEXT PRIMARY KEY,
//         title TEXT,
//         image TEXT,
//         lat REAL,
//         lng REAL,
//         address TEXT
//       )
//     """);
//   },

//   // Called whenever version is increased
//   onUpgrade: (db, oldVersion, newVersion) async {
//     if (oldVersion == 1) {
//       await db.execute("ALTER TABLE user_places ADD COLUMN lat REAL");
//       await db.execute("ALTER TABLE user_places ADD COLUMN lng REAL");
//       await db.execute("ALTER TABLE user_places ADD COLUMN address TEXT");
//     }
//   },

//   // Called when version decreases
//   onDowngrade: onDatabaseDowngradeDelete,
// );

// 🔥 10. Version Change Flow (Visual)
// IF database does NOT exist:
//     → onCreate()

// IF database exists AND newVersion == oldVersion:
//     → DO NOTHING

// IF database exists AND newVersion > oldVersion:
//     → onUpgrade()

// IF database exists AND newVersion < oldVersion:
//     → onDowngrade()

// 🔥 11. Quick Revision Points

// version tells sqflite what the expected schema is.

// onCreate runs only on first install.

// onUpgrade runs when you increase version.

// Use ALTER TABLE to add/modify columns.

// Never change old version queries; use upgrade instead.

// Users keep their data during upgrades.
