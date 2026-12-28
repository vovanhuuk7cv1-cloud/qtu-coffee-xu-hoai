package vn.edu.qtu.qtu_coffee

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Ẩn cửa sổ nổi của ứng dụng khác khi ứng dụng này đang mở, vì Android
        // có thể chặn chạm vào hộp xin quyền khi có cửa sổ khác nằm đè lên
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            window.setHideOverlayWindows(true)
        }
    }

    // Cho mã Dart gọi để mở trang cài đặt của ứng dụng (lib/data/services/cai_dat_may.dart)
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qtu_coffee/cai_dat")
            .setMethodCallHandler { call, result ->
                if (call.method == "mo") {
                    startActivity(
                        Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.fromParts("package", packageName, null),
                        ),
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
