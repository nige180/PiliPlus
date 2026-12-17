import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/services.dart' show HapticFeedback;

bool _readFeedbackPref() {
  try {
    return Pref.feedBackEnable;
  } catch (e) {
    // 设置尚未初始化（例如独立组件测试/早期启动阶段）时安全降级为关闭。
    return false;
  }
}

bool enableFeedback = _readFeedbackPref();

void feedBack() {
  if (enableFeedback) {
    HapticFeedback.lightImpact();
  }
}
