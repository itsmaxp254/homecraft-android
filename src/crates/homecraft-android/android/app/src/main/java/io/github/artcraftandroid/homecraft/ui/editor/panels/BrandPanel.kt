package io.github.artcraftandroid.homecraft.ui.editor.panels

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.homecraft.ui.Palette
import io.github.artcraftandroid.homecraft.ui.Type
import io.github.artcraftandroid.homecraft.ui.editor.BRAND_TEMPLATES
import io.github.artcraftandroid.homecraft.ui.editor.BrandKit
import io.github.artcraftandroid.homecraft.ui.editor.EditorViewModel
import io.github.artcraftandroid.homecraft.ui.editor.style

/** The colours a shop is likely to want its words in. */
private val BRAND_SWATCHES: List<String> = listOf("#ffffff", "#000000", "#38c7a4", "#ffe066", "#ff5a5f", "#7ad1ff")

/**
 * The brand kit: the shop's name and line, the colour of its words, its logo, and the templates it
 * posts with. "Brand title" adds a title styled from the kit at the playhead; "Add logo" places
 * the shop's mark over the picture. Both are ordinary clips - the engine knows nothing of brands.
 */
@Composable
fun BrandKitPanel(vm: EditorViewModel) {
    val context = LocalContext.current
    var kit by remember { mutableStateOf(BrandKit.load(context)) }

    val logoPicker = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        if (uri != null) vm.addStickerFrom(uri)
    }

    Column(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 10.dp)) {
        OutlinedTextField(
            value = kit.name,
            onValueChange = { value -> kit = kit.copyOfName(value); kit.save(context) },
            singleLine = true,
            label = { Text("Shop name", fontSize = 12.sp) },
            modifier = Modifier.fillMaxWidth(),
        )
        Spacer(Modifier.height(8.dp))
        OutlinedTextField(
            value = kit.tagline,
            onValueChange = { value -> kit = kit.copyOfTagline(value); kit.save(context) },
            singleLine = true,
            label = { Text("Line under it", fontSize = 12.sp) },
            modifier = Modifier.fillMaxWidth(),
        )
        Spacer(Modifier.height(10.dp))
        Text("Words in", style = Type.Small.copy(fontSize = 12.sp, color = Palette.TextSecondary))
        Spacer(Modifier.height(6.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            for (hex in BRAND_SWATCHES) {
                val colour: Color = runCatching { Color(android.graphics.Color.parseColor(hex)) }.getOrDefault(Color.White)
                Box(
                    Modifier.size(28.dp).clip(CircleShape)
                        .background(if (hex == kit.ink) Palette.Accent else colour, CircleShape)
                        .clickable { kit = kit.copyOfInk(hex); kit.save(context) },
                )
            }
        }
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Box(
                Modifier.weight(1f).height(44.dp).clip(RoundedCornerShape(8.dp)).background(Palette.Accent)
                    .clickable {
                        if (kit.name.isNotBlank() || kit.tagline.isNotBlank()) vm.addText(kit.titleStyle())
                    },
                contentAlignment = Alignment.Center,
            ) { Text("Brand title", style = Type.BodyStrong.copy(fontSize = 13.sp, color = Palette.OnAccent)) }
            Box(
                Modifier.weight(1f).height(44.dp).clip(RoundedCornerShape(8.dp)).background(Palette.Chip)
                    .clickable { logoPicker.launch(arrayOf("image/*")) },
                contentAlignment = Alignment.Center,
            ) { Text("Add logo", style = Type.BodyStrong.copy(fontSize = 13.sp)) }
        }
        Spacer(Modifier.height(14.dp))
        Text("Templates", style = Type.Small.copy(fontSize = 12.sp, color = Palette.TextSecondary))
        Spacer(Modifier.height(6.dp))
        LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            items(BRAND_TEMPLATES, key = { it.name }) { template ->
                Box(
                    Modifier.clip(RoundedCornerShape(8.dp)).background(Palette.Chip)
                        .clickable { vm.addText(template.style(kit.font, null)) }
                        .padding(horizontal = 12.dp, vertical = 8.dp),
                ) { Text(template.name, style = Type.Body.copy(fontSize = 13.sp)) }
            }
        }
    }
}
