import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edu_management/register.dart';

abstract class StorageLocal {
  static getData(String key) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      return localStorage.getString(key);
    } catch (e) {
      throw Exception();
    }
  }

  static Future<void> removeAll() async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      localStorage.clear();
    } catch (e) {
      throw Exception();
    }
  }

  static storeData(String key, value) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      localStorage.setString(key, value);
    } catch (e) {
      Logger.log(name: 'StorageLocal', "===log==:$e");
      throw Exception();
    }
  }

  static storeDataBool(String key, value) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      localStorage.setBool(key, value);
    } catch (e) {
      Logger.log(name: 'StorageLocal', "===log==:$e");
      throw Exception();
    }
  }

  static Future<bool?> getDataBool(String key) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      var value = localStorage.getBool(key);
      return value;
    } catch (e) {
      Logger.log(name: 'StorageLocal', "===log==:$e");
      throw Exception();
    }
  }

  static storeStringList(String key, value) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      localStorage.setStringList(key, value);
    } catch (e) {
      Logger.log(name: 'StorageLocal', "===log==:$e");
      throw Exception();
    }
  }

  static getStringList(String key) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      var value = localStorage.getStringList(key);
      return value;
    } catch (e) {
      Logger.log(name: 'StorageLocal', "===log==:$e");
      throw Exception();
    }
  }

  static removeStore(String key) async {
    try {
      final localStorage = await SharedPreferences.getInstance();
      localStorage.remove(key);
    } catch (e) {
      Logger.log("===log==:$e");
      throw Exception();
    }
  }

  static Future<void> secureStore(String key, String value) async {
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ); 
    await secureStorage.write(key: key, value: value); 
  }

  static Future<String?> secureGet(String key) async {
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ); 
    try {
      return await secureStorage.read(key: key);
    } catch (e) {
      Logger.log("===log==:$e");
      await secureStorage.deleteAll();
    }
    return null;
  }

  static Future<void> secureRemove(String key) async {
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ); 
    await secureStorage.delete(key: key); 
  }
}
