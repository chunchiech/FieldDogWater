package com.andy.fielddogwater.features.dogs

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.i18n.CatalogStrings

@Composable
fun EncounterAdoptDialog(
    dog: Dog,
    onAdopt: () -> Unit,
    onDismiss: () -> Unit
) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(54.dp)
                        .clip(CircleShape),
                    contentAlignment = Alignment.Center
                ) {
                    DogVisualView(
                        dog = dog,
                        mood = DogMood.EXCITED,
                        size = 54.dp,
                        isAnimated = false
                    )
                }

                Column {
                    Text(
                        text = stringResource(R.string.dog_encounter_title),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.primary
                    )
                    Text(
                        text = stringResource(CatalogStrings.dogNameRes(dog.id)), // localized via CatalogStrings
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold
                    )
                }
            }
        },
        text = {
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = stringResource(R.string.dog_encounter_message),
                    style = MaterialTheme.typography.bodyMedium
                )
                Text(
                    text = dog.description, // localized via CatalogStrings
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = stringResource(R.string.dog_encounter_rarity_coat_format, stringResource(CatalogStrings.dogRarityTitleRes(dog.rarity)), stringResource(CatalogStrings.dogCoatTitleRes(dog.coatColor))), // localized via CatalogStrings
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.primary
                )
            }
        },
        confirmButton = {
            Button(
                onClick = onAdopt,
                shape = RoundedCornerShape(10.dp)
            ) {
                Text(stringResource(R.string.dog_adopt_now))
            }
        },
        dismissButton = {
            OutlinedButton(
                onClick = onDismiss,
                shape = RoundedCornerShape(10.dp)
            ) {
                Text(stringResource(R.string.dog_later))
            }
        }
    )
}
