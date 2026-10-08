package com.andy.fielddogwater.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.ui.theme.AppTheme

@Composable
fun AppButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    height: Dp = 52.dp,
    cornerRadius: Dp = AppTheme.buttonRadius,
    gradient: Brush = AppTheme.paddyGradient,
    textColor: Color = Color.White
) {
    val shape = RoundedCornerShape(cornerRadius)
    val actualModifier = if (enabled) {
        modifier
            .defaultMinSize(minHeight = 48.dp)
            .height(height)
            .shadow(
                elevation = 4.dp,
                shape = shape,
                ambientColor = AppTheme.paddyGreen.copy(alpha = 0.3f),
                spotColor = AppTheme.paddyGreen.copy(alpha = 0.3f)
            )
            .clip(shape)
            .background(gradient)
            .clickable(onClick = onClick)
    } else {
        modifier
            .defaultMinSize(minHeight = 48.dp)
            .height(height)
            .clip(shape)
            .background(MaterialTheme.colorScheme.surfaceVariant)
    }

    Box(
        modifier = actualModifier.padding(horizontal = 20.dp),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.Bold,
            color = if (enabled) textColor else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
        )
    }
}
