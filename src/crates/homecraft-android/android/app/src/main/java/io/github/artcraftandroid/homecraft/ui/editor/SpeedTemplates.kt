package io.github.artcraftandroid.homecraft.ui.editor

import org.json.JSONArray
import org.json.JSONObject

/**
 * A speed-ramp template: what a set of clips is retimed and cut like. The points are fractions of
 * each clip, so the same template fits clips of any length, and the transition is placed at every
 * cut. Applied as one batch command, so it is one undo step.
 */
class RampTemplate(
    val id: String,
    val name: String,
    /** (fraction of the clip, speed) */
    val points: List<Pair<Double, Double>>,
    /** A transition package id at each cut, or null for a hard cut. */
    val transition: String?,
    val transitionSeconds: Double = 0.25,
)

/** The first set. */
val RAMP_TEMPLATES = listOf(
    RampTemplate("hard", "Hard cut", listOf(0.0 to 1.0), null),
    RampTemplate("snap", "Snap zoom", listOf(0.0 to 1.0, 0.85 to 2.0, 1.0 to 1.0), "concat.zoom-in", 0.2),
    RampTemplate("slowmo", "Slow-mo drop", listOf(0.0 to 0.4, 0.4 to 0.4, 0.75 to 1.0, 1.0 to 1.0), "concat.dissolve", 0.3),
    RampTemplate("whip", "Whip through", listOf(0.0 to 1.0, 0.9 to 1.6, 1.0 to 1.0), "concat.whip-pan", 0.15),
    RampTemplate("cinematic", "Cinematic", listOf(0.0 to 0.6, 0.2 to 0.6, 0.3 to 1.0, 1.0 to 1.0), "concat.dissolve", 0.3),
)

/**
 * Applies [template] to every video clip on the main track: each clip retimed by the template's
 * curve, and each cut given its transition. One undo step.
 */
fun EditorViewModel.applyRamps(template: RampTemplate) {
    val rows = timeline?.rows ?: return
    val clips = rows.firstOrNull()?.clips.orEmpty().filter { it.kind == "video" }
    if (clips.isEmpty()) {
        message = "Add clips to the main track first"
        return
    }
    val commands = JSONArray()
    clips.forEachIndexed { index, clip ->
        val curve = JSONArray().apply {
            template.points.forEach { (at, speed) -> put(JSONObject().put("at", at).put("speed", speed)) }
        }
        commands.put(JSONObject().put("op", "setClipSpeedCurve").put("clipId", clip.id).put("curve", curve))
        if (index > 0) {
            template.transition?.let { id ->
                commands.put(
                    JSONObject().put("op", "updateClip").put("clipId", clip.id)
                        .put("patch", JSONObject().put("transitionIn", JSONObject().put("id", id).put("duration", template.transitionSeconds))),
                )
            }
        }
    }
    command(JSONObject().put("op", "batch").put("commands", commands), "speed-ramp")
    message = "${template.name} applied to ${clips.size} clips"
}
