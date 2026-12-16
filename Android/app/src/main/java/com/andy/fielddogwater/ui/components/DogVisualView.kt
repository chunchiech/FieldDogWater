package com.andy.fielddogwater.ui.components

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogInteractionState
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogPuppetState
import com.andy.fielddogwater.domain.model.is3DCollectible
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import com.andy.fielddogwater.ui.theme.AppTheme

@Composable
fun DogVisualView(
    dog: Dog,
    modifier: Modifier = Modifier,
    mood: DogMood = DogMood.CHEERFUL,
    size: Dp = 120.dp,
    isAnimated: Boolean = true,
    puppetState: DogPuppetState = DogPuppetState.NORMAL,
    interactionState: DogInteractionState? = null
) {
    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center
    ) {
        val context = androidx.compose.ui.platform.LocalContext.current
        val canLoad3D = androidx.compose.runtime.remember {
            try {
                context.resources.openRawResource(R.drawable.corgi_miniature_dollhouse).close()
                true
            } catch (_: Throwable) {
                false
            }
        }
        if (dog.is3DCollectible && canLoad3D) {
            val shape = RoundedCornerShape(size * 0.18f)
            Image(
                painter = painterResource(id = R.drawable.corgi_miniature_dollhouse),
                contentDescription = stringResource(CatalogStrings.dogNameRes(dog.id)),
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .size(size)
                    .shadow(
                        elevation = 4.dp,
                        shape = shape,
                        ambientColor = Color.Black.copy(alpha = 0.12f),
                        spotColor = Color.Black.copy(alpha = 0.12f)
                    )
                    .clip(shape)
            )
        } else {
            DogVectorArtView(
                dog = dog,
                mood = mood,
                size = size,
                isAnimated = isAnimated,
                puppetState = puppetState,
                interactionState = interactionState
            )
        }
    }
}

/**
 * Standardized circular container for dog thumbnails across screens (DogsScreen, StatisticsScreen, etc.).
 * Provides uniform pastoral radial gradient background, circle clipping, and balanced whitespace.
 */
@Composable
fun DogThumbnailStage(
    dog: Dog,
    modifier: Modifier = Modifier,
    stageSize: Dp = 88.dp,
    dogSize: Dp = stageSize * 0.88f,
    mood: DogMood = DogMood.CHEERFUL,
    isAnimated: Boolean = false,
    content: (@Composable BoxScope.() -> Unit)? = null
) {
    Box(
        modifier = modifier
            .size(stageSize)
            .clip(CircleShape)
            .background(
                Brush.radialGradient(
                    colors = listOf(
                        AppTheme.dogYellow.copy(alpha = 0.20f),
                        MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.40f)
                    )
                )
            ),
        contentAlignment = Alignment.Center
    ) {
        DogVisualView(
            dog = dog,
            mood = mood,
            size = dogSize,
            isAnimated = isAnimated
        )
        content?.invoke(this)
    }
}
