package `in`.ac.jecc.timetable.ui.components

import android.graphics.BitmapFactory
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import `in`.ac.jecc.timetable.model.TimetableData

/**
 * Joined overlapping circular faculty avatar pills loaded from bundled assets/images/
 */
@Composable
fun FacultyAvatarStack(
    facultyNames: List<String>,
    size: Dp = 26.dp,
    borderColor: Color = Color(0xFF16161B),
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val photos = remember(facultyNames) {
        facultyNames.mapNotNull { name ->
            val path = TimetableData.facultyPhotos[name] ?: return@mapNotNull null
            runCatching {
                context.assets.open(path).use { stream ->
                    BitmapFactory.decodeStream(stream)?.asImageBitmap()
                }
            }.getOrNull()
        }
    }
    if (photos.isEmpty()) return

    val overlap = size * 0.32f
    val totalWidth = size + (size - overlap) * (photos.size - 1)

    Box(modifier = modifier.width(totalWidth)) {
        photos.forEachIndexed { idx, bmp: ImageBitmap ->
            Image(
                bitmap = bmp,
                contentDescription = facultyNames.getOrNull(idx),
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .offset(x = (size - overlap) * idx)
                    .size(size)
                    .clip(CircleShape)
                    .background(Color(0xFF1C1C1E))
                    .border(1.8.dp, borderColor, CircleShape)
            )
        }
    }
}
