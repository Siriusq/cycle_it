import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum OrderType { name, lastUsed, frequency, nextExpectedUse }

class ItemListOrderController extends GetxController {
  static const _orderTypeKey = 'itemListOrderType';
  static const _isAscendingKey = 'itemListOrderAscending';

  final selectedOrderOption = OrderType.name.obs;
  final isAscending = true.obs; // 排序方向
  late SharedPreferences _prefs;

  Future<void>? _initializationFuture;

  Future<void> get initializationFuture =>
      _initializationFuture ??= _initializePreferences();

  @override
  void onInit() {
    super.onInit();
    initializationFuture;
  }

  Future<void> _initializePreferences() async {
    _prefs = await SharedPreferences.getInstance();

    final savedOrderType = _prefs.getString(_orderTypeKey);
    if (savedOrderType != null) {
      selectedOrderOption.value = OrderType.values.firstWhere(
        (option) => option.name == savedOrderType,
        orElse: () => OrderType.name,
      );
    }
    isAscending.value = _prefs.getBool(_isAscendingKey) ?? true;
  }

  Future<void> changeOrderOption(OrderType option) async {
    if (selectedOrderOption.value == option) {
      isAscending.toggle(); // 如果点击相同选项，切换排序方向
    } else {
      selectedOrderOption.value = option;
      isAscending.value = true; // 切换不同选项时默认升序
    }

    await initializationFuture;
    await _prefs.setString(_orderTypeKey, selectedOrderOption.value.name);
    await _prefs.setBool(_isAscendingKey, isAscending.value);
  }
}
