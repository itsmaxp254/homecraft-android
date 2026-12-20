package io.github.artcraftandroid.homecraft.ui.editor

import android.content.Context
import org.json.JSONObject

/**
 * A shop's identity, kept on the phone: the name and the line under it, the colour its words are
 * written in, the face they are set in, and the logo. A brand title is a title styled from it; a
 * logo is a sticker placed from it. Nothing leaves the device.
 */
class BrandKit(
    var name: String = "",
    var tagline: String = "",
    var ink: String = "#ffffff",
    var accent: String = "#38c7a4",
    var font: String = "Inter",
    var logo: String? = null,
) {
    /** The title the kit makes: the name, then the tagline under it. */
    fun titleStyle(): JSONObject = JSONObject()
        .put("content", listOf(name.trim(), tagline.trim()).filter { it.isNotEmpty() }.joinToString("\n"))
        .put("fontFamily", font.ifBlank { "Inter" })
        .put("fontSize", 0.06)
        .put("fontWeight", 700)
        .put("color", ink)
        .put("shadow", false)

    /** A copy with one field changed; the panel keeps the kit immutable as it is edited. */
    fun copyOfName(value: String) = BrandKit(value, tagline, ink, accent, font, logo)
    fun copyOfTagline(value: String) = BrandKit(name, value, ink, accent, font, logo)
    fun copyOfInk(value: String) = BrandKit(name, tagline, value, accent, font, logo)

    fun save(context: Context) {        prefs(context).edit()
            .putString("name", name)
            .putString("tagline", tagline)
            .putString("ink", ink)
            .putString("accent", accent)
            .putString("font", font)
            .putString("logo", logo)
            .apply()
    }

    companion object {
        private fun prefs(context: Context) = context.getSharedPreferences("brand", Context.MODE_PRIVATE)

        fun load(context: Context): BrandKit {
            val p = prefs(context)
            return BrandKit(
                name = p.getString("name", "").orEmpty(),
                tagline = p.getString("tagline", "").orEmpty(),
                ink = p.getString("ink", "#ffffff").orEmpty(),
                accent = p.getString("accent", "#38c7a4").orEmpty(),
                font = p.getString("font", "Inter").orEmpty(),
                logo = p.getString("logo", null),
            )
        }
    }
}

/** The templates a shop reuses: wording and the colour it is written in, for a title. */
class TextTemplate(val name: String, val line: String, val colour: String, val size: Float)

val BRAND_TEMPLATES = listOf(
    TextTemplate("New stock", "NEW STOCK\nIn store today", "#ffffff", 0.07f),
    TextTemplate("Opening hours", "OPEN\nMon–Sat · 8–6", "#ffffff", 0.06f),
    TextTemplate("Weekly offer", "THIS WEEK\n%d%% OFF".format(20), "#ffe066", 0.075f),
    TextTemplate("Service update", "SERVICE UPDATE\nBack on shortly", "#ffffff", 0.06f),
    TextTemplate("Testimonial", "“Great service.”\n— a happy customer", "#ffffff", 0.045f),
    TextTemplate("Sale", "SALE\nEnds Sunday", "#ff5a5f", 0.09f),
)

/** The style a template makes, set in [font] and [ink] when the brand has them. */
fun TextTemplate.style(font: String, ink: String?): JSONObject = JSONObject()
    .put("content", line)
    .put("fontFamily", font.ifBlank { "Inter" })
    .put("fontSize", size)
    .put("fontWeight", 700)
    .put("color", ink ?: colour)
    .put("shadow", false)
