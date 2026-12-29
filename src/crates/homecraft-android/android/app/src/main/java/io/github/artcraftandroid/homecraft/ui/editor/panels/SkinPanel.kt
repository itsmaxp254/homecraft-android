package io.github.artcraftandroid.homecraft.ui.editor.panels

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.homecraft.ui.Palette
import io.github.artcraftandroid.homecraft.ui.Type
import io.github.artcraftandroid.homecraft.ui.editor.EditorViewModel
import org.json.JSONArray
import org.json.JSONObject

/** One slider of the skin panel. */
private class SkinKnob(val key: String, val label: String, val min: Float, val max: Float, val fallback: Float, val unit: String = "")

private val SKIN_KNOBS = listOf(
    SkinKnob("evenness", "Evenness", -100f, 100f, 35f),
    SkinKnob("radiance", "Radiance", -100f, 100f, 0f),
    SkinKnob("width", "Band", 5f, 90f, 35f, "°"),
    SkinKnob("hue", "Skin hue", 0f, 360f, 25f, "°"),
)

/**
 * Skin, by hand: every slider writes the skin package's own parameters on the selected clip, so
 * what changes is only the face, and only as much as the sliders say. Nothing is applied on
 * opening - a clip without the package starts from the sliders' resting values.
 */
@Composable
fun SkinPanel(vm: EditorViewModel) {
    val clip = vm.selectedClip ?: run {
        vm.panel = null
        return
    }

    fun linkOf(): JSONObject? {
        val chain = vm.clipJson(clip.id)?.optJSONArray("videoEffects") ?: return null
        for (i in 0 until chain.length()) {
            val link = chain.getJSONObject(i)
            if (link.optString("id") == "homecraft.skin") return link
        }
        return null
    }

    fun write(key: String, value: Double) {
        val chain = vm.clipJson(clip.id)?.optJSONArray("videoEffects") ?: JSONArray()
        var link: JSONObject? = null
        for (i in 0 until chain.length()) {
            val l = chain.getJSONObject(i)
            if (l.optString("id") == "homecraft.skin") link = l
        }
        if (link == null) {
            link = JSONObject().put("id", "homecraft.skin").put("params", JSONObject())
            chain.put(link)
        }
        link.put("params", (link.optJSONObject("params") ?: JSONObject()).put(key, value))
        vm.patch(clip.id, JSONObject().put("videoEffects", chain), "skin-$key")
    }

    val stored = remember(clip.json) { linkOf()?.optJSONObject("params") ?: JSONObject() }

    Column(
        Modifier.fillMaxWidth().background(Palette.Timeline)
            .navigationBarsPadding()
            .padding(horizontal = 16.dp, vertical = 10.dp),
    ) {
        Text("Skin", style = Type.BodyStrong.copy(fontSize = 15.sp), color = Palette.Text)
        for (knob in SKIN_KNOBS) {
            var at by remember(clip.json, knob.key) { mutableStateOf(stored.optDouble(knob.key, knob.fallback.toDouble()).toFloat()) }
            Row(Modifier.fillMaxWidth().height(46.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(knob.label, style = Type.Small.copy(fontSize = 12.sp), modifier = Modifier.width(78.dp))
                Slider(
                    value = at,
                    onValueChange = { at = it; write(knob.key, it.toDouble()) },
                    valueRange = knob.min..knob.max,
                    modifier = Modifier.weight(1f),
                )
                Text("${at.toInt()}${knob.unit}", style = Type.Small.copy(fontSize = 11.sp, color = Palette.TextSecondary), modifier = Modifier.width(48.dp))
            }
        }
    }
}
