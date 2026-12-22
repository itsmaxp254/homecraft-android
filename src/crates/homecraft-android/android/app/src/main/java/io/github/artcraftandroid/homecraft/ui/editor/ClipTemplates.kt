package io.github.artcraftandroid.homecraft.ui.editor

import androidx.lifecycle.viewModelScope
import io.github.artcraftandroid.homecraft.core.TimelineView
import io.github.artcraftandroid.homecraft.engine.Threads
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

/** One shot of a template: how long it runs, and the effect and transition that carry it. */
class TemplateSlot(
    val seconds: Double,
    val effect: String? = null,
    val transition: String? = null,
    val transitionSeconds: Double = 0.25,
)

/**
 * A template owns the structure - how many shots, how long each runs, and what carries each cut -
 * and the user's clips are fitted into it. Colour is deliberately absent: the footage keeps its
 * own look.
 */
class ClipTemplate(val id: String, val name: String, val slots: List<TemplateSlot>)

/** The first three. */
val CLIP_TEMPLATES = listOf(
    ClipTemplate(
        "beat8", "Beat cut", listOf(0.9, 0.9, 1.2, 0.9, 0.9, 1.5, 0.9, 0.9).mapIndexed { i, s ->
            TemplateSlot(s, if (i % 2 == 0) "concat.zoom-in" else "concat.pulse", if (i > 0) "concat.dissolve" else null, 0.18)
        },
    ),
    ClipTemplate(
        "montage5", "Montage", listOf(1.6, 1.2, 1.6, 1.2, 2.0).mapIndexed { i, s ->
            TemplateSlot(s, "concat.slide", if (i > 0) "concat.slide" else null, 0.3)
        },
    ),
    ClipTemplate(
        "cinematic3", "Cinematic", listOf(2.4, 2.0, 2.8).mapIndexed { i, s ->
            TemplateSlot(s, null, if (i > 0) "concat.dissolve" else null, 0.4)
        },
    ),
)

/**
 * Fits the main track's video clips into [template]: each clip is trimmed to its slot's length,
 * and each slot's effect and transition are put on it. Trims go through the engine one at a time,
 * then one batch command carries the effects and transitions - one undo step for them.
 */
fun EditorViewModel.fitTemplate(template: ClipTemplate) {
    val clips = timeline?.rows?.firstOrNull()?.clips.orEmpty().filter { it.kind == "video" }
    val s = session ?: return
    if (clips.isEmpty()) {
        message = "Add clips to the main track first"
        return
    }
    val fitted = clips.take(template.slots.size).mapIndexed { index, clip -> index to clip }
    viewModelScope.launch {
        val result = withContext(Threads.commands) {
            runCatching {
                var latest: TimelineView? = null
                for ((index, clip) in fitted) {
                    val wantedUs = (template.slots[index].seconds * 1_000_000).toLong()
                    val delta = wantedUs - clip.durationUs
                    if (delta != 0L) latest = s.trim(clip.id, false, delta)
                }
                latest
            }
        }
        result.getOrNull()?.let { applyView(it) }
        val commands = JSONArray()
        for ((index, clip) in fitted) {
            val slot = template.slots[index]
            val patch = JSONObject()
            if (slot.effect != null) {
                patch.put("videoEffects", JSONArray().put(JSONObject().put("id", slot.effect).put("params", JSONObject())))
            }
            if (slot.transition != null && index > 0) {
                patch.put("transitionIn", JSONObject().put("id", slot.transition).put("duration", slot.transitionSeconds))
            }
            if (patch.length() > 0) {
                commands.put(JSONObject().put("op", "updateClip").put("clipId", clip.id).put("patch", patch))
            }
        }
        if (commands.length() > 0) {
            command(JSONObject().put("op", "batch").put("commands", commands), "template-fit")
        }
        message = "${template.name} fitted to ${fitted.size} clips"
    }
}
