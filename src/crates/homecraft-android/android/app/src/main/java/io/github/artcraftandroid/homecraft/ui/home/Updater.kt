package io.github.artcraftandroid.homecraft.ui.home

import android.content.Context
import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.FileProvider
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject

/**
 * Updates from GitHub: the latest release of the project's repository, compared with the version
 * installed, downloaded and handed to the system installer. Nothing is sent but the request; a
 * release with no APK attached offers nothing.
 */
object Updater {
    private const val API = "https://api.github.com/repos/itsmaxp254/homecraft-android/releases/latest"

    class Release(val version: String, val apk: String)

    suspend fun latest(): Release? = withContext(Dispatchers.IO) {
        runCatching {
            val connection = URL(API).openConnection() as HttpURLConnection
            connection.connectTimeout = 5000
            connection.readTimeout = 8000
            connection.setRequestProperty("Accept", "application/vnd.github+json")
            connection.setRequestProperty("User-Agent", "HomeCraft")
            val json = JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
            val tag = json.optString("tag_name").removePrefix("v")
            val assets = json.optJSONArray("assets") ?: return@runCatching null
            var apk = ""
            for (i in 0 until assets.length()) {
                val asset = assets.getJSONObject(i)
                if (asset.optString("name").endsWith(".apk", ignoreCase = true)) {
                    apk = asset.optString("browser_download_url")
                    break
                }
            }
            if (tag.isBlank() || apk.isBlank()) null else Release(tag, apk)
        }.getOrNull()
    }

    fun installed(context: Context): String = runCatching {
        context.packageManager.getPackageInfo(context.packageName, 0).versionName ?: "0"
    }.getOrDefault("0")

    /** True when [a] is a later version than [b], by dotted numbers. */
    fun newer(a: String, b: String): Boolean {
        val x = a.split('.').map { it.toIntOrNull() ?: 0 }
        val y = b.split('.').map { it.toIntOrNull() ?: 0 }
        for (i in 0 until maxOf(x.size, y.size)) {
            val p = x.getOrElse(i) { 0 }
            val q = y.getOrElse(i) { 0 }
            if (p != q) return p > q
        }
        return false
    }

    suspend fun download(context: Context, url: String): File? = withContext(Dispatchers.IO) {
        runCatching {
            val folder = File(context.cacheDir, "updates").apply { mkdirs() }
            val file = File(folder, "homecraft.apk")
            val connection = URL(url).openConnection() as HttpURLConnection
            connection.connectTimeout = 10000
            connection.readTimeout = 60000
            connection.inputStream.use { input -> file.outputStream().use { input.copyTo(it) } }
            file
        }.getOrNull()
    }

    fun install(context: Context, file: File) {
        runCatching {
            val uri = FileProvider.getUriForFile(context, context.packageName + ".files", file)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
        }
    }
}

/** A strip across the top of Home when a later release exists; tapping downloads and installs it. */
@Composable
fun UpdateBanner() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var release by remember { mutableStateOf<Updater.Release?>(null) }
    var busy by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        val found = Updater.latest() ?: return@LaunchedEffect
        if (Updater.newer(found.version, Updater.installed(context))) release = found
    }
    val r = release ?: return
    Box(
        Modifier.fillMaxWidth().background(Color(0xFF1E5A50))
            .clickable(enabled = !busy) {
                busy = true
                scope.launch {
                    val file = Updater.download(context, r.apk)
                    if (file != null) Updater.install(context, file)
                    busy = false
                }
            }
            .padding(horizontal = 16.dp, vertical = 10.dp),
    ) {
        Text(
            if (busy) "Downloading HomeCraft ${r.version}…" else "HomeCraft ${r.version} is available — tap to install",
            color = Color.White,
            fontSize = 13.sp,
        )
    }
}
