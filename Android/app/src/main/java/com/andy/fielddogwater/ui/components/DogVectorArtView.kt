package com.andy.fielddogwater.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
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
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.domain.model.CuteActionType
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogCoatColor
import com.andy.fielddogwater.domain.model.DogEarType
import com.andy.fielddogwater.domain.model.DogInteractionState
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogPuppetState
import com.andy.fielddogwater.domain.model.PettingType
import com.andy.fielddogwater.domain.model.PlayActionType
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * 1:1 Parity port of iOS `Views/Dog/DogVectorArtView.swift`.
 *
 * Full puppet animation system featuring:
 * - Dynamic articulation: Head tilt, Ear wiggle, Body wiggle, Jump offset, Squash & stretch
 * - Overlays: Floating heart, Sleeping Zzz, Water & sparkle burst, Greeting alert
 * - Mood-responsive Pixar-grade 3D shading, moist black nose, amber reflections, and golden bell.
 */
@Composable
fun DogVectorArtView(
    dog: Dog,
    modifier: Modifier = Modifier,
    mood: DogMood = DogMood.CHEERFUL,
    size: Dp = 120.dp,
    isAnimated: Boolean = true,
    puppetState: DogPuppetState = DogPuppetState.NORMAL,
    interactionState: DogInteractionState? = null
) {
    val activeState = interactionState ?: puppetState.toInteractionState
    val ios = mood.toIOSMood()

    val primary = parseHexColor(dog.coatColor.hexColor, Color(0xFFE6A64D))
    val secondary = parseHexColor(dog.coatColor.secondaryHex, primary)
    val collar = parseHexColor(dog.collarColorHex, Color(0xFFE74C3C))

    // Interactive Animatable puppet parameters
    val jumpOffsetY = remember { Animatable(0f) }
    val squashStretchX = remember { Animatable(1f) }
    val squashStretchY = remember { Animatable(1f) }
    val headTiltAngle = remember { Animatable(0f) }
    val earWiggleOffset = remember { Animatable(0f) }
    val bodyWiggleAngle = remember { Animatable(0f) }
    val heartOffsetY = remember { Animatable(0f) }
    val heartOpacity = remember { Animatable(0f) }
    val idleZOffset = remember { Animatable(0f) }
    val idleZOpacity = remember { Animatable(0f) }

    var isWaggingFast by remember { mutableStateOf(false) }
    var isSmileEyes by remember { mutableStateOf(false) }
    var isHeadPetBlink by remember { mutableStateOf(false) }
    var showFloatingHeart by remember { mutableStateOf(false) }
    var showWaterBurst by remember { mutableStateOf(false) }

    val isSleepingState = activeState is DogInteractionState.Sleeping

    // State machine driving animations
    LaunchedEffect(activeState) {
        when (activeState) {
            is DogInteractionState.Idle -> {
                isWaggingFast = false
                isSmileEyes = false
                showFloatingHeart = false
                showWaterBurst = false
                launch { jumpOffsetY.animateTo(0f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { squashStretchX.animateTo(1f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { squashStretchY.animateTo(1f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { headTiltAngle.animateTo(0f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { earWiggleOffset.animateTo(0f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { bodyWiggleAngle.animateTo(0f, spring(0.7f, Spring.StiffnessMedium)) }
                launch { idleZOpacity.animateTo(0f, tween(300)) }
                launch { heartOpacity.animateTo(0f, tween(200)) }
            }
            is DogInteractionState.Greeting -> {
                isWaggingFast = true
                isSmileEyes = false
                launch { headTiltAngle.animateTo(6f, spring(0.65f, Spring.StiffnessMedium)) }
                launch { earWiggleOffset.animateTo(3f, spring(0.65f, Spring.StiffnessMedium)) }
                launch {
                    jumpOffsetY.animateTo(-8f, spring(0.65f, Spring.StiffnessMedium))
                    delay(300)
                    jumpOffsetY.animateTo(0f, spring(0.6f, Spring.StiffnessMedium))
                }
            }
            is DogInteractionState.Petting -> {
                when (activeState.type) {
                    is PettingType.Head -> {
                        isWaggingFast = true
                        showFloatingHeart = true
                        isHeadPetBlink = true
                        launch {
                            delay(250)
                            isHeadPetBlink = false
                        }
                        launch { headTiltAngle.animateTo(10f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch { earWiggleOffset.animateTo(4f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch {
                            heartOffsetY.snapTo(0f)
                            heartOpacity.snapTo(1f)
                            heartOffsetY.animateTo(-22f, tween(600, easing = FastOutSlowInEasing))
                            heartOpacity.animateTo(0f, tween(600))
                            showFloatingHeart = false
                        }
                    }
                    is PettingType.Ears -> {
                        isWaggingFast = true
                        isSmileEyes = true
                        launch {
                            repeat(3) {
                                earWiggleOffset.animateTo(6f, tween(120))
                                earWiggleOffset.animateTo(-6f, tween(120))
                            }
                            earWiggleOffset.animateTo(0f, spring())
                        }
                    }
                    is PettingType.Body -> {
                        when (activeState.type.action) {
                            CuteActionType.BOUNCE -> {
                                isWaggingFast = true
                                launch {
                                    squashStretchX.animateTo(0.94f, spring(0.5f, Spring.StiffnessMedium))
                                    squashStretchX.animateTo(1.06f, spring(0.6f, Spring.StiffnessMedium))
                                    squashStretchX.animateTo(1.0f, spring())
                                    isWaggingFast = false
                                }
                                launch {
                                    squashStretchY.animateTo(1.08f, spring(0.5f, Spring.StiffnessMedium))
                                    squashStretchY.animateTo(0.94f, spring(0.6f, Spring.StiffnessMedium))
                                    squashStretchY.animateTo(1.0f, spring())
                                }
                                launch {
                                    jumpOffsetY.animateTo(-16f, spring(0.5f, Spring.StiffnessMedium))
                                    delay(250)
                                    jumpOffsetY.animateTo(0f, spring(0.6f, Spring.StiffnessMedium))
                                }
                            }
                            CuteActionType.PLAYFUL_WIGGLE -> {
                                isWaggingFast = true
                                launch {
                                    repeat(2) {
                                        bodyWiggleAngle.animateTo(7.5f, tween(140))
                                        bodyWiggleAngle.animateTo(-7.5f, tween(140))
                                    }
                                    bodyWiggleAngle.animateTo(0f, spring())
                                    isWaggingFast = false
                                }
                            }
                            CuteActionType.GENTLE_STRETCH -> {
                                launch {
                                    squashStretchX.animateTo(1.10f, tween(400))
                                    delay(100)
                                    squashStretchX.animateTo(1.0f, spring(0.7f, Spring.StiffnessMedium))
                                }
                                launch {
                                    squashStretchY.animateTo(0.92f, tween(400))
                                    delay(100)
                                    squashStretchY.animateTo(1.0f, spring(0.7f, Spring.StiffnessMedium))
                                }
                                launch {
                                    headTiltAngle.animateTo(-6f, tween(400))
                                    delay(100)
                                    headTiltAngle.animateTo(0f, spring(0.7f, Spring.StiffnessMedium))
                                }
                            }
                        }
                    }
                    is PettingType.Belly -> {
                        isWaggingFast = true
                        isSmileEyes = true
                        launch { headTiltAngle.animateTo(-6f, spring(0.65f, Spring.StiffnessMedium)) }
                        launch { jumpOffsetY.animateTo(-4f, spring(0.65f, Spring.StiffnessMedium)) }
                        launch { squashStretchX.animateTo(1.06f, spring(0.65f, Spring.StiffnessMedium)) }
                        launch { squashStretchY.animateTo(0.94f, spring(0.65f, Spring.StiffnessMedium)) }
                    }
                    is PettingType.BellyRoll -> {
                        isWaggingFast = true
                        isSmileEyes = true
                        showFloatingHeart = true
                        launch { bodyWiggleAngle.animateTo(45f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch { headTiltAngle.animateTo(-12f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch { squashStretchX.animateTo(1.12f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch { squashStretchY.animateTo(0.88f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch { jumpOffsetY.animateTo(4f, spring(0.6f, Spring.StiffnessMedium)) }
                        launch {
                            heartOffsetY.snapTo(0f)
                            heartOpacity.snapTo(1f)
                            heartOffsetY.animateTo(-26f, tween(800))
                            heartOpacity.animateTo(0f, tween(600))
                            showFloatingHeart = false
                        }
                    }
                    is PettingType.Continuous -> {
                        isWaggingFast = true
                        isSmileEyes = true
                        showFloatingHeart = true
                        launch {
                            repeat(4) {
                                headTiltAngle.animateTo(5f, tween(200))
                                headTiltAngle.animateTo(-5f, tween(200))
                            }
                            headTiltAngle.animateTo(0f, spring())
                        }
                        launch {
                            heartOffsetY.snapTo(0f)
                            heartOpacity.snapTo(1f)
                            heartOffsetY.animateTo(-30f, tween(1000))
                            heartOpacity.animateTo(0f, tween(600))
                            showFloatingHeart = false
                        }
                    }
                    is PettingType.Nuzzle -> {
                        isWaggingFast = true
                        isSmileEyes = true
                        launch {
                            repeat(2) {
                                headTiltAngle.animateTo(8f, tween(220))
                                headTiltAngle.animateTo(-8f, tween(220))
                            }
                            headTiltAngle.animateTo(0f, spring())
                        }
                    }
                }
            }
            is DogInteractionState.Playing -> {
                val cuteAction = when (activeState.action) {
                    PlayActionType.BOUNCE -> CuteActionType.BOUNCE
                    PlayActionType.PLAYFUL_WIGGLE -> CuteActionType.PLAYFUL_WIGGLE
                    PlayActionType.GENTLE_STRETCH -> CuteActionType.GENTLE_STRETCH
                }
                when (cuteAction) {
                    CuteActionType.BOUNCE -> {
                        isWaggingFast = true
                        launch {
                            squashStretchX.animateTo(0.94f, spring(0.5f, Spring.StiffnessMedium))
                            squashStretchX.animateTo(1.06f, spring(0.6f, Spring.StiffnessMedium))
                            squashStretchX.animateTo(1.0f, spring())
                            isWaggingFast = false
                        }
                        launch {
                            squashStretchY.animateTo(1.08f, spring(0.5f, Spring.StiffnessMedium))
                            squashStretchY.animateTo(0.94f, spring(0.6f, Spring.StiffnessMedium))
                            squashStretchY.animateTo(1.0f, spring())
                        }
                        launch {
                            jumpOffsetY.animateTo(-16f, spring(0.5f, Spring.StiffnessMedium))
                            delay(250)
                            jumpOffsetY.animateTo(0f, spring(0.6f, Spring.StiffnessMedium))
                        }
                    }
                    CuteActionType.PLAYFUL_WIGGLE -> {
                        isWaggingFast = true
                        launch {
                            repeat(2) {
                                bodyWiggleAngle.animateTo(7.5f, tween(140))
                                bodyWiggleAngle.animateTo(-7.5f, tween(140))
                            }
                            bodyWiggleAngle.animateTo(0f, spring())
                            isWaggingFast = false
                        }
                    }
                    CuteActionType.GENTLE_STRETCH -> {
                        launch {
                            squashStretchX.animateTo(1.10f, tween(400))
                            delay(100)
                            squashStretchX.animateTo(1.0f, spring(0.7f, Spring.StiffnessMedium))
                        }
                        launch {
                            squashStretchY.animateTo(0.92f, tween(400))
                            delay(100)
                            squashStretchY.animateTo(1.0f, spring(0.7f, Spring.StiffnessMedium))
                        }
                        launch {
                            headTiltAngle.animateTo(-6f, tween(400))
                            delay(100)
                            headTiltAngle.animateTo(0f, spring(0.7f, Spring.StiffnessMedium))
                        }
                    }
                }
            }
            is DogInteractionState.Speaking -> {
                isWaggingFast = true
                launch {
                    repeat(3) {
                        headTiltAngle.animateTo(4f, tween(150))
                        headTiltAngle.animateTo(-4f, tween(150))
                    }
                    headTiltAngle.animateTo(0f, spring())
                    isWaggingFast = false
                }
            }
            is DogInteractionState.Happy -> {
                isWaggingFast = true
                isSmileEyes = true
                launch {
                    jumpOffsetY.animateTo(-14f, spring(0.55f, Spring.StiffnessMedium))
                    delay(300)
                    jumpOffsetY.animateTo(0f, spring())
                }
            }
            is DogInteractionState.Sleeping -> {
                isWaggingFast = false
                isSmileEyes = false
                launch { headTiltAngle.animateTo(-5f, tween(800)) }
                launch { earWiggleOffset.animateTo(-2f, tween(800)) }
                launch { idleZOffset.animateTo(-18f, tween(800)) }
                launch { idleZOpacity.animateTo(1f, tween(800)) }
            }
            is DogInteractionState.Drinking -> {
                isWaggingFast = true
                showWaterBurst = true
                launch {
                    jumpOffsetY.animateTo(-26f, spring(0.55f, Spring.StiffnessMedium))
                    delay(350)
                    jumpOffsetY.animateTo(0f, spring(0.6f, Spring.StiffnessMedium))
                }
                launch {
                    squashStretchX.animateTo(0.92f, spring(0.55f, Spring.StiffnessMedium))
                    squashStretchY.animateTo(1.10f, spring(0.55f, Spring.StiffnessMedium))
                    delay(350)
                    squashStretchX.animateTo(1.10f, spring(0.6f, Spring.StiffnessMedium))
                    squashStretchY.animateTo(0.90f, spring(0.6f, Spring.StiffnessMedium))
                    delay(350)
                    squashStretchX.animateTo(1.0f, spring())
                    squashStretchY.animateTo(1.0f, spring())
                    showWaterBurst = false
                    isWaggingFast = false
                }
            }
            is DogInteractionState.Celebration -> {
                isWaggingFast = true
                showWaterBurst = true
                launch {
                    jumpOffsetY.animateTo(-34f, spring(0.5f, Spring.StiffnessMedium))
                    delay(400)
                    jumpOffsetY.animateTo(0f, spring(0.6f, Spring.StiffnessMedium))
                }
                launch {
                    squashStretchX.animateTo(0.88f, spring(0.5f, Spring.StiffnessMedium))
                    squashStretchY.animateTo(1.14f, spring(0.5f, Spring.StiffnessMedium))
                    delay(400)
                    squashStretchX.animateTo(1.08f, spring(0.6f, Spring.StiffnessMedium))
                    squashStretchY.animateTo(0.92f, spring(0.6f, Spring.StiffnessMedium))
                    delay(400)
                    squashStretchX.animateTo(1.0f, spring())
                    squashStretchY.animateTo(1.0f, spring())
                    isWaggingFast = false
                    showWaterBurst = false
                }
            }
        }
    }

    // Ambient tail wagging
    val transition = rememberInfiniteTransition(label = "dog_vector_art")
    val tailDurationMillis = if (isWaggingFast) {
        (ios.tailSpeed * 1000f * 0.45f).toInt().coerceAtLeast(140)
    } else {
        (ios.tailSpeed * 1000f).toInt()
    }
    val tailProgress by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(
                durationMillis = tailDurationMillis,
                easing = EaseInOutIOS
            ),
            repeatMode = RepeatMode.Reverse
        ),
        label = "tailAngle"
    )

    // Gentle breathing animation (slower when sleeping)
    val breatheDuration = if (isSleepingState) 2400 else 1600
    val breatheProgress by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = breatheDuration, easing = EaseInOutIOS),
            repeatMode = RepeatMode.Reverse
        ),
        label = "breatheOffset"
    )

    // Periodic natural blinking
    var blink by remember { mutableStateOf(false) }
    LaunchedEffect(isAnimated) {
        blink = false
        if (!isAnimated) return@LaunchedEffect
        while (true) {
            delay(3800)
            blink = true
            delay(120)
            blink = false
        }
    }

    val tailMultiplier = if (isWaggingFast) 1.5f else 1.0f
    val tailAngle = if (isAnimated && !isSleepingState) tailProgress * ios.tailRange * tailMultiplier else 0f
    val breatheMaxDp = if (isSleepingState) 1.4f else 2.5f
    val breatheDp = if (isAnimated) breatheProgress * breatheMaxDp else 0f

    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(size)) {
            val s = this@Canvas.size.minDimension
            val bY = breatheDp.dp.toPx()

            // Role-specific optical visual weight and scale compensation (+11-15%)
            // Floppy ears hang down with lower vertical visual weight; Prick ears stand tall.
            val earScale = when (dog.earType) {
                DogEarType.FLOPPY -> 1.15f // +15% visual boost for floppy ears (e.g. Little White)
                DogEarType.SEMI_PRICK, DogEarType.ROUND -> 1.13f // +13% visual boost
                DogEarType.PRICK -> 1.11f // +11% visual boost for prick ears (e.g. Big Yellow, General Black-Back)
            }

            // Optical vertical centering:
            // Floppy ears have a lower center of gravity -> shift up slightly more (-0.032s)
            // Prick ears stand up high -> keep shift gentle (-0.016s) to balance top and bottom margins perfectly
            val opticalCenterOffsetY = when (dog.earType) {
                DogEarType.FLOPPY -> -s * 0.032f
                DogEarType.SEMI_PRICK, DogEarType.ROUND -> -s * 0.024f
                DogEarType.PRICK -> -s * 0.016f
            }
            val jumpOffsetPx = jumpOffsetY.value.dp.toPx()

            translate(left = 0f, top = opticalCenterOffsetY + jumpOffsetPx) {
                scale(scale = earScale, pivot = Offset(s * 0.5f, s * 0.5f)) {
                    drawGroundShadow(s)
                    drawGlow(ios, s)

                    // Tail
                    drawTail(primary, secondary, s, tailAngle)

                    // Body with squash/stretch and playful wiggle
                    val bodyPivot = Offset(s * 0.5f, s * 0.68f + bY)
                    scale(
                        scaleX = squashStretchX.value,
                        scaleY = squashStretchY.value,
                        pivot = bodyPivot
                    ) {
                        rotate(degrees = bodyWiggleAngle.value, pivot = bodyPivot) {
                            drawHindLegs(dog, primary, secondary, s, bY)
                            drawBody(dog, primary, secondary, s, bY)
                            drawCollarAndBell(collar, s, bY)
                        }
                    }

                    // Head with tilt rotation
                    val headPivot = Offset(s * 0.5f, s * 0.52f + bY * 0.6f)
                    rotate(degrees = headTiltAngle.value, pivot = headPivot) {
                        drawHead(
                            dog = dog,
                            mood = ios,
                            primary = primary,
                            secondary = secondary,
                            s = s,
                            bY = bY * 0.6f,
                            blink = blink || isHeadPetBlink,
                            isSmileEyes = isSmileEyes,
                            isSleeping = isSleepingState,
                            earWiggleOffset = earWiggleOffset.value,
                            interactionState = activeState
                        )
                    }

                    drawMoodOverlays(ios, s)

                    // Puppet Interactive Overlays
                    drawPuppetOverlays(
                        s = s,
                        showFloatingHeart = showFloatingHeart,
                        heartOffsetY = heartOffsetY.value.dp.toPx(),
                        heartOpacity = heartOpacity.value,
                        showWaterBurst = showWaterBurst,
                        isSleeping = isSleepingState,
                        idleZOffset = idleZOffset.value.dp.toPx(),
                        idleZOpacity = idleZOpacity.value,
                        showGreetingAlert = activeState is DogInteractionState.Greeting
                    )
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

private fun getEarAngle(
    isLeft: Boolean,
    mood: IOSMood,
    interactionState: DogInteractionState,
    earWiggleOffset: Float
): Float {
    if (interactionState is DogInteractionState.Sleeping) {
        return if (isLeft) -30f else 30f // Droopy resting ears
    }
    if (interactionState is DogInteractionState.Greeting) {
        return if (isLeft) -2f else 2f   // Perked up alert ears
    }
    if (interactionState is DogInteractionState.Petting) {
        when (interactionState.type) {
            is PettingType.Ears -> return if (isLeft) -36f + earWiggleOffset else 36f - earWiggleOffset
            is PettingType.BellyRoll -> return if (isLeft) -22f else 22f
            else -> Unit
        }
    }
    return when (mood) {
        IOSMood.VERY_THIRSTY -> if (isLeft) -35f else 35f
        IOSMood.WAKING_UP -> if (isLeft) -20f else 20f
        IOSMood.ENERGIZING, IOSMood.CHEERFUL -> if (isLeft) -10f else 10f
        IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> if (isLeft) -5f else 5f
    }
}

/** iOS `.easeInOut` = cubic-bezier(0.42, 0, 0.58, 1). */
private val EaseInOutIOS = CubicBezierEasing(0.42f, 0f, 0.58f, 1f)

// ---------------------------------------------------------------------------
// Layers
// ---------------------------------------------------------------------------

/** Ground contact shadow so the dog is grounded on the path/grass rather than floating. */
private fun DrawScope.drawGroundShadow(s: Float) {
    val groundY = s * 0.915f
    // Soft outer ambient shadow
    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(Color.Black.copy(alpha = 0.14f), Color.Transparent),
            center = Offset(s * 0.50f, groundY),
            radius = s * 0.33f
        ),
        topLeft = Offset(s * 0.50f - s * 0.33f, groundY - s * 0.055f),
        size = Size(s * 0.66f, s * 0.11f)
    )
    // Dense contact shadow directly beneath paws and bottom
    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(Color.Black.copy(alpha = 0.20f), Color.Transparent),
            center = Offset(s * 0.50f, groundY),
            radius = s * 0.22f
        ),
        topLeft = Offset(s * 0.50f - s * 0.22f, groundY - s * 0.028f),
        size = Size(s * 0.44f, s * 0.056f)
    )
}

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
 * `.bottomLeading`.
 */
private fun DrawScope.drawTail(
    primary: Color,
    secondary: Color,
    s: Float,
    tailAngle: Float
) {
    val pivot = Offset(s * 0.28f, s * 1.12f)
    rotate(degrees = tailAngle, pivot = pivot) {
        val path = Path().apply {
            moveTo(s * 0.28f, s * 0.24f)
            quadraticTo(s * 0.42f, s * 0.18f, s * 0.46f, s * 0.04f)
            quadraticTo(s * 0.40f, s * 0.12f, s * 0.32f, s * 0.26f)
            close()
        }
        drawPath(
            path = path,
            brush = Brush.linearGradient(
                colors = listOf(primary.lighten(0.08f), secondary),
                start = Offset(0f, s),
                end = Offset(s, 0f)
            )
        )
    }
}

/** Chubby sitting hind legs curving into body silhouette. */
private fun DrawScope.drawHindLegs(
    dog: Dog,
    primary: Color,
    secondary: Color,
    s: Float,
    bY: Float
) {
    val thighRx = s * 0.13f
    val thighRy = s * 0.13f
    val thighCy = s * 0.74f + bY

    // Left hind thigh
    val leftThighCx = s * 0.32f
    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(primary, primary.darken(0.12f)),
            center = Offset(leftThighCx, thighCy),
            radius = thighRx * 1.5f
        ),
        topLeft = Offset(leftThighCx - thighRx, thighCy - thighRy),
        size = Size(thighRx * 2f, thighRy * 2f)
    )

    // Right hind thigh
    val rightThighCx = s * 0.68f
    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(primary, primary.darken(0.12f)),
            center = Offset(rightThighCx, thighCy),
            radius = thighRx * 1.5f
        ),
        topLeft = Offset(rightThighCx - thighRx, thighCy - thighRy),
        size = Size(thighRx * 2f, thighRy * 2f)
    )
}

/** 3D Torso with directional lighting, chest fluff, and 3D front paws. */
private fun DrawScope.drawBody(
    dog: Dog,
    primary: Color,
    secondary: Color,
    s: Float,
    bY: Float
) {
    val torsoCx = s * 0.50f
    val torsoCy = s * 0.68f + bY
    val torsoRx = s * 0.26f
    val torsoRy = s * 0.22f

    // Main torso with top-left key sunlight gradient
    drawOval(
        brush = Brush.linearGradient(
            colors = listOf(
                primary.lighten(0.12f),
                primary,
                primary.darken(0.14f)
            ),
            start = Offset(torsoCx - torsoRx * 0.8f, torsoCy - torsoRy * 0.8f),
            end = Offset(torsoCx + torsoRx * 0.6f, torsoCy + torsoRy)
        ),
        topLeft = Offset(torsoCx - torsoRx, torsoCy - torsoRy),
        size = Size(torsoRx * 2f, torsoRy * 2f)
    )

    // Underbelly / chest patch
    val hasChestPatch = dog.coatColor == DogCoatColor.YELLOW_WHITE ||
        dog.coatColor == DogCoatColor.SPOTTED ||
        dog.coatColor == DogCoatColor.BLACK_BACK ||
        dog.coatColor == DogCoatColor.CREAM ||
        dog.coatColor == DogCoatColor.WHITE

    if (hasChestPatch) {
        val chestColor = if (dog.coatColor == DogCoatColor.WHITE) {
            Color.White.copy(alpha = 0.95f)
        } else {
            secondary
        }
        val cx = s * 0.50f
        val cy = s * 0.70f + bY
        val rx = s * 0.16f
        val ry = s * 0.15f

        // Soft chest patch with subtle radial softness
        drawOval(
            brush = Brush.radialGradient(
                colors = listOf(chestColor, chestColor.copy(alpha = 0.90f)),
                center = Offset(cx, cy - ry * 0.3f),
                radius = rx * 1.3f
            ),
            topLeft = Offset(cx - rx, cy - ry),
            size = Size(rx * 2f, ry * 2f)
        )

        // Cute chest fluff scalloped tip
        val fluffPath = Path().apply {
            moveTo(cx - rx * 0.45f, cy + ry * 0.4f)
            quadraticTo(cx, cy + ry * 0.85f, cx + rx * 0.45f, cy + ry * 0.4f)
            close()
        }
        drawPath(fluffPath, chestColor)
    }

    // Front paws: two rounded capsules with 3D gradient, toe separators & cute paw-pad highlights
    val pawColor = if (dog.coatColor == DogCoatColor.YELLOW_WHITE) secondary else primary
    val pawW = s * 0.115f
    val pawH = s * 0.165f
    val pawTop = s * 0.84f + bY - pawH / 2f
    val pawCorner = CornerRadius(s * 0.045f)

    listOf(s * 0.375f, s * 0.625f).forEach { pawCx ->
        // Paw contact shadow
        drawOval(
            color = Color.Black.copy(alpha = 0.16f),
            topLeft = Offset(pawCx - pawW * 0.45f, pawTop + pawH - s * 0.015f),
            size = Size(pawW * 0.9f, s * 0.03f)
        )

        // Paw body ambient occlusion rim
        drawRoundRect(
            color = Color.Black.copy(alpha = 0.07f),
            topLeft = Offset(pawCx - pawW / 2f - 1.dp.toPx(), pawTop - 1.dp.toPx()),
            size = Size(pawW + 2.dp.toPx(), pawH + 2.dp.toPx()),
            cornerRadius = CornerRadius(s * 0.048f)
        )

        // Paw body with 3D top-down gradient
        drawRoundRect(
            brush = Brush.verticalGradient(
                colors = listOf(pawColor.lighten(0.10f), pawColor, pawColor.darken(0.08f)),
                startY = pawTop,
                endY = pawTop + pawH
            ),
            topLeft = Offset(pawCx - pawW / 2f, pawTop),
            size = Size(pawW, pawH),
            cornerRadius = pawCorner
        )

        // Toe separators
        val toeY1 = pawTop + pawH * 0.65f
        val toeY2 = pawTop + pawH * 0.92f
        listOf(pawCx - s * 0.020f, pawCx + s * 0.020f).forEach { tx ->
            drawLine(
                color = Color.Black.copy(alpha = 0.14f),
                start = Offset(tx, toeY1),
                end = Offset(tx, toeY2),
                strokeWidth = 1.2.dp.toPx(),
                cap = StrokeCap.Round
            )
        }

        // Cute soft pink paw-pad glow near bottom
        drawOval(
            brush = Brush.radialGradient(
                colors = listOf(Color(0xFFFFB2BF).copy(alpha = 0.38f), Color.Transparent),
                center = Offset(pawCx, pawTop + pawH * 0.82f),
                radius = pawW * 0.35f
            ),
            topLeft = Offset(pawCx - pawW * 0.35f, pawTop + pawH * 0.70f),
            size = Size(pawW * 0.7f, pawH * 0.22f)
        )
    }
}

/** 3D Collar & Gold Bell: sits across the neck over the chin/torso seam. */
private fun DrawScope.drawCollarAndBell(
    collar: Color,
    s: Float,
    bY: Float
) {
    val collarH = s * 0.058f
    val collarW = s * 0.34f
    val collarTop = s * 0.565f + bY - collarH / 2f
    val collarLeft = s * 0.50f - collarW / 2f
    val collarCorner = CornerRadius(collarH / 2f)

    // Collar drop shadow onto torso
    drawRoundRect(
        color = Color.Black.copy(alpha = 0.18f),
        topLeft = Offset(collarLeft, collarTop + s * 0.005f),
        size = Size(collarW, collarH),
        cornerRadius = collarCorner
    )

    // Collar body with vertical gradient
    drawRoundRect(
        brush = Brush.verticalGradient(
            colors = listOf(collar.lighten(0.18f), collar, collar.darken(0.15f)),
            startY = collarTop,
            endY = collarTop + collarH
        ),
        topLeft = Offset(collarLeft, collarTop),
        size = Size(collarW, collarH),
        cornerRadius = collarCorner
    )

    // Collar top highlight line
    drawLine(
        color = Color.White.copy(alpha = 0.38f),
        start = Offset(collarLeft + collarH * 0.4f, collarTop + 1.dp.toPx()),
        end = Offset(collarLeft + collarW - collarH * 0.4f, collarTop + 1.dp.toPx()),
        strokeWidth = 1.2.dp.toPx(),
        cap = StrokeCap.Round
    )

    // 3D Golden Bell: radial spherical gold gradient, groove slit, hole and glint
    val bellC = Offset(s * 0.50f, s * 0.605f + bY)
    val bellR = s * 0.046f

    // Bell drop shadow
    drawCircle(
        color = Color.Black.copy(alpha = 0.24f),
        radius = bellR * 1.05f,
        center = Offset(bellC.x, bellC.y + s * 0.005f)
    )

    // Bell metallic gold sphere
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(
                Color(0xFFFFF9DB),
                Color(0xFFFFD54F),
                Color(0xFFF59E0B),
                Color(0xFFB45309)
            ),
            center = Offset(bellC.x - bellR * 0.30f, bellC.y - bellR * 0.30f),
            radius = bellR * 1.25f
        ),
        radius = bellR,
        center = bellC
    )

    // Bell middle horizontal groove line
    drawLine(
        color = Color(0xFF92400E).copy(alpha = 0.75f),
        start = Offset(bellC.x - bellR * 0.85f, bellC.y + bellR * 0.08f),
        end = Offset(bellC.x + bellR * 0.85f, bellC.y + bellR * 0.08f),
        strokeWidth = 1.2.dp.toPx(),
        cap = StrokeCap.Round
    )

    // Bell center slit hole
    drawCircle(
        color = Color(0xFF451A03),
        radius = s * 0.007f,
        center = Offset(bellC.x, bellC.y + bellR * 0.40f)
    )

    // Bell specular sparkle point
    drawCircle(
        color = Color.White,
        radius = s * 0.006f,
        center = Offset(bellC.x - bellR * 0.36f, bellC.y - bellR * 0.36f)
    )
}

/** iOS `dogHeadView` with 3D spherical gradient, plump snout, moist nose & Pixar eyes. */
private fun DrawScope.drawHead(
    dog: Dog,
    mood: IOSMood,
    primary: Color,
    secondary: Color,
    s: Float,
    bY: Float,
    blink: Boolean,
    isSmileEyes: Boolean,
    isSleeping: Boolean,
    earWiggleOffset: Float,
    interactionState: DogInteractionState
) {
    drawEars(dog.earType, mood, primary, s, bY, earWiggleOffset, interactionState)

    // Head base
    val headCx = s * 0.50f
    val headCy = s * 0.42f + bY
    val headRx = s * 0.24f
    val headRy = s * 0.22f

    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(
                primary.lighten(0.14f),
                primary,
                primary.darken(0.12f)
            ),
            center = Offset(headCx - headRx * 0.32f, headCy - headRy * 0.35f),
            radius = headRx * 1.35f
        ),
        topLeft = Offset(headCx - headRx, headCy - headRy),
        size = Size(headRx * 2f, headRy * 2f)
    )

    // Spotted head patch
    if (dog.coatColor == DogCoatColor.SPOTTED) {
        val cx = s * 0.40f
        val cy = s * 0.36f + bY
        drawOval(
            color = secondary,
            topLeft = Offset(cx - s * 0.08f, cy - s * 0.07f),
            size = Size(s * 0.16f, s * 0.14f)
        )
    }

    // Plump 3D Snout
    val snoutColor = when (dog.coatColor) {
        DogCoatColor.YELLOW_WHITE, DogCoatColor.CREAM -> secondary
        DogCoatColor.WHITE -> Color.White
        else -> Color.White.copy(alpha = 0.88f)
    }
    val snoutCx = s * 0.50f
    val snoutCy = s * 0.46f + bY
    val snoutRx = s * 0.125f
    val snoutRy = s * 0.095f

    // Snout soft drop shadow
    drawOval(
        color = Color.Black.copy(alpha = 0.10f),
        topLeft = Offset(snoutCx - snoutRx * 0.95f, snoutCy - snoutRy + s * 0.018f),
        size = Size(snoutRx * 1.9f, snoutRy * 2f)
    )

    // Snout volume
    drawOval(
        brush = Brush.radialGradient(
            colors = listOf(
                snoutColor.lighten(0.10f),
                snoutColor,
                snoutColor.darken(0.06f)
            ),
            center = Offset(snoutCx, snoutCy - snoutRy * 0.3f),
            radius = snoutRx * 1.25f
        ),
        topLeft = Offset(snoutCx - snoutRx, snoutCy - snoutRy),
        size = Size(snoutRx * 2f, snoutRy * 2f)
    )

    // Vertical philtrum groove line from bottom of nose to mouth
    drawLine(
        color = Color.Black.copy(alpha = 0.22f),
        start = Offset(snoutCx, s * 0.462f + bY),
        end = Offset(snoutCx, s * 0.485f + bY),
        strokeWidth = 1.3.dp.toPx(),
        cap = StrokeCap.Round
    )

    // Moist 3D Black Nose: rounded triangle with shiny highlight
    val noseTopY = s * 0.432f + bY
    val noseTipY = s * 0.465f + bY
    val noseHalfW = s * 0.042f
    val nosePath = Path().apply {
        moveTo(snoutCx - noseHalfW, noseTopY)
        quadraticTo(snoutCx, noseTopY - s * 0.005f, snoutCx + noseHalfW, noseTopY)
        quadraticTo(snoutCx + noseHalfW * 0.6f, noseTopY + s * 0.020f, snoutCx, noseTipY)
        quadraticTo(snoutCx - noseHalfW * 0.6f, noseTopY + s * 0.020f, snoutCx - noseHalfW, noseTopY)
        close()
    }
    // Nose shadow
    drawPath(
        path = nosePath,
        color = Color.Black.copy(alpha = 0.18f)
    )
    // Nose body
    drawPath(
        path = nosePath,
        color = Color(0xFF221C1C)
    )
    // Moist specular highlight
    drawOval(
        color = Color.White.copy(alpha = 0.90f),
        topLeft = Offset(snoutCx - s * 0.025f, noseTopY + s * 0.003f),
        size = Size(s * 0.020f, s * 0.009f)
    )
    // Secondary micro glint
    drawCircle(
        color = Color.White.copy(alpha = 0.55f),
        radius = s * 0.0035f,
        center = Offset(snoutCx + s * 0.015f, noseTopY + s * 0.007f)
    )

    drawMouth(mood, s, bY)

    // Soft Radial Blush
    if (mood == IOSMood.CHEERFUL || mood == IOSMood.EXCITED || mood == IOSMood.FULLY_HYDRATED) {
        val blushCy = s * 0.455f + bY
        val blushR = s * 0.055f
        listOf(s * 0.29f, s * 0.71f).forEach { blushCx ->
            drawCircle(
                brush = Brush.radialGradient(
                    colors = listOf(
                        Color(0xFFFF7A93).copy(alpha = 0.38f),
                        Color(0xFFFF7A93).copy(alpha = 0.18f),
                        Color.Transparent
                    ),
                    center = Offset(blushCx, blushCy),
                    radius = blushR
                ),
                radius = blushR,
                center = Offset(blushCx, blushCy)
            )
        }
    }

    drawEyes(mood, s, bY, blink, isSmileEyes, isSleeping)
}

/** iOS `earsView` + `EarShape` with inner ear pink depth & subtle shadow. */
private fun DrawScope.drawEars(
    earType: DogEarType,
    mood: IOSMood,
    primary: Color,
    s: Float,
    bY: Float,
    earWiggleOffset: Float,
    interactionState: DogInteractionState
) {
    val earW = s * 0.14f
    val earH = s * 0.20f
    val earCy = s * 0.30f + bY + earWiggleOffset.dp.toPx()
    listOf(true to s * 0.32f, false to s * 0.68f).forEach { (isLeft, cx) ->
        val angle = getEarAngle(isLeft, mood, interactionState, earWiggleOffset)
        rotate(degrees = angle, pivot = Offset(cx, earCy)) {
            // Subtle ear drop shadow
            val shadowPath = earPath(earType, cx + if (isLeft) -s * 0.005f else s * 0.005f, earCy + s * 0.006f, earW, earH, 1.02f)
            drawPath(shadowPath, Color.Black.copy(alpha = 0.12f))

            // Outer ear with gradient
            val outer = earPath(earType, cx, earCy, earW, earH, 1f)
            drawPath(
                path = outer,
                brush = Brush.verticalGradient(
                    colors = listOf(primary.lighten(0.12f), primary, primary.darken(0.10f)),
                    startY = earCy - earH * 0.5f,
                    endY = earCy + earH * 0.5f
                )
            )

            // Inner ear layer
            val inner = earPath(earType, cx, earCy, earW, earH, 0.62f)
            drawPath(inner, Color(0xFFFFB2BF).copy(alpha = 0.30f))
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

/** Pixar-grade sparkling eyes with dual catchlights, warm amber iris glow, smile eyes, and sleepy lines. */
private fun DrawScope.drawEyes(
    mood: IOSMood,
    s: Float,
    bY: Float,
    blink: Boolean,
    isSmileEyes: Boolean,
    isSleeping: Boolean
) {
    val eyeD = when {
        blink || isSmileEyes || isSleeping -> s * 0.075f
        mood == IOSMood.VERY_THIRSTY -> s * 0.065f
        mood == IOSMood.WAKING_UP || mood == IOSMood.ENERGIZING -> s * 0.072f
        else -> s * 0.084f
    }
    val spacing = s * 0.20f
    val leftCx = s * 0.5f - (eyeD + spacing) / 2f + eyeD / 2f
    val rightCx = s * 0.5f + (eyeD + spacing) / 2f - eyeD / 2f
    val cy = s * 0.38f + bY

    listOf(leftCx, rightCx).forEach { cx ->
        if (blink) {
            val blinkPath = Path().apply {
                moveTo(cx - s * 0.038f, cy)
                quadraticTo(cx, cy + s * 0.022f, cx + s * 0.038f, cy)
            }
            drawPath(
                path = blinkPath,
                color = Color(0xFF1E1919),
                style = Stroke(width = 2.4.dp.toPx(), cap = StrokeCap.Round)
            )
            return@forEach
        }

        if (isSmileEyes) {
            val smilePath = Path().apply {
                moveTo(cx - s * 0.038f, cy + s * 0.010f)
                quadraticTo(cx, cy - s * 0.015f, cx + s * 0.038f, cy + s * 0.010f)
            }
            drawPath(
                path = smilePath,
                color = Color(0xFF1E1919),
                style = Stroke(width = 2.4.dp.toPx(), cap = StrokeCap.Round)
            )
            return@forEach
        }

        if (isSleeping) {
            val sleepPath = Path().apply {
                moveTo(cx - s * 0.035f, cy + s * 0.005f)
                lineTo(cx + s * 0.035f, cy + s * 0.005f)
            }
            drawPath(
                path = sleepPath,
                color = Color(0xFF1E1919).copy(alpha = 0.8f),
                style = Stroke(width = 2.4.dp.toPx(), cap = StrokeCap.Round)
            )
            return@forEach
        }

        when (mood) {
            IOSMood.VERY_THIRSTY -> {
                drawOval(
                    color = Color(0xFF1B1818),
                    topLeft = Offset(cx - eyeD * 0.48f, cy - eyeD * 0.42f),
                    size = Size(eyeD * 0.96f, eyeD * 0.84f)
                )
                drawCircle(
                    color = Color.White.copy(alpha = 0.90f),
                    radius = eyeD * 0.22f,
                    center = Offset(cx - eyeD * 0.16f, cy - eyeD * 0.16f)
                )
                drawCircle(
                    color = AppTheme.waterBlue.copy(alpha = 0.50f),
                    radius = eyeD * 0.12f,
                    center = Offset(cx + eyeD * 0.18f, cy + eyeD * 0.18f)
                )
            }
            IOSMood.WAKING_UP, IOSMood.ENERGIZING -> {
                val r = eyeD / 2f
                drawCircle(color = Color(0xFF181515), radius = r, center = Offset(cx, cy))
                drawCircle(
                    color = Color(0xFF5D4037).copy(alpha = 0.45f),
                    radius = r * 0.85f,
                    center = Offset(cx, cy + r * 0.15f)
                )
                drawCircle(color = Color(0xFF181515), radius = r * 0.70f, center = Offset(cx, cy))
                drawCircle(
                    color = Color.White,
                    radius = r * 0.38f,
                    center = Offset(cx - r * 0.32f, cy - r * 0.32f)
                )
            }
            IOSMood.CHEERFUL, IOSMood.EXCITED, IOSMood.FULLY_HYDRATED -> {
                val r = eyeD / 2f
                drawCircle(color = Color(0xFF161313), radius = r, center = Offset(cx, cy))
                drawOval(
                    color = Color(0xFF6D4C41).copy(alpha = 0.55f),
                    topLeft = Offset(cx - r * 0.70f, cy + r * 0.10f),
                    size = Size(r * 1.4f, r * 0.75f)
                )
                drawCircle(
                    color = Color(0xFF120F0F),
                    radius = r * 0.68f,
                    center = Offset(cx, cy)
                )
                drawCircle(
                    color = Color.White,
                    radius = r * 0.36f,
                    center = Offset(cx - r * 0.32f, cy - r * 0.32f)
                )
                drawCircle(
                    color = Color.White.copy(alpha = 0.88f),
                    radius = r * 0.16f,
                    center = Offset(cx + r * 0.36f, cy + r * 0.32f)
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
            val d = s * 0.09f
            drawArc(
                color = Color(0xFF661A1A),
                startAngle = 0f,
                sweepAngle = 180f,
                useCenter = true,
                topLeft = Offset(s * 0.50f - d / 2f, s * 0.49f + dy - d / 2f),
                size = Size(d, d)
            )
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

/** Puppet Overlays: Floating heart, Water burst, Sleepy Zzz, Greeting alert */
private fun DrawScope.drawPuppetOverlays(
    s: Float,
    showFloatingHeart: Boolean,
    heartOffsetY: Float,
    heartOpacity: Float,
    showWaterBurst: Boolean,
    isSleeping: Boolean,
    idleZOffset: Float,
    idleZOpacity: Float,
    showGreetingAlert: Boolean
) {
    if (showFloatingHeart && heartOpacity > 0.01f) {
        val heartCenter = Offset(s * 0.70f, s * 0.22f + heartOffsetY)
        drawHeart(
            center = heartCenter,
            box = s * 0.15f,
            color = Color(0xFFFF4081).copy(alpha = heartOpacity.coerceIn(0f, 1f))
        )
    }

    if (showWaterBurst) {
        drawDrop(
            center = Offset(s * 0.34f, s * 0.22f),
            box = s * 0.13f,
            color = AppTheme.waterBlue
        )
        drawSparkle(
            center = Offset(s * 0.66f, s * 0.22f),
            radius = s * 0.065f,
            color = AppTheme.riceGold
        )
    }

    if (isSleeping && idleZOpacity > 0.01f) {
        drawZzz(
            center = Offset(s * 0.74f, s * 0.22f + idleZOffset),
            scale = s / 120.dp.toPx(),
            alpha = idleZOpacity
        )
    }

    if (showGreetingAlert) {
        drawGreetingAlert(
            center = Offset(s * 0.74f, s * 0.18f),
            size = s * 0.18f
        )
    }
}

private fun DrawScope.drawZzz(center: Offset, scale: Float, alpha: Float) {
    if (alpha <= 0.01f) return
    val color = AppTheme.waterBlue.copy(alpha = 0.85f * alpha.coerceIn(0f, 1f))
    drawZLetter(center = Offset(center.x - 12.dp.toPx() * scale, center.y + 6.dp.toPx() * scale), size = 10.dp.toPx() * scale, stroke = 2.dp.toPx() * scale, color = color)
    drawZLetter(center = Offset(center.x, center.y), size = 15.dp.toPx() * scale, stroke = 2.5.dp.toPx() * scale, color = color)
    drawZLetter(center = Offset(center.x + 14.dp.toPx() * scale, center.y - 8.dp.toPx() * scale), size = 20.dp.toPx() * scale, stroke = 3.dp.toPx() * scale, color = color)
}

private fun DrawScope.drawZLetter(center: Offset, size: Float, stroke: Float, color: Color) {
    val half = size / 2f
    val path = Path().apply {
        moveTo(center.x - half, center.y - half)
        lineTo(center.x + half, center.y - half)
        lineTo(center.x - half, center.y + half)
        lineTo(center.x + half, center.y + half)
    }
    drawPath(path, color = color, style = Stroke(width = stroke, cap = StrokeCap.Round, join = StrokeJoin.Round))
}

private fun DrawScope.drawGreetingAlert(center: Offset, size: Float) {
    drawCircle(
        color = AppTheme.waterBlue,
        radius = size / 2f,
        center = center
    )
    drawDrop(
        center = center,
        box = size * 0.55f,
        color = Color.White
    )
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

private fun Color.lighten(factor: Float): Color {
    return Color(
        red = (red + (1f - red) * factor).coerceIn(0f, 1f),
        green = (green + (1f - green) * factor).coerceIn(0f, 1f),
        blue = (blue + (1f - blue) * factor).coerceIn(0f, 1f),
        alpha = alpha
    )
}

private fun Color.darken(factor: Float): Color {
    return Color(
        red = (red * (1f - factor)).coerceIn(0f, 1f),
        green = (green * (1f - factor)).coerceIn(0f, 1f),
        blue = (blue * (1f - factor)).coerceIn(0f, 1f),
        alpha = alpha
    )
}
