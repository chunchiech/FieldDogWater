package com.andy.fielddogwater.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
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
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogCoatColor
import com.andy.fielddogwater.domain.model.DogEarType
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlinx.coroutines.delay

/**
 * 1:1 port of iOS `Views/Dog/DogVectorArtView.swift`.
 *
 * Every geometry value below is the literal iOS `size`-relative ratio, and the
 * draw order matches the iOS ZStack order:
 *   glow -> tail -> body(torso, chest, paws, collar+bell) -> head(ears, head base,
 *   spotted patch, snout, nose, mouth, cheeks, eyes) -> mood overlays.
 *
 * Coordinate convention: iOS builds subviews in a `size x size` box with default
 * centre alignment and then applies `.offset(...)`. The equivalent absolute point is
 * `(0.5 + dx) * size`. HStack children are spaced exactly as in iOS, so their centres
 * are recomputed from the same stack widths.
 *
 * iOS uses SF Symbols for the mood overlays; those are redrawn here as vector
 * paths (no emoji, no bitmaps).
 */
@Composable
fun DogVectorArtView(
    dog: Dog,
    modifier: Modifier = Modifier,
    mood: DogMood = DogMood.CHEERFUL,
    size: Dp = 120.dp,
    isAnimated: Boolean = true
) {
    val ios = mood.toIOSMood()

    val primary = parseHexColor(dog.coatColor.hexColor, Color(0xFFE6A64D))
    val secondary = parseHexColor(dog.coatColor.secondaryHex, primary)
    val collar = parseHexColor(dog.collarColorHex, Color(0xFFE74C3C))

    // iOS: withAnimation(.easeInOut(duration: tailSpeed).repeatForever(autoreverses: true)) { tailAngle = tailRange }
    val transition = rememberInfiniteTransition(label = "dog_vector_art")
    val tailProgress by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(
                durationMillis = (ios.tailSpeed * 1000f).toInt(),
                easing = EaseInOutIOS
            ),
            repeatMode = RepeatMode.Reverse
        ),
        label = "tailAngle"
    )
    // iOS: withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { breatheOffset = 2.5 }
    val breatheProgress by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 1600, easing = EaseInOutIOS),
            repeatMode = RepeatMode.Reverse
        ),
        label = "breatheOffset"
    )

    // iOS: Timer.scheduledTimer(withTimeInterval: 4.0) { blink = true; +0.15s -> blink = false }
    var blink by remember { mutableStateOf(false) }
    LaunchedEffect(isAnimated) {
        blink = false
        if (!isAnimated) return@LaunchedEffect
        while (true) {
            delay(4000)
            blink = true
            delay(150)
            blink = false
        }
    }

    val tailAngle = if (isAnimated) tailProgress * ios.tailRange else 0f
    val breatheDp = if (isAnimated) breatheProgress * 2.5f else 0f

    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(size)) {
            val s = this@Canvas.size.minDimension
            val bY = breatheDp.dp.toPx()

            // Optical vertical centering: shift up by 0.03s to achieve balanced top/bottom margins
            val opticalCenterOffsetY = -s * 0.03f

            // Ear-type optical visual weight compensation: floppy/round ears sit lower/wider, so give slight boost
            val earScale = when (dog.earType) {
                DogEarType.FLOPPY -> 1.05f
                DogEarType.SEMI_PRICK, DogEarType.ROUND -> 1.02f
                DogEarType.PRICK -> 1.0f
            }

            translate(left = 0f, top = opticalCenterOffsetY) {
                scale(scale = earScale, pivot = Offset(s * 0.5f, s * 0.5f)) {
                    drawGlow(ios, s)
                    drawTail(primary, secondary, s, tailAngle)
                    drawBody(dog, primary, secondary, collar, s, bY)
                    drawHead(dog, ios, primary, secondary, s, bY * 0.6f, blink)
                    drawMoodOverlays(ios, s)
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Mood mapping (iOS DogMood has 6 bands; Android keeps 7 values for other screens)
// ---------------------------------------------------------------------------

private enum class IOSMood {
    VERY_THIRSTY, WAKING_UP, ENERGIZING, CHEERFUL, EXCITED, FULLY_HYDRATED
}

private fun DogMood.toIOSMood(): IOSMood = when (this) {
    DogMood.THIRSTY -> IOSMood.VERY_THIRSTY
    DogMood.SLEEPY -> IOSMood.WAKING_UP
    DogMood.WAKING_UP -> IOSMood.WAKING_UP
    DogMood.PLAYFUL -> IOSMood.ENERGIZING
    DogMood.CHEERFUL -> IOSMood.CHEERFUL
    DogMood.EXCITED -> IOSMood.EXCITED
    DogMood.FULLY_HYDRATED -> IOSMood.FULLY_HYDRATED
}

/** iOS `setupAnimations()` tail speed / range per mood. */
private val IOSMood.tailSpeed: Float
    get() = when (this) {
        IOSMood.VERY_THIRSTY -> 1.2f
        IOSMood.WAKING_UP -> 0.8f
        IOSMood.ENERGIZING -> 0.5f
        IOSMood.CHEERFUL -> 0.35f
        IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> 0.22f
    }

private val IOSMood.tailRange: Float
    get() = when (this) {
        IOSMood.VERY_THIRSTY -> 4f
        IOSMood.WAKING_UP -> 10f
        IOSMood.ENERGIZING -> 18f
        IOSMood.CHEERFUL -> 25f
        IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> 32f
    }

/** iOS `earAngle(isLeft:)`. */
private fun IOSMood.earAngle(isLeft: Boolean): Float = when (this) {
    IOSMood.VERY_THIRSTY -> if (isLeft) -35f else 35f
    IOSMood.WAKING_UP -> if (isLeft) -20f else 20f
    IOSMood.ENERGIZING, IOSMood.CHEERFUL -> if (isLeft) -10f else 10f
    IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> if (isLeft) -5f else 5f
}

/** iOS `.easeInOut` = cubic-bezier(0.42, 0, 0.58, 1). */
private val EaseInOutIOS = CubicBezierEasing(0.42f, 0f, 0.58f, 1f)

// ---------------------------------------------------------------------------
// Layers
// ---------------------------------------------------------------------------

/** iOS glow: radial riceGold 0.4 -> clear, startRadius 0.2s, endRadius 0.65s. */
private fun DrawScope.drawGlow(mood: IOSMood, s: Float) {
    if (mood != IOSMood.FULLY_HYDRATED) return
    val c = Offset(s * 0.5f, s * 0.5f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(AppTheme.riceGold.copy(alpha = 0.4f), Color.Transparent),
            center = c,
            radius = s * 0.65f
        ),
        radius = s * 0.65f,
        center = c
    )
}

/**
 * iOS `tailView`: path in the size x size box, `.offset(x: 0.28s, y: 0.12s)`,
 * gradient primary->secondary bottomLeading->topTrailing, rotated about
 * `.bottomLeading` (which is the offset view's (0, size) corner).
 */
private fun DrawScope.drawTail(
    primary: Color,
    secondary: Color,
    s: Float,
    tailAngle: Float
) {
    val pivot = Offset(s * 0.28f, s * 1.12f) // view bottomLeading after offset
    rotate(degrees = tailAngle, pivot = pivot) {
        val path = Path().apply {
            moveTo(s * 0.28f, s * 0.24f)                                            // (0, 0.12s)
            quadraticTo(s * 0.42f, s * 0.18f, s * 0.46f, s * 0.04f)           // ctrl(0.14s,0.06s) -> (0.18s,-0.08s)
            quadraticTo(s * 0.40f, s * 0.12f, s * 0.32f, s * 0.26f)           // ctrl(0.12s,0)      -> (0.04s,0.14s)
            close()
        }
        drawPath(
            path = path,
            brush = Brush.linearGradient(
                colors = listOf(primary, secondary),
                start = Offset(0f, s),
                end = Offset(s, 0f)
            )
        )
    }
}

/** iOS `dogBodyView` (offset y = breatheOffset). */
private fun DrawScope.drawBody(
    dog: Dog,
    primary: Color,
    secondary: Color,
    collar: Color,
    s: Float,
    bY: Float
) {
    // Main torso: Ellipse 0.52s x 0.44s, gradient primary -> primary(0.9), offset y 0.18s
    val torsoCx = s * 0.50f
    val torsoCy = s * 0.68f + bY
    val torsoRx = s * 0.26f
    val torsoRy = s * 0.22f
    drawOval(
        brush = Brush.verticalGradient(
            colors = listOf(primary, primary.copy(alpha = 0.9f)),
            startY = torsoCy - torsoRy,
            endY = torsoCy + torsoRy
        ),
        topLeft = Offset(torsoCx - torsoRx, torsoCy - torsoRy),
        size = Size(torsoRx * 2f, torsoRy * 2f)
    )

    // Underbelly / chest patch: yellowWhite | spotted | blackBack
    if (dog.coatColor == DogCoatColor.YELLOW_WHITE ||
        dog.coatColor == DogCoatColor.SPOTTED ||
        dog.coatColor == DogCoatColor.BLACK_BACK
    ) {
        val cx = s * 0.50f
        val cy = s * 0.70f + bY
        val rx = s * 0.16f
        val ry = s * 0.15f
        drawOval(
            color = secondary,
            topLeft = Offset(cx - rx, cy - ry),
            size = Size(rx * 2f, ry * 2f)
        )
    }

    // Front paws: two RoundedRectangle 0.11s x 0.16s, corner 0.04s, HStack spacing 0.14s, offset y 0.34s
    val pawColor = if (dog.coatColor == DogCoatColor.YELLOW_WHITE) secondary else primary
    val pawW = s * 0.11f
    val pawH = s * 0.16f
    val pawTop = s * 0.84f + bY - pawH / 2f
    drawRoundRect(
        color = pawColor,
        topLeft = Offset(s * 0.375f - pawW / 2f, pawTop),
        size = Size(pawW, pawH),
        cornerRadius = CornerRadius(s * 0.04f)
    )
    drawRoundRect(
        color = pawColor,
        topLeft = Offset(s * 0.625f - pawW / 2f, pawTop),
        size = Size(pawW, pawH),
        cornerRadius = CornerRadius(s * 0.04f)
    )

    // Collar: Capsule 0.36s x 0.06s at offset y 0.06s (ZStack centre y = 0.5s)
    val collarH = s * 0.06f
    drawRoundRect(
        color = collar,
        topLeft = Offset(s * 0.50f - s * 0.18f, s * 0.56f + bY - collarH / 2f),
        size = Size(s * 0.36f, collarH),
        cornerRadius = CornerRadius(collarH / 2f)
    )

    // Bell: Circle 0.08s, riceGold, overlay stroke orange 0.6 @1pt, offset y 0.035s
    val bellC = Offset(s * 0.50f, s * 0.595f + bY)
    val bellR = s * 0.04f
    drawCircle(color = AppTheme.riceGold, radius = bellR, center = bellC)
    drawCircle(
        color = Color(0xFFFF9800).copy(alpha = 0.6f),
        radius = bellR,
        center = bellC,
        style = Stroke(width = 1.dp.toPx())
    )
}

/** iOS `dogHeadView` (offset y = breatheOffset * 0.6). */
private fun DrawScope.drawHead(
    dog: Dog,
    mood: IOSMood,
    primary: Color,
    secondary: Color,
    s: Float,
    bY: Float,
    blink: Boolean
) {
    drawEars(dog.earType, mood, primary, s, bY)

    // Head base: Circle in a 0.48s x 0.44s frame -> ellipse, offset y -0.08s
    val headCx = s * 0.50f
    val headCy = s * 0.42f + bY
    val headRx = s * 0.24f
    val headRy = s * 0.22f
    drawOval(
        brush = Brush.verticalGradient(
            colors = listOf(primary, primary.copy(alpha = 0.95f)),
            startY = headCy - headRy,
            endY = headCy + headRy
        ),
        topLeft = Offset(headCx - headRx, headCy - headRy),
        size = Size(headRx * 2f, headRy * 2f)
    )

    // Spotted head patch: Circle 0.16s x 0.14s, offset (-0.10s, -0.14s)
    if (dog.coatColor == DogCoatColor.SPOTTED) {
        val cx = s * 0.40f
        val cy = s * 0.36f + bY
        drawOval(
            color = secondary,
            topLeft = Offset(cx - s * 0.08f, cy - s * 0.07f),
            size = Size(s * 0.16f, s * 0.14f)
        )
    }

    // Snout: Ellipse 0.24s x 0.18s, yellowWhite/cream -> secondary, else white 0.85, offset y -0.04s
    val snoutColor =
        if (dog.coatColor == DogCoatColor.YELLOW_WHITE || dog.coatColor == DogCoatColor.CREAM) secondary
        else Color.White.copy(alpha = 0.85f)
    val snoutCx = s * 0.50f
    val snoutCy = s * 0.46f + bY
    drawOval(
        color = snoutColor,
        topLeft = Offset(snoutCx - s * 0.12f, snoutCy - s * 0.09f),
        size = Size(s * 0.24f, s * 0.18f)
    )

    // Nose: triangle (0.46s,0.43s)->(0.54s,0.43s)->(0.50s,0.47s)
    val nosePath = Path().apply {
        moveTo(s * 0.46f, s * 0.43f + bY)
        lineTo(s * 0.54f, s * 0.43f + bY)
        lineTo(s * 0.50f, s * 0.47f + bY)
        close()
    }
    drawPath(nosePath, Color(0xFF261F1F))

    drawMouth(mood, s, bY)

    // Cheeks blush: cheerful | excited | fullyHydrated, two circles 0.08s x 0.05s, HStack spacing 0.32s, offset y -0.05s
    if (mood == IOSMood.CHEERFUL || mood == IOSMood.EXCITED || mood == IOSMood.FULLY_HYDRATED) {
        val cy = s * 0.45f + bY
        listOf(s * 0.30f, s * 0.70f).forEach { cx ->
            drawOval(
                color = Color(0xFFFFC0CB).copy(alpha = 0.35f),
                topLeft = Offset(cx - s * 0.04f, cy - s * 0.025f),
                size = Size(s * 0.08f, s * 0.05f)
            )
        }
    }

    drawEyes(mood, s, bY, blink)
}

/** iOS `earsView` + `EarShape` (prick / floppy / semiPrick; round reuses semiPrick). */
private fun DrawScope.drawEars(
    earType: DogEarType,
    mood: IOSMood,
    primary: Color,
    s: Float,
    bY: Float
) {
    val earW = s * 0.14f
    val earH = s * 0.20f
    val earCy = s * 0.30f + bY
    listOf(true to s * 0.32f, false to s * 0.68f).forEach { (isLeft, cx) ->
        rotate(degrees = mood.earAngle(isLeft), pivot = Offset(cx, earCy)) {
            val outer = earPath(earType, cx, earCy, earW, earH, 1f)
            drawPath(outer, primary)
            val inner = earPath(earType, cx, earCy, earW, earH, 0.6f)
            drawPath(inner, Color(0xFFFFC0CB).copy(alpha = 0.25f))
        }
    }
}

private fun earPath(
    earType: DogEarType,
    cx: Float,
    cy: Float,
    w: Float,
    h: Float,
    scale: Float
): Path {
    val sw = w * scale
    val sh = h * scale
    return Path().apply {
        when (earType) {
            DogEarType.PRICK -> {
                moveTo(cx - sw * 0.5f, cy + sh * 0.5f)
                lineTo(cx, cy - sh * 0.5f)
                lineTo(cx + sw * 0.5f, cy + sh * 0.5f)
                close()
            }
            DogEarType.FLOPPY -> {
                moveTo(cx - sw * 0.4f, cy - sh * 0.5f)
                quadraticTo(cx + sw * 0.6f, cy, cx + sw * 0.4f, cy + sh * 0.5f)
                quadraticTo(cx - sw * 0.6f, cy, cx - sw * 0.4f, cy - sh * 0.5f)
                close()
            }
            // iOS EarShape: .semiPrick, .round -> SemiPrickEarShape
            DogEarType.SEMI_PRICK, DogEarType.ROUND -> {
                moveTo(cx - sw * 0.5f, cy + sh * 0.5f)
                lineTo(cx - sw * 0.2f, cy - sh * 0.4f)
                lineTo(cx + sw * 0.4f, cy - sh * 0.1f)
                lineTo(cx + sw * 0.5f, cy + sh * 0.5f)
                close()
            }
        }
    }
}

/** iOS `eyesView` + `eyeElement`; HStack spacing is always 0.20s. */
private fun DrawScope.drawEyes(mood: IOSMood, s: Float, bY: Float, blink: Boolean) {
    val eyeD = when {
        blink -> s * 0.07f
        mood == IOSMood.VERY_THIRSTY -> s * 0.06f
        mood == IOSMood.WAKING_UP || mood == IOSMood.ENERGIZING -> s * 0.07f
        else -> s * 0.08f
    }
    val spacing = s * 0.20f
    val leftCx = s * 0.5f - (eyeD + spacing) / 2f + eyeD / 2f
    val rightCx = s * 0.5f + (eyeD + spacing) / 2f - eyeD / 2f
    val cy = s * 0.38f + bY

    listOf(leftCx, rightCx).forEach { cx ->
        if (blink) {
            // Capsule 0.07s x 0.015s, black 0.8
            drawRoundRect(
                color = Color.Black.copy(alpha = 0.8f),
                topLeft = Offset(cx - s * 0.035f, cy - s * 0.0075f),
                size = Size(s * 0.07f, s * 0.015f),
                cornerRadius = CornerRadius(s * 0.0075f)
            )
            return@forEach
        }
        when (mood) {
            IOSMood.VERY_THIRSTY -> {
                drawOval(
                    color = Color.Black.copy(alpha = 0.75f),
                    topLeft = Offset(cx - s * 0.03f, cy - s * 0.025f),
                    size = Size(s * 0.06f, s * 0.05f)
                )
                drawCircle(
                    color = Color.White,
                    radius = s * 0.01f,
                    center = Offset(cx - 1.dp.toPx(), cy - 1.dp.toPx())
                )
            }
            IOSMood.WAKING_UP, IOSMood.ENERGIZING -> {
                drawCircle(color = Color(0xFF1F1A1A), radius = s * 0.035f, center = Offset(cx, cy))
                drawCircle(
                    color = Color.White,
                    radius = s * 0.0125f,
                    center = Offset(cx - s * 0.012f, cy - s * 0.012f)
                )
            }
            IOSMood.CHEERFUL, IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> {
                drawCircle(color = Color(0xFF1F1A1A), radius = s * 0.04f, center = Offset(cx, cy))
                drawCircle(
                    color = Color.White,
                    radius = s * 0.015f,
                    center = Offset(cx - s * 0.015f, cy - s * 0.015f)
                )
                drawCircle(
                    color = Color.White,
                    radius = s * 0.006f,
                    center = Offset(cx + s * 0.015f, cy + s * 0.015f)
                )
            }
        }
    }
}

/** iOS `mouthView` (offset y = -0.01s). */
private fun DrawScope.drawMouth(mood: IOSMood, s: Float, bY: Float) {
    val dy = bY - s * 0.01f
    when (mood) {
        IOSMood.VERY_THIRSTY -> {
            val p = Path().apply {
                moveTo(s * 0.46f, s * 0.49f + dy)
                quadraticTo(s * 0.50f, s * 0.47f + dy, s * 0.54f, s * 0.49f + dy)
            }
            drawPath(
                path = p,
                color = Color.Black.copy(alpha = 0.7f),
                style = Stroke(width = 2.dp.toPx(), cap = StrokeCap.Round)
            )
        }
        IOSMood.WAKING_UP, IOSMood.ENERGIZING -> {
            val p = Path().apply {
                moveTo(s * 0.45f, s * 0.48f + dy)
                quadraticTo(s * 0.47f, s * 0.51f + dy, s * 0.50f, s * 0.50f + dy)
                quadraticTo(s * 0.53f, s * 0.51f + dy, s * 0.55f, s * 0.48f + dy)
            }
            drawPath(
                path = p,
                color = Color.Black.copy(alpha = 0.8f),
                style = Stroke(width = 2.dp.toPx(), cap = StrokeCap.Round)
            )
        }
        IOSMood.CHEERFUL, IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> {
            // Circle().trim(from: 0, to: 0.5) -> filled bottom half disc, 0.09s diameter
            val d = s * 0.09f
            drawArc(
                color = Color(0xFF661A1A),
                startAngle = 0f,
                sweepAngle = 180f,
                useCenter = true,
                topLeft = Offset(s * 0.50f - d / 2f, s * 0.49f + dy - d / 2f),
                size = Size(d, d)
            )
            // Tongue: 0.06s circle offset y +0.02s
            val td = s * 0.06f
            drawCircle(
                color = Color(0xFFFA8CA6),
                radius = td / 2f,
                center = Offset(s * 0.50f, s * 0.51f + dy)
            )
        }
    }
}

/** iOS `moodOverlays` — SF Symbols replaced by equivalent vector paths. */
private fun DrawScope.drawMoodOverlays(mood: IOSMood, s: Float) {
    when (mood) {
        IOSMood.VERY_THIRSTY -> drawDrop(
            center = Offset(s * 0.78f, s * 0.32f),
            box = s * 0.12f,
            color = AppTheme.waterBlue.copy(alpha = 0.7f)
        )
        IOSMood.CHEERFUL -> drawSparkle(
            center = Offset(s * 0.80f, s * 0.28f),
            radius = s * 0.05f,
            color = AppTheme.freshSprout
        )
        IOSMood.EXCITED -> {
            drawSparkle(Offset(s * 0.78f, s * 0.26f), s * 0.07f, AppTheme.riceGold)
            drawSparkle(Offset(s * 0.87f, s * 0.19f), s * 0.032f, AppTheme.riceGold)
            drawSparkle(Offset(s * 0.69f, s * 0.19f), s * 0.026f, AppTheme.riceGold)
        }
        IOSMood.FULLY_HYDRATED -> {
            drawCrown(center = Offset(s * 0.50f, s * 0.14f), box = s * 0.15f, color = AppTheme.riceGold)
            drawHeart(center = Offset(s * 0.82f, s * 0.28f), box = s * 0.10f, color = Color(0xFFFF9EC4))
        }
        IOSMood.WAKING_UP, IOSMood.ENERGIZING -> Unit
    }
}

private fun DrawScope.drawDrop(center: Offset, box: Float, color: Color) {
    val half = box / 2f
    val p = Path().apply {
        moveTo(center.x, center.y - half)
        quadraticTo(center.x + half, center.y + half * 0.44f, center.x, center.y + half)
        quadraticTo(center.x - half, center.y + half * 0.44f, center.x, center.y - half)
        close()
    }
    drawPath(p, color)
}

private fun DrawScope.drawSparkle(center: Offset, radius: Float, color: Color) {
    val t = radius * 0.32f
    val p = Path().apply {
        moveTo(center.x, center.y - radius)
        lineTo(center.x + t, center.y - t)
        lineTo(center.x + radius, center.y)
        lineTo(center.x + t, center.y + t)
        lineTo(center.x, center.y + radius)
        lineTo(center.x - t, center.y + t)
        lineTo(center.x - radius, center.y)
        lineTo(center.x - t, center.y - t)
        close()
    }
    drawPath(p, color)
}

private fun DrawScope.drawCrown(center: Offset, box: Float, color: Color) {
    val w = box
    val h = box * 0.86f
    val left = center.x - w / 2f
    val top = center.y - h / 2f
    val p = Path().apply {
        moveTo(left, top + h)
        lineTo(left, top + h * 0.30f)
        lineTo(left + w * 0.25f, top + h * 0.62f)
        lineTo(left + w * 0.50f, top + h * 0.05f)
        lineTo(left + w * 0.75f, top + h * 0.62f)
        lineTo(left + w, top + h * 0.30f)
        lineTo(left + w, top + h)
        close()
    }
    drawPath(p, color)
}

private fun DrawScope.drawHeart(center: Offset, box: Float, color: Color) {
    val w = box
    val h = box
    val p = Path().apply {
        moveTo(center.x, center.y + h * 0.45f)
        cubicTo(
            center.x - w * 0.75f, center.y - h * 0.05f,
            center.x - w * 0.40f, center.y - h * 0.55f,
            center.x, center.y - h * 0.15f
        )
        cubicTo(
            center.x + w * 0.40f, center.y - h * 0.55f,
            center.x + w * 0.75f, center.y - h * 0.05f,
            center.x, center.y + h * 0.45f
        )
        close()
    }
    drawPath(p, color)
}

private fun parseHexColor(hex: String?, fallback: Color): Color {
    if (hex.isNullOrBlank()) return fallback
    return try {
        val cleaned = hex.removePrefix("#")
        val value = cleaned.toLong(16)
        if (cleaned.length == 8) Color(value) else Color(0xFF000000L or value)
    } catch (_: Exception) {
        fallback
    }
}
