package vendr.go.vendr_go

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android 12+ fades its launch screen out over the app's first frames, which
            // hid the start of the logo animation. Both are plain cream, so drop it at once.
            splashScreen.setOnExitAnimationListener { splashView -> splashView.remove() }
        }
    }
}
