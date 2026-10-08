package com.andy.fielddogwater.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogEarType

/**
 * 1:1 port of iOS `Views/Dog/DogOutlineView.swift` + `ContourDogShape`.
 *
 * iOS specs (verbatim, from the source comments):
 *   strokeColor = #C9DDE0 @ 0.85 opacity
 *   main contour = StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round, dash: [4, 4])
 *   subtle       = StrokeStyle(lineWidth: 1.3, lineCap: .round, lineJoin: .round, dash: [3, 3])
 *   nose         = lineWidth 1.4, solid;  eyes = stroked circles 1.4
 *
 * The dashed contour is drawn as a light-teal outline on transparent — never a black
 * silhouette, never an emoji, never a placeholder glyph.
 */
@Composable
fun DogOutlineView(
    dog: Dog,
    modifier: Modifier = Modifier,
    size: Dp = 80.dp
) {
    val isCorgi = dog.id == "dog_corgi_miniature"
    val outlineColor = Color(0xFFC9DDE0).copy(alpha = 0.85f)

    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(size)) {
            val s = this.size.minDimension
            val cx = s * 0.5f
            val cy = s * 0.5f

            val contour = Stroke(
                width = 1.6.dp.toPx(),
                cap = StrokeCap.Round,
                join = StrokeJoin.Round,
                pathEffect = PathEffect.dashPathEffect(
                    floatArrayOf(4.dp.toPx(), 4.dp.toPx()), 0f
                )
            )
            val subtle = Stroke(
                width = 1.3.dp.toPx(),
                cap = StrokeCap.Round,
                join = StrokeJoin.Round,
                pathEffect = PathEffect.dashPathEffect(
                    floatArrayOf(3.dp.toPx(), 3.dp.toPx()), 0f
                )
            )

            // Main continuous contour (transparent interior)
            drawPath(contourPath(dog.earType, isCorgi, s), outlineColor, style = contour)

            // Subtle collar arc
            val collar = Path().apply {
                moveTo(cx - s * 0.15f, cy + s * 0.04f)
                quadraticTo(cx, cy + s * 0.09f, cx + s * 0.15f, cy + s * 0.04f)
            }
            drawPath(collar, outlineColor, style = subtle)

            // Subtle nose (stroked triangle)
            val noseCy = cy - s * 0.06f
            val nose = Path().apply {
                moveTo(cx - s * 0.035f, noseCy)
                lineTo(cx + s * 0.035f, noseCy)
                lineTo(cx, noseCy + s * 0.026f)
                close()
            }
            drawPath(
                nose,
                outlineColor,
                style = Stroke(width = 1.4.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round)
            )

            // Subtle eyes (stroked circles), HStack spacing 0.17s, offset y -0.10s
            val eyeD = s * 0.035f
            val eyeSpacing = s * 0.17f
            val eyeCx = (eyeD + eyeSpacing) / 2f - eyeD / 2f
            val eyeCy = cy - s * 0.10f
            listOf(cx - eyeCx, cx + eyeCx).forEach { ex ->
                drawCircle(
                    color = outlineColor,
                    radius = eyeD / 2f,
                    center = Offset(ex, eyeCy),
                    style = Stroke(width = 1.4.dp.toPx())
                )
            }

            // Inner ear line for prick ears
            if (dog.earType == DogEarType.PRICK) {
                val inner = Path().apply {
                    moveTo(cx - s * 0.13f, cy - s * 0.22f)
                    lineTo(cx - s * 0.19f, cy - (if (isCorgi) s * 0.38f else s * 0.34f))
                    moveTo(cx + s * 0.13f, cy - s * 0.22f)
                    lineTo(cx + s * 0.19f, cy - (if (isCorgi) s * 0.38f else s * 0.34f))
                }
                drawPath(inner, outlineColor, style = subtle)
            }
        }
    }
}

/** iOS `ContourDogShape.path(in:)` — all ratios are against the square bounding box. */
private fun contourPath(earType: DogEarType, isCorgi: Boolean, s: Float): Path {
    val w = s
    val h = s
    val cx = w * 0.5f
    val cy = h * 0.5f

    val bottomY = cy + h * 0.40f
    val pawTopY = cy + h * 0.32f

    return Path().apply {
        moveTo(cx, bottomY)

        // Left front paw
        lineTo(cx - w * 0.08f, bottomY)
        quadraticTo(cx - w * 0.15f, bottomY, cx - w * 0.15f, bottomY - h * 0.04f)
        lineTo(cx - w * 0.15f, pawTopY)

        // Left body curve up
        quadraticTo(cx - w * 0.28f, cy + h * 0.26f, cx - w * 0.28f, cy + h * 0.14f)
        quadraticTo(cx - w * 0.29f, cy + h * 0.06f, cx - w * 0.24f, cy - h * 0.02f)

        // Neck to left cheek
        quadraticTo(cx - w * 0.26f, cy - h * 0.06f, cx - w * 0.23f, cy - h * 0.11f)

        // Left ear
        when (earType) {
            DogEarType.PRICK -> {
                val earTipX = cx - w * (if (isCorgi) 0.25f else 0.21f)
                val earTipY = cy - h * (if (isCorgi) 0.44f else 0.40f)
                quadraticTo(cx - w * 0.28f, cy - h * 0.26f, earTipX, earTipY)
                quadraticTo(cx - w * 0.13f, earTipY + h * 0.06f, cx - w * 0.08f, cy - h * 0.27f)
            }
            DogEarType.FLOPPY -> {
                quadraticTo(cx - w * 0.26f, cy - h * 0.16f, cx - w * 0.28f, cy - h * 0.20f)
                quadraticTo(cx - w * 0.30f, cy - h * 0.08f, cx - w * 0.24f, cy + h * 0.02f)
                quadraticTo(cx - w * 0.20f, cy - h * 0.06f, cx - w * 0.18f, cy - h * 0.16f)
                lineTo(cx - w * 0.10f, cy - h * 0.25f)
            }
            DogEarType.SEMI_PRICK -> {
                quadraticTo(cx - w * 0.26f, cy - h * 0.22f, cx - w * 0.23f, cy - h * 0.32f)
                lineTo(cx - w * 0.16f, cy - h * 0.22f)
                quadraticTo(cx - w * 0.11f, cy - h * 0.27f, cx - w * 0.08f, cy - h * 0.26f)
            }
            DogEarType.ROUND -> {
                quadraticTo(cx - w * 0.28f, cy - h * 0.22f, cx - w * 0.25f, cy - h * 0.32f)
                quadraticTo(cx - w * 0.18f, cy - h * 0.36f, cx - w * 0.10f, cy - h * 0.28f)
            }
        }

        // Crown between ears (per-earType values)
        val crownY = cy - h * when (earType) {
            DogEarType.FLOPPY -> 0.26f
            DogEarType.ROUND -> 0.28f
            DogEarType.SEMI_PRICK -> 0.26f
            DogEarType.PRICK -> 0.27f
        }
        val crownRightX = cx + w * when (earType) {
            DogEarType.FLOPPY -> 0.10f
            DogEarType.SEMI_PRICK -> 0.08f
            DogEarType.ROUND -> 0.10f
            DogEarType.PRICK -> 0.08f
        }
        quadraticTo(cx, cy - h * 0.29f, crownRightX, crownY)

        // Right ear
        when (earType) {
            DogEarType.PRICK -> {
                val earTipX = cx + w * (if (isCorgi) 0.25f else 0.21f)
                val earTipY = cy - h * (if (isCorgi) 0.44f else 0.40f)
                quadraticTo(cx + w * 0.13f, earTipY + h * 0.06f, earTipX, earTipY)
                quadraticTo(cx + w * 0.28f, cy - h * 0.26f, cx + w * 0.23f, cy - h * 0.11f)
            }
            DogEarType.FLOPPY -> {
                lineTo(cx + w * 0.18f, cy - h * 0.16f)
                quadraticTo(cx + w * 0.20f, cy - h * 0.06f, cx + w * 0.24f, cy + h * 0.02f)
                quadraticTo(cx + w * 0.30f, cy - h * 0.08f, cx + w * 0.28f, cy - h * 0.20f)
                quadraticTo(cx + w * 0.26f, cy - h * 0.16f, cx + w * 0.23f, cy - h * 0.11f)
            }
            DogEarType.SEMI_PRICK -> {
                quadraticTo(cx + w * 0.11f, cy - h * 0.27f, cx + w * 0.16f, cy - h * 0.22f)
                lineTo(cx + w * 0.23f, cy - h * 0.32f)
                quadraticTo(cx + w * 0.26f, cy - h * 0.22f, cx + w * 0.23f, cy - h * 0.11f)
            }
            DogEarType.ROUND -> {
                quadraticTo(cx + w * 0.18f, cy - h * 0.36f, cx + w * 0.25f, cy - h * 0.32f)
                quadraticTo(cx + w * 0.28f, cy - h * 0.22f, cx + w * 0.23f, cy - h * 0.11f)
            }
        }

        // Right cheek to neck
        quadraticTo(cx + w * 0.26f, cy - h * 0.06f, cx + w * 0.24f, cy - h * 0.02f)

        // Right flank to tail
        if (isCorgi) {
            quadraticTo(cx + w * 0.29f, cy + h * 0.06f, cx + w * 0.28f, cy + h * 0.14f)
            quadraticTo(cx + w * 0.32f, cy + h * 0.08f, cx + w * 0.34f, cy + h * 0.10f)
            quadraticTo(cx + w * 0.34f, cy + h * 0.16f, cx + w * 0.28f, cy + h * 0.20f)
        } else {
            quadraticTo(cx + w * 0.28f, cy + h * 0.04f, cx + w * 0.27f, cy + h * 0.10f)
            quadraticTo(cx + w * 0.37f, cy + h * 0.08f, cx + w * 0.44f, cy - h * 0.04f)
            quadraticTo(cx + w * 0.46f, cy - h * 0.07f, cx + w * 0.48f, cy - h * 0.08f)
            quadraticTo(cx + w * 0.44f, cy + h * 0.06f, cx + w * 0.36f, cy + h * 0.18f)
            quadraticTo(cx + w * 0.31f, cy + h * 0.21f, cx + w * 0.26f, cy + h * 0.22f)
        }

        // Right flank to right front paw
        quadraticTo(cx + w * 0.24f, cy + h * 0.30f, cx + w * 0.15f, pawTopY)
        lineTo(cx + w * 0.15f, bottomY - h * 0.04f)
        quadraticTo(cx + w * 0.15f, bottomY, cx + w * 0.08f, bottomY)
        lineTo(cx, bottomY)

        close()
    }
}
