package com.andy.fielddogwater.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.FieldScene
import com.andy.fielddogwater.domain.model.FieldStage
import com.andy.fielddogwater.ui.theme.AppTheme

/**
 * Compose port of iOS `Views/Field/FieldVectorSceneView.swift`.
 *
 * Layer order, geometry (all ratios against the view box), the stage-driven
 * ground gradient, the per-stage vegetation rows and the 100% celebration
 * layer all follow the iOS implementation. iOS accepts a `progress` parameter
 * but never reads it while drawing — only `stage` affects the output — so it
 * is omitted here.
 *
 * Two SwiftUI/Compose differences had to be handled as equivalents:
 *  - `LinearGradient(startPoint: .top, endPoint: .bottom)` on a Shape spans the
 *    shape's own frame, which for a frame-less `Path` is the full view box.
 *    Android therefore resolves those gradients over `0f..h`, not over the
 *    path's bounding box.
 *  - SF-Symbol decoration (`camera.macro` flowers, `sparkles` butterflies,
 *    `sun.max.fill`) is redrawn as vector primitives. No emoji, no bitmaps.
 */
@Composable
fun FieldVectorSceneView(
    scene: FieldScene,
    stage: FieldStage,
    height: Dp,
    modifier: Modifier = Modifier
) {
    val transition = rememberInfiniteTransition(label = "field_wind")
    // iOS: .easeInOut(duration: 3.0).repeatForever(autoreverses: true)
    val windPhase by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 3000, easing = EaseInOutIOS),
            repeatMode = RepeatMode.Reverse
        ),
        label = "windPhase"
    )

    val skyColor = parseHex(scene.skyColorHex)
    val groundColor = parseHex(scene.groundColorHex)

    Box(
        modifier = modifier
            .height(height)
            // iOS: .shadow(black 8%, radius 12, y 6) then .clipShape(...)
            .shadow(
                elevation = 6.dp,
                shape = RoundedCornerShape(24.dp),
                ambientColor = Color.Black.copy(alpha = 0.08f),
                spotColor = Color.Black.copy(alpha = 0.08f)
            )
            .clip(RoundedCornerShape(24.dp))
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height

            // 1. Sky & atmosphere
            drawRect(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        skyColor,
                        skyColor.copy(alpha = 0.6f),
                        Color.White.copy(alpha = 0.3f)
                    ),
                    startY = 0f,
                    endY = h
                )
            )

            // 2. Distant hills
            val hills = Path().apply {
                moveTo(0f, h * 0.55f)
                quadraticTo(w * 0.20f, h * 0.42f, w * 0.45f, h * 0.50f)
                quadraticTo(w * 0.75f, h * 0.46f, w, h * 0.58f)
                lineTo(w, h)
                lineTo(0f, h)
                close()
            }
            drawPath(
                path = hills,
                brush = Brush.verticalGradient(
                    colors = listOf(
                        groundColor.copy(alpha = 0.4f),
                        groundColor.copy(alpha = 0.6f)
                    ),
                    startY = 0f,
                    endY = h
                )
            )

            // 3. Sun & clouds
            val sunCenter = Offset(w * 0.82f, h * 0.22f)
            val sunOuter = 28.dp.toPx()
            val sunInnerStop = 5.dp.toPx() / sunOuter
            drawCircle(
                brush = Brush.radialGradient(
                    // iOS: startRadius 5, endRadius 28
                    colorStops = arrayOf(
                        0f to SUN_CORE,
                        sunInnerStop to SUN_CORE,
                        1f to SUN_RIM
                    ),
                    center = sunCenter,
                    radius = sunOuter
                ),
                radius = 22.dp.toPx(),
                center = sunCenter
            )

            drawCloud(
                centerX = w * 0.25f,
                centerY = h * 0.18f,
                width = 70.dp.toPx(),
                height = 26.dp.toPx(),
                color = Color.White.copy(alpha = 0.85f)
            )
            drawCloud(
                centerX = w * 0.65f,
                centerY = h * 0.28f,
                width = 50.dp.toPx(),
                height = 20.dp.toPx(),
                color = Color.White.copy(alpha = 0.70f)
            )

            // 4. Ground & field base
            val ground = Path().apply {
                moveTo(0f, h * 0.62f)
                quadraticTo(w * 0.25f, h * 0.65f, w * 0.55f, h * 0.58f)
                quadraticTo(w * 0.80f, h * 0.55f, w, h * 0.64f)
                lineTo(w, h)
                lineTo(0f, h)
                close()
            }
            val groundColors = when (stage) {
                FieldStage.WASTELAND -> listOf(Color(0xFFB88C61), Color(0xFF8C6647))
                FieldStage.TINY_SPROUTS -> listOf(Color(0xFF99AD59), Color(0xFF738C40))
                FieldStage.GROWING_PLANTS, FieldStage.RICE_PADDY ->
                    listOf(groundColor, groundColor.copy(alpha = 0.85f))
                FieldStage.NEAR_COMPLETE, FieldStage.LUSH_PARADISE ->
                    listOf(groundColor, AppTheme.freshSprout)
            }
            drawPath(
                path = ground,
                brush = Brush.verticalGradient(colors = groundColors, startY = 0f, endY = h)
            )

            // 5. Glistening water stream (everything except the barren stage)
            if (stage != FieldStage.WASTELAND) {
                val stream = Path().apply {
                    moveTo(w * 0.35f, h * 0.62f)
                    quadraticTo(w * 0.42f, h * 0.80f, w * 0.50f, h)
                    lineTo(w * 0.65f, h)
                    quadraticTo(w * 0.55f, h * 0.80f, w * 0.42f, h * 0.62f)
                    close()
                }
                drawPath(
                    path = stream,
                    brush = Brush.verticalGradient(
                        colors = listOf(
                            AppTheme.waterLight.copy(alpha = 0.6f),
                            AppTheme.waterBlue.copy(alpha = 0.8f)
                        ),
                        startY = 0f,
                        endY = h
                    )
                )
            }

            // 6. Vegetation & crops per stage
            drawVegetation(stage = stage, windPhase = windPhase, w = w, h = h)

            // 7. 100% celebration layer (border shimmer; badge is composed below)
            if (stage == FieldStage.LUSH_PARADISE) {
                drawRoundRect(
                    brush = Brush.linearGradient(
                        colors = listOf(
                            AppTheme.riceGold.copy(alpha = 0.7f),
                            Color.Transparent,
                            AppTheme.freshSprout.copy(alpha = 0.7f)
                        ),
                        start = Offset(0f, 0f),
                        end = Offset(w, h)
                    ),
                    cornerRadius = CornerRadius(24.dp.toPx()),
                    style = Stroke(width = 2.5.dp.toPx())
                )
            }
        }

        if (stage == FieldStage.LUSH_PARADISE) {
            // iOS positions the badge centre at y = 0.16 * h
            HarvestBadge(
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .offset(y = height * 0.16f - 13.dp)
            )
        }
    }
}

/** iOS `.easeInOut` == cubic-bezier(0.42, 0, 0.58, 1). */
private val EaseInOutIOS = CubicBezierEasing(0.42f, 0f, 0.58f, 1f)

private val SUN_CORE = Color(0xFFFFEB80)
private val SUN_RIM = Color(0xFFFFB34D)

/** SwiftUI `.orange` / `.pink`. */
private val SWIFT_ORANGE = Color(0xFFFF9500)
private val SWIFT_PINK = Color(0xFFFF2D55)

// Intrinsic item widths in iOS, in points.
private const val W_CRACK_D = 20f
private const val W_SPROUT_D = 12f   // HStack(spacing: -2) of two 7pt circles
private const val W_CROP_D = 10f
private const val W_FLOWER_D = 14f   // SF Symbol camera.macro at 14pt
private const val W_STALK_D = 8f     // HStack(spacing: -2) of two 5pt capsules
private const val W_SPARKLE_D = 14f  // SF Symbol sparkles at 14pt

/** iOS `celebrationLayer` badge: sun icon + localized "Harvest Day". */
@Composable
private fun HarvestBadge(modifier: Modifier = Modifier) {
    Row(
        modifier = modifier
            .clip(CircleShape)
            .background(Color.White.copy(alpha = 0.72f))
            .padding(horizontal = 10.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Canvas(modifier = Modifier.size(12.dp)) {
            // sun.max.fill replacement: core disc + 8 rays
            val c = Offset(size.width / 2f, size.height / 2f)
            drawCircle(color = AppTheme.riceGold, radius = size.width * 0.26f, center = c)
            val ray = size.width * 0.46f
            for (i in 0 until 8) {
                val a = Math.toRadians((i * 45).toDouble())
                val dx = (Math.cos(a) * ray).toFloat()
                val dy = (Math.sin(a) * ray).toFloat()
                drawLine(
                    color = AppTheme.riceGold,
                    start = Offset(c.x + dx * 0.62f, c.y + dy * 0.62f),
                    end = Offset(c.x + dx, c.y + dy),
                    strokeWidth = size.width * 0.12f,
                    cap = StrokeCap.Round
                )
            }
        }
        Spacer(modifier = Modifier.width(5.dp))
        Text(
            // field_harvest_badge (zh-Hant / en)
            text = stringResource(R.string.field_harvest_badge),
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            color = Color(0xFF1E211F)
        )
    }
}

private fun DrawScope.drawCloud(
    centerX: Float,
    centerY: Float,
    width: Float,
    height: Float,
    color: Color
) {
    drawRoundRect(
        color = color,
        topLeft = Offset(centerX - width / 2f, centerY - height / 2f),
        size = Size(width, height),
        cornerRadius = CornerRadius(14.dp.toPx())
    )
}

/**
 * iOS `HStack` layout: children laid out edge to edge with a fixed spacing,
 * the whole row centred on `centerX`. Returns each child's left edge.
 */
private fun rowLeftEdges(widths: List<Float>, spacing: Float, centerX: Float): List<Float> {
    val total = widths.sum() + spacing * (widths.size - 1)
    var x = centerX - total / 2f
    val out = ArrayList<Float>(widths.size)
    for (wd in widths) {
        out.add(x)
        x += wd + spacing
    }
    return out
}

private fun DrawScope.drawVegetation(
    stage: FieldStage,
    windPhase: Float,
    w: Float,
    h: Float
) {
    val cx = w * 0.5f
    when (stage) {
        FieldStage.WASTELAND -> {
            // HStack(spacing: 30) of 3 dry cracks, centred at (0.5w, 0.78h)
            val spacing = 30.dp.toPx()
            val itemW = W_CRACK_D.dp.toPx()
            val halves = rowLeftEdges(List(3) { itemW }, spacing, cx)
            val topY = h * 0.78f - 5.dp.toPx()   // 20x10 box centred on 0.78h
            for (x in halves) {
                val crack = Path().apply {
                    moveTo(x, topY)
                    lineTo(x + 10.dp.toPx(), topY + 8.dp.toPx())
                    lineTo(x + 18.dp.toPx(), topY + 4.dp.toPx())
                }
                drawPath(
                    path = crack,
                    color = Color.Black.copy(alpha = 0.25f),
                    style = Stroke(width = 1.5.dp.toPx())
                )
            }
        }

        FieldStage.TINY_SPROUTS -> {
            // HStack(spacing: 24) of 5 sprouts (12pt wide), centred at (0.5w, 0.75h)
            val spacing = 24.dp.toPx()
            val itemW = W_SPROUT_D.dp.toPx()
            for (x in rowLeftEdges(List(5) { itemW }, spacing, cx)) {
                drawSprout(x + itemW / 2f, h * 0.75f)
            }
        }

        FieldStage.GROWING_PLANTS -> {
            // HStack(spacing: 20) alternating crop (10pt) / flower (14pt)
            val spacing = 20.dp.toPx()
            val widths = listOf(
                W_CROP_D.dp.toPx(), W_FLOWER_D.dp.toPx(),
                W_CROP_D.dp.toPx(), W_FLOWER_D.dp.toPx(),
                W_CROP_D.dp.toPx(), W_FLOWER_D.dp.toPx()
            )
            val y = h * 0.74f
            rowLeftEdges(widths, spacing, cx).forEachIndexed { i, x ->
                val c = x + widths[i] / 2f
                if (i % 2 == 0) drawGrowingCrop(c, y, isGolden = false, windPhase = windPhase)
                else drawFlower(c, y)
            }
        }

        FieldStage.RICE_PADDY -> {
            // HStack(spacing: 16) of 8 stalks (8pt wide), centred at (0.5w, 0.72h)
            val spacing = 16.dp.toPx()
            val itemW = W_STALK_D.dp.toPx()
            for (x in rowLeftEdges(List(8) { itemW }, spacing, cx)) {
                drawRiceStalk(x + itemW / 2f, h * 0.72f, isGolden = false, windPhase = windPhase)
            }
        }

        FieldStage.NEAR_COMPLETE -> {
            // HStack(spacing: 14) of 9 stalks, every other one golden
            val spacing = 14.dp.toPx()
            val itemW = W_STALK_D.dp.toPx()
            rowLeftEdges(List(9) { itemW }, spacing, cx).forEachIndexed { i, x ->
                drawRiceStalk(x + itemW / 2f, h * 0.70f, isGolden = i % 2 == 0, windPhase = windPhase)
            }
        }

        FieldStage.LUSH_PARADISE -> {
            // HStack(spacing: 12) of 10 golden stalks, centred at (0.5w, 0.70h)
            val spacing = 12.dp.toPx()
            val itemW = W_STALK_D.dp.toPx()
            for (x in rowLeftEdges(List(10) { itemW }, spacing, cx)) {
                drawRiceStalk(x + itemW / 2f, h * 0.70f, isGolden = true, windPhase = windPhase)
            }

            // HStack(spacing: 40) of 2 sparkle icons at (0.5w, 0.45h)
            val bSpacing = 40.dp.toPx()
            val sparkW = W_SPARKLE_D.dp.toPx()
            val bXs = rowLeftEdges(listOf(sparkW, sparkW), bSpacing, cx)
            drawSparkle(bXs[0] + sparkW / 2f, h * 0.45f - 15.dp.toPx() * windPhase, SWIFT_ORANGE)
            drawSparkle(bXs[1] + sparkW / 2f, h * 0.45f + 10.dp.toPx() * windPhase, SWIFT_PINK)
        }
    }
}

/** iOS `sproutItem`: two 7x10 leaves, spacing -2, rotated ∓25°, centres 5pt apart. */
private fun DrawScope.drawSprout(cx: Float, cy: Float) {
    val leafW = 7.dp.toPx()
    val leafH = 10.dp.toPx()
    val half = 5.dp.toPx() / 2f
    rotate(degrees = -25f, pivot = Offset(cx - half, cy)) {
        drawOval(
            color = AppTheme.freshSprout,
            topLeft = Offset(cx - half - leafW / 2f, cy - leafH / 2f),
            size = Size(leafW, leafH)
        )
    }
    rotate(degrees = 25f, pivot = Offset(cx + half, cy)) {
        drawOval(
            color = AppTheme.paddyGreen,
            topLeft = Offset(cx + half - leafW / 2f, cy - leafH / 2f),
            size = Size(leafW, leafH)
        )
    }
}

/**
 * iOS `growingCropItem`: VStack(spacing: -3) of a 10x14 head and a 2x16 stem.
 * VStack is 27pt tall, so the head centre sits at -6.5 and the stem at +5.5.
 */
private fun DrawScope.drawGrowingCrop(cx: Float, cy: Float, isGolden: Boolean, windPhase: Float) {
    rotate(degrees = windPhase * 6f - 3f, pivot = Offset(cx, cy)) {
        drawOval(
            color = if (isGolden) AppTheme.riceGold else AppTheme.freshSprout,
            topLeft = Offset(cx - 5.dp.toPx(), cy - 6.5.dp.toPx() - 7.dp.toPx()),
            size = Size(10.dp.toPx(), 14.dp.toPx())
        )
        drawRect(
            color = AppTheme.paddyGreen,
            topLeft = Offset(cx - 1.dp.toPx(), cy + 5.5.dp.toPx() - 8.dp.toPx()),
            size = Size(2.dp.toPx(), 16.dp.toPx())
        )
    }
}

/** SF Symbol `camera.macro` replacement: 6 pink petals with a green centre. */
private fun DrawScope.drawFlower(cx: Float, cy: Float) {
    for (i in 0 until 6) {
        val a = Math.toRadians((i * 60.0))
        val dx = (Math.cos(a) * 4.dp.toPx()).toFloat()
        val dy = (Math.sin(a) * 4.dp.toPx()).toFloat()
        drawCircle(
            color = SWIFT_PINK.copy(alpha = 0.85f),
            radius = 3.dp.toPx(),
            center = Offset(cx + dx, cy + dy)
        )
    }
    drawCircle(color = AppTheme.paddyGreen, radius = 1.6.dp.toPx(), center = Offset(cx, cy))
}

/**
 * iOS `riceStalkItem`: VStack(spacing: -4) of an 8x12 ear pair and a 2.5x26 stem.
 * VStack is 34pt tall: ear centres at -11 (±1.5 apart), stem centre at +4.
 */
private fun DrawScope.drawRiceStalk(cx: Float, cy: Float, isGolden: Boolean, windPhase: Float) {
    rotate(degrees = windPhase * 8f - 4f, pivot = Offset(cx, cy)) {
        drawRect(
            color = if (isGolden) AppTheme.wheatWarm else AppTheme.paddyGreen,
            topLeft = Offset(cx - 1.25.dp.toPx(), cy + 4.dp.toPx() - 13.dp.toPx()),
            size = Size(2.5.dp.toPx(), 26.dp.toPx())
        )
        val earTop = cy - 11.dp.toPx() - 6.dp.toPx()
        val earOffset = 1.5.dp.toPx()
        rotate(degrees = -18f, pivot = Offset(cx - earOffset, cy - 11.dp.toPx())) {
            drawRoundRect(
                color = if (isGolden) AppTheme.riceGold else AppTheme.freshSprout,
                topLeft = Offset(cx - earOffset - 2.5.dp.toPx(), earTop),
                size = Size(5.dp.toPx(), 12.dp.toPx()),
                cornerRadius = CornerRadius(2.5.dp.toPx())
            )
        }
        rotate(degrees = 18f, pivot = Offset(cx + earOffset, cy - 11.dp.toPx())) {
            drawRoundRect(
                color = if (isGolden) AppTheme.riceGold else AppTheme.paddyGreen,
                topLeft = Offset(cx + earOffset - 2.5.dp.toPx(), earTop),
                size = Size(5.dp.toPx(), 12.dp.toPx()),
                cornerRadius = CornerRadius(2.5.dp.toPx())
            )
        }
    }
}

/** SF Symbol `sparkles` replacement drawn inside a 14pt box centred on (cx, cy). */
private fun DrawScope.drawSparkle(cx: Float, cy: Float, color: Color) {
    val r = 7.dp.toPx()
    val t = 2.2.dp.toPx()
    val path = Path().apply {
        moveTo(cx, cy - r)
        lineTo(cx + t, cy - t)
        lineTo(cx + r, cy)
        lineTo(cx + t, cy + t)
        lineTo(cx, cy + r)
        lineTo(cx - t, cy + t)
        lineTo(cx - r, cy)
        lineTo(cx - t, cy - t)
        close()
    }
    drawPath(path, color)
}

private fun parseHex(hex: String): Color {
    return try {
        val cleaned = hex.removePrefix("#")
        val value = cleaned.toLong(16)
        if (cleaned.length == 8) Color(value) else Color(0xFF000000 or value)
    } catch (_: Exception) {
        AppTheme.streamCyan
    }
}
