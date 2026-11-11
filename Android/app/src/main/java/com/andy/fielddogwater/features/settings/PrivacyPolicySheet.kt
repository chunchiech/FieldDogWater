package com.andy.fielddogwater.features.settings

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Security
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material.icons.filled.Storage
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ui.theme.AppTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PrivacyPolicySheet(
    onDismiss: () -> Unit
) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = MaterialTheme.colorScheme.surface
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Header
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Security,
                            contentDescription = null,
                            tint = AppTheme.paddyGreen,
                            modifier = Modifier.size(24.dp)
                        )
                        Text(
                            text = stringResource(R.string.privacy_policy_title),
                            style = MaterialTheme.typography.titleLarge,
                            fontWeight = FontWeight.Black,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    }
                    Text(
                        text = stringResource(R.string.privacy_policy_last_updated),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }

                Button(
                    onClick = onDismiss,
                    colors = ButtonDefaults.buttonColors(containerColor = AppTheme.paddyGreen),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text(text = stringResource(R.string.common_close), color = Color.White)
                }
            }

            // Card 1: Overview
            PrivacyPolicyCard(
                icon = Icons.Default.Security,
                iconTint = AppTheme.paddyGreen,
                title = stringResource(R.string.privacy_section_overview_title),
                body = stringResource(R.string.privacy_section_overview_body)
            )

            // Card 2: Local Storage
            PrivacyPolicyCard(
                icon = Icons.Default.Storage,
                iconTint = AppTheme.waterBlue,
                title = stringResource(R.string.privacy_section_storage_title),
                body = stringResource(R.string.privacy_section_storage_body)
            )

            // Card 3: Notifications
            PrivacyPolicyCard(
                icon = Icons.Default.Notifications,
                iconTint = AppTheme.riceGold,
                title = stringResource(R.string.privacy_section_notifications_title),
                body = stringResource(R.string.privacy_section_notifications_body)
            )

            // Card 4: Store / Purchases
            PrivacyPolicyCard(
                icon = Icons.Default.ShoppingBag,
                iconTint = Color(0xFFE67E22),
                title = stringResource(R.string.privacy_section_storekit_title),
                body = stringResource(R.string.privacy_section_storekit_body)
            )

            // Card 5: Zero Tracking
            PrivacyPolicyCard(
                icon = Icons.Default.Lock,
                iconTint = AppTheme.paddyGreen,
                title = stringResource(R.string.privacy_section_tracking_title),
                body = stringResource(R.string.privacy_section_tracking_body)
            )

            // Card 6: Data Deletion
            PrivacyPolicyCard(
                icon = Icons.Default.Delete,
                iconTint = Color(0xFFE74C3C),
                title = stringResource(R.string.privacy_section_deletion_title),
                body = stringResource(R.string.privacy_section_deletion_body)
            )

            // Card 7: Contact
            PrivacyPolicyCard(
                icon = Icons.Default.Email,
                iconTint = AppTheme.waterBlue,
                title = stringResource(R.string.privacy_section_contact_title),
                body = stringResource(R.string.privacy_section_contact_body)
            )

            Spacer(modifier = Modifier.height(24.dp))
        }
    }
}

@Composable
private fun PrivacyPolicyCard(
    icon: ImageVector,
    iconTint: Color,
    title: String,
    body: String
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f))
            .padding(16.dp)
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = iconTint,
                    modifier = Modifier.size(20.dp)
                )
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )
            }
            Text(
                text = body,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                lineHeight = 22.sp
            )
        }
    }
}
