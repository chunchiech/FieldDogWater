package com.andy.fielddogwater.features.premium

import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.content.Intent
import android.net.Uri
import android.util.Log
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.automirrored.filled.ShowChart
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Coffee
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.Pets
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.R
import com.andy.fielddogwater.billing.BILLING_LOG_TAG
import com.andy.fielddogwater.billing.BillingConnectionStatus
import com.andy.fielddogwater.billing.BillingProductIds
import com.andy.fielddogwater.billing.PurchaseFlowState
import com.andy.fielddogwater.ui.components.AppButton
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.theme.AppTheme

enum class SelectedPlan {
    LIFETIME,
    ANNUAL
}

/**
 * LocalContext is normally the Activity, but it can be wrapped (e.g. by a
 * ContextThemeWrapper). The previous `context as? Activity` silently produced null in
 * that case, and the purchase click was swallowed with no log and no feedback, so walk
 * the base-context chain instead.
 */
private fun Context.findActivity(): Activity? {
    var current: Context? = this
    while (current is ContextWrapper) {
        if (current is Activity) return current
        current = current.baseContext
    }
    return null
}

@Composable
fun PremiumScreen(
    viewModel: PremiumViewModel,
    onNavigateBack: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current
    val activity = remember(context) { context.findActivity() }
    val isPurchasing = state.purchaseFlowState is PurchaseFlowState.Purchasing

    var selectedPlan by remember { mutableStateOf(SelectedPlan.LIFETIME) }
    var showUnlockRulesDialog by remember { mutableStateOf(false) }
    // Set when the tap cannot start a Play purchase at all (no Activity resolved).
    var uiMessage by remember { mutableStateOf<String?>(null) }

    val selectedProductId = when (selectedPlan) {
        SelectedPlan.LIFETIME -> BillingProductIds.LIFETIME_PRODUCT_ID
        SelectedPlan.ANNUAL -> BillingProductIds.ANNUAL_PRODUCT_ID
    }
    val isSelectedProductLoaded = selectedProductId in state.loadedProductIds

    // [PAYWALL] opened — also pulls a fresh product catalog for this paywall visit.
    LaunchedEffect(Unit) {
        Log.d(BILLING_LOG_TAG, "[PAYWALL] opened (screen composed, activityResolved=${activity != null})")
        viewModel.onPaywallOpened()
    }

    // Purchase outcome feedback. Previously only Purchasing rendered, so every
    // Error/Pending result was invisible and a tap looked like it did nothing.
    val purchaseFlowState = state.purchaseFlowState
    val purchaseDialogMessage: String? = when {
        uiMessage != null -> uiMessage
        purchaseFlowState is PurchaseFlowState.Error -> purchaseFlowState.message
        purchaseFlowState is PurchaseFlowState.Pending -> stringResource(R.string.premium_purchase_pending)
        else -> null
    }
    if (purchaseDialogMessage != null) {
        val isError = uiMessage != null || purchaseFlowState is PurchaseFlowState.Error
        AlertDialog(
            onDismissRequest = {
                uiMessage = null
                viewModel.resetFlowState()
            },
            title = {
                Text(
                    text = stringResource(
                        if (isError) R.string.premium_purchase_error_title
                        else R.string.premium_purchase_pending_title
                    ),
                    fontWeight = FontWeight.Bold
                )
            },
            text = { Text(text = purchaseDialogMessage) },
            confirmButton = {
                TextButton(
                    onClick = {
                        uiMessage = null
                        viewModel.resetFlowState()
                    }
                ) {
                    Text(text = stringResource(R.string.premium_dialog_understand))
                }
            }
        )
    }

    // Dog unlock rules dialog
    if (showUnlockRulesDialog) {
        AlertDialog(
            onDismissRequest = { showUnlockRulesDialog = false },
            title = {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Image(
                        painter = painterResource(id = R.drawable.ic_apple_dog_companion),
                        contentDescription = null,
                        modifier = Modifier.size(20.dp)
                    )
                    Text(
                        text = stringResource(R.string.premium_dialog_unlock_rules_title).replace("🐕 ", "").replace("🐕", ""),
                        fontWeight = FontWeight.Bold
                    )
                }
            },
            text = {
                Column(
                    modifier = Modifier.verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Text(
                        text = stringResource(R.string.premium_dialog_unlock_rules_body),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            },
            confirmButton = {
                TextButton(onClick = { showUnlockRulesDialog = false }) {
                    Text(text = stringResource(R.string.premium_dialog_understand))
                }
            }
        )
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(horizontal = 20.dp, vertical = 14.dp)
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(18.dp)
    ) {
        // Top navigation bar
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            IconButton(onClick = onNavigateBack) {
                Icon(
                    imageVector = Icons.Default.Close,
                    contentDescription = stringResource(R.string.common_close),
                    tint = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            TextButton(onClick = { viewModel.restorePurchases() }) {
                Text(
                    text = stringResource(R.string.premium_restore_purchases),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }

        // Header Hero with DogHeroHappy asset
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val context = LocalContext.current
            val canLoadHero = remember {
                try {
                    context.resources.openRawResource(R.drawable.dog_hero_happy).close()
                    true
                } catch (_: Throwable) {
                    false
                }
            }
            Box(contentAlignment = Alignment.BottomEnd) {
                if (canLoadHero) {
                    Image(
                        painter = painterResource(id = R.drawable.dog_hero_happy),
                        contentDescription = stringResource(R.string.premium_hero_content_desc),
                        modifier = Modifier
                            .size(104.dp)
                            .shadow(
                                elevation = 8.dp,
                                shape = RoundedCornerShape(24.dp),
                                ambientColor = Color(0xFFFF9800).copy(alpha = 0.35f),
                                spotColor = Color(0xFFFF9800).copy(alpha = 0.35f)
                            )
                            .clip(RoundedCornerShape(24.dp))
                    )
                } else {
                    DogVisualView(
                        dog = DogCatalog.littleWhiteDog,
                        mood = DogMood.FULLY_HYDRATED,
                        size = 104.dp
                    )
                }
                PremiumBadge(modifier = Modifier.padding(2.dp))
            }

            Text(
                text = stringResource(R.string.premium_hero_title),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface,
                textAlign = TextAlign.Center
            )

            Text(
                text = stringResource(R.string.premium_hero_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
        }

        // Feature Highlights
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 22.dp
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(16.dp)) {
                FeatureRow(
                    icon = Icons.Default.Pets,
                    title = stringResource(R.string.premium_feature_dogs_title),
                    desc = stringResource(R.string.premium_feature_dogs_desc)
                )
                FeatureRow(
                    icon = Icons.Default.Eco,
                    title = stringResource(R.string.premium_feature_fields_title),
                    desc = stringResource(R.string.premium_feature_fields_desc)
                )
                FeatureRow(
                    icon = Icons.Default.Coffee,
                    title = stringResource(R.string.premium_feature_drinks_title),
                    desc = stringResource(R.string.premium_feature_drinks_desc)
                )
                FeatureRow(
                    icon = Icons.AutoMirrored.Filled.ShowChart,
                    title = stringResource(R.string.premium_feature_stats_title),
                    desc = stringResource(R.string.premium_feature_stats_desc)
                )
            }
        }

        // Early Bird Banner
        Row(
            modifier = Modifier
                .clip(CircleShape)
                .background(Color(0xFFFF9800).copy(alpha = 0.12f))
                .padding(horizontal = 16.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Icon(
                imageVector = Icons.Default.AutoAwesome,
                contentDescription = null,
                tint = Color(0xFFFF9800),
                modifier = Modifier.size(16.dp)
            )
            Text(
                text = stringResource(R.string.premium_early_bird_banner),
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.Bold,
                color = Color(0xFFFF9800)
            )
        }

        // Two-Choice Pricing Cards
        val isEnglish = remember(context) {
            context.resources.configuration.locales[0].language.startsWith("en")
        }
        val annualPriceSuffix = if (isEnglish) " / year" else " / 年"
        val annualDisplayPrice = when {
            state.annualPrice.isNotBlank() -> {
                if (state.annualPrice.contains("/") || state.annualPrice.contains("年") || state.annualPrice.contains("year")) {
                    state.annualPrice
                } else {
                    "${state.annualPrice}$annualPriceSuffix"
                }
            }
            else -> stringResource(R.string.premium_price_annual_fallback)
        }

        val lifetimeDisplayPrice = if (state.lifetimePrice.isNotBlank()) state.lifetimePrice
        else stringResource(R.string.premium_price_lifetime_fallback)

        val lifetimeBadge = when {
            state.isLifetime -> stringResource(R.string.premium_plan_lifetime_badge_owned)
            else -> stringResource(R.string.premium_plan_lifetime_badge)
        }

        val lifetimeBullets = when {
            state.isLifetime -> listOf(stringResource(R.string.premium_plan_lifetime_bullet3))
            else -> listOf(
                stringResource(R.string.premium_plan_lifetime_bullet1),
                stringResource(R.string.premium_plan_lifetime_bullet2)
            )
        }

        val annualBadge = when {
            state.isLifetime -> ""
            state.isAnnual -> stringResource(R.string.premium_plan_annual_badge_current)
            else -> stringResource(R.string.premium_plan_annual_badge)
        }

        val annualBullets = when {
            state.isAnnual -> listOf(stringResource(R.string.premium_plan_annual_bullet3))
            else -> listOf(
                stringResource(R.string.premium_plan_annual_bullet1),
                if (state.annualPrice.isNotBlank()) {
                    stringResource(R.string.premium_plan_annual_then_price, annualDisplayPrice)
                } else {
                    stringResource(R.string.premium_plan_annual_bullet2)
                }
            )
        }

        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            // Plan 1: Lifetime PRO (🐕 Scheme A: One-time purchase)
            PricingCard(
                isSelected = selectedPlan == SelectedPlan.LIFETIME,
                iconRes = R.drawable.ic_apple_dog_companion,
                title = stringResource(R.string.premium_plan_lifetime_title),
                subtitle = stringResource(R.string.premium_plan_lifetime_subtitle),
                badge = lifetimeBadge,
                displayPrice = lifetimeDisplayPrice,
                bullets = lifetimeBullets,
                onClick = { selectedPlan = SelectedPlan.LIFETIME }
            )

            // OR Divider
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                HorizontalDivider(modifier = Modifier.weight(1f))
                Text(
                    text = stringResource(R.string.premium_or_divider),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                HorizontalDivider(modifier = Modifier.weight(1f))
            }

            // Plan 2: Annual PRO (🌾 Scheme B: Auto-Renewable Subscription)
            PricingCard(
                isSelected = selectedPlan == SelectedPlan.ANNUAL,
                iconRes = R.drawable.ic_apple_rice_plant,
                title = stringResource(R.string.premium_plan_annual_title),
                subtitle = stringResource(R.string.premium_plan_annual_subtitle),
                badge = annualBadge,
                displayPrice = annualDisplayPrice,
                bullets = annualBullets,
                onClick = { selectedPlan = SelectedPlan.ANNUAL }
            )
        }

        // Primary Purchase Action Button
        val isButtonEnabled = when {
            state.isLifetime -> false
            state.isAnnual && selectedPlan == SelectedPlan.ANNUAL -> false
            state.isAnnual && selectedPlan == SelectedPlan.LIFETIME -> true
            !state.isPremium -> true
            else -> false
        }

        val buttonText = when {
            state.isLifetime -> stringResource(R.string.premium_button_premium_active)
            state.isAnnual && selectedPlan == SelectedPlan.ANNUAL -> stringResource(R.string.premium_button_already_subscribed)
            state.isAnnual && selectedPlan == SelectedPlan.LIFETIME -> stringResource(R.string.premium_button_upgrade_lifetime)
            selectedPlan == SelectedPlan.LIFETIME -> stringResource(R.string.premium_button_unlock_lifetime)
            else -> stringResource(R.string.premium_button_start_subscription)
        }

        val buttonIcon: ImageVector = when {
            state.isLifetime || (state.isAnnual && selectedPlan == SelectedPlan.ANNUAL) -> Icons.Default.CheckCircle
            state.isAnnual && selectedPlan == SelectedPlan.LIFETIME -> Icons.Default.AutoAwesome
            selectedPlan == SelectedPlan.LIFETIME -> Icons.Default.AutoAwesome
            else -> Icons.Default.PlayArrow
        }

        if (isPurchasing) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(
                    modifier = Modifier.size(24.dp),
                    strokeWidth = 2.5.dp,
                    color = AppTheme.paddyGreen
                )
            }
        } else {
            Button(
                onClick = {
                    // [PURCHASE] button tapped — logged before every guard so a swallowed
                    // tap can never again look like a billing failure.
                    Log.d(
                        BILLING_LOG_TAG,
                        "[PURCHASE] button tapped (plan=$selectedPlan, productId=$selectedProductId, " +
                            "activityResolved=${activity != null}, connection=${state.connectionStatus}, " +
                            "productLoaded=$isSelectedProductLoaded)"
                    )
                    val act = activity
                    if (act == null) {
                        Log.e(BILLING_LOG_TAG, "[PURCHASE] no Activity resolved from LocalContext -> Play billing flow not started")
                        uiMessage = context.getString(R.string.billing_error_launch_failed)
                    } else if (selectedPlan == SelectedPlan.LIFETIME) {
                        viewModel.purchaseLifetime(act)
                    } else {
                        viewModel.purchaseAnnual(act)
                    }
                },
                enabled = isButtonEnabled,
                shape = RoundedCornerShape(18.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = Color.Transparent,
                    disabledContainerColor = MaterialTheme.colorScheme.surfaceVariant
                ),
                contentPadding = PaddingValues(0.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp)
                    .shadow(
                        elevation = if (isButtonEnabled) 6.dp else 0.dp,
                        shape = RoundedCornerShape(18.dp),
                        ambientColor = AppTheme.paddyGreen.copy(alpha = 0.35f),
                        spotColor = AppTheme.paddyGreen.copy(alpha = 0.35f)
                    )
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .then(
                            if (isButtonEnabled) Modifier.background(AppTheme.paddyGradient)
                            else Modifier.background(MaterialTheme.colorScheme.surfaceVariant)
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = buttonIcon,
                            contentDescription = null,
                            tint = if (isButtonEnabled) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(20.dp)
                        )
                        Text(
                            text = buttonText,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = if (isButtonEnabled) Color.White else MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }

            if (state.isAnnual) {
                TextButton(
                    onClick = {
                        val playStoreIntent = Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse("https://play.google.com/store/account/subscriptions?sku=com.chunchieh.fielddogwater.annual&package=com.andy.fielddogwater")
                        )
                        try {
                            context.startActivity(playStoreIntent)
                        } catch (_: Exception) {
                            context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/account/subscriptions")))
                        }
                    }
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.OpenInNew,
                            contentDescription = null,
                            tint = AppTheme.paddyGreen,
                            modifier = Modifier.size(14.dp)
                        )
                        Text(
                            text = stringResource(R.string.premium_button_manage_subscription),
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = AppTheme.paddyGreen
                        )
                    }
                }
            }

            // Explicit loading / unavailable state: the button is never a dead tap.
            when {
                state.isPremium -> Unit
                state.connectionStatus == BillingConnectionStatus.CONNECTING -> Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    CircularProgressIndicator(
                        modifier = Modifier.size(14.dp),
                        strokeWidth = 2.dp,
                        color = AppTheme.paddyGreen
                    )
                    Text(
                        text = stringResource(R.string.premium_status_connecting),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                state.connectionStatus != BillingConnectionStatus.CONNECTED -> Text(
                    text = stringResource(R.string.billing_error_store_not_connected),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.error,
                    textAlign = TextAlign.Center
                )
                !isSelectedProductLoaded -> Text(
                    // Play returned no ProductDetails for this plan: say so instead of
                    // letting the tap fall through to an invisible error state.
                    text = stringResource(R.string.billing_error_product_not_found, selectedProductId),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.error,
                    textAlign = TextAlign.Center
                )
            }
        }

        // Subscription terms notice
        Text(
            text = stringResource(R.string.premium_subscription_notice),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
            textAlign = TextAlign.Center,
            lineHeight = 16.sp,
            modifier = Modifier.padding(horizontal = 8.dp)
        )

        // Footer links
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            TextButton(onClick = { showUnlockRulesDialog = true }) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(5.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Pets,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(14.dp)
                    )
                    Text(
                        text = stringResource(R.string.premium_view_unlock_rules).replace("🐾 ", "").replace("🐾", ""),
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.SemiBold,
                        color = AppTheme.paddyGreen
                    )
                }
            }

            Row(
                horizontalArrangement = Arrangement.spacedBy(14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(R.string.premium_terms_of_service),
                    style = MaterialTheme.typography.labelSmall,
                    textDecoration = TextDecoration.Underline,
                    color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
                    modifier = Modifier.clickable {
                        val browserIntent = Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse("https://chunchiech.github.io/FieldDogWater-Support/terms.html")
                        )
                        context.startActivity(browserIntent)
                    }
                )
                Text(
                    text = "·",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
                )
                Text(
                    text = stringResource(R.string.premium_privacy_policy),
                    style = MaterialTheme.typography.labelSmall,
                    textDecoration = TextDecoration.Underline,
                    color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
                    modifier = Modifier.clickable {
                        val browserIntent = Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse("https://chunchiech.github.io/FieldDogWater-Support/privacy.html")
                        )
                        context.startActivity(browserIntent)
                    }
                )
            }
        }

        Spacer(modifier = Modifier.height(36.dp))
    }
}

@Composable
private fun FeatureRow(
    icon: ImageVector,
    title: String,
    desc: String
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(14.dp),
        verticalAlignment = Alignment.Top
    ) {
        Box(
            modifier = Modifier
                .size(36.dp)
                .clip(CircleShape)
                .background(AppTheme.freshSprout.copy(alpha = 0.20f)),
            contentAlignment = Alignment.Center
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = AppTheme.paddyGreen,
                modifier = Modifier.size(20.dp)
            )
        }

        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = desc,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun PricingCard(
    isSelected: Boolean,
    @androidx.annotation.DrawableRes iconRes: Int,
    title: String,
    subtitle: String,
    badge: String,
    displayPrice: String,
    bullets: List<String>,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .clickable(onClick = onClick)
            .then(
                if (isSelected) Modifier.border(2.dp, AppTheme.paddyGreen, RoundedCornerShape(18.dp))
                else Modifier.border(1.dp, Color.Transparent, RoundedCornerShape(18.dp))
            ),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surface
        ),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            // Row 1: Icon + Title on left, Price + Checkmark on right
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Row(
                    modifier = Modifier.weight(1f),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Image(
                        painter = painterResource(id = iconRes),
                        contentDescription = null,
                        modifier = Modifier.size(24.dp)
                    )
                    Text(
                        text = title,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Black,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1,
                        softWrap = false
                    )
                }

                Spacer(modifier = Modifier.width(8.dp))

                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text(
                        text = displayPrice,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Black,
                        color = if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurface,
                        maxLines = 1,
                        softWrap = false
                    )

                    if (isSelected) {
                        Icon(
                            imageVector = Icons.Default.CheckCircle,
                            contentDescription = null,
                            tint = AppTheme.paddyGreen,
                            modifier = Modifier.size(20.dp)
                        )
                    } else {
                        Box(
                            modifier = Modifier
                                .size(20.dp)
                                .border(
                                    width = 1.5.dp,
                                    color = MaterialTheme.colorScheme.outline.copy(alpha = 0.4f),
                                    shape = CircleShape
                                )
                        )
                    }
                }
            }

            // Row 2: Subtitle & Badge (full width available)
            if (subtitle.isNotBlank() || badge.isNotBlank()) {
                Row(
                    modifier = Modifier.padding(start = 34.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    if (subtitle.isNotBlank()) {
                        Text(
                            text = subtitle,
                            style = MaterialTheme.typography.labelSmall,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.paddyGreen,
                            maxLines = 1,
                            softWrap = false
                        )
                    }

                    if (badge.isNotBlank()) {
                        Text(
                            text = badge,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.paddyGreen,
                            maxLines = 1,
                            softWrap = false,
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(AppTheme.freshSprout.copy(alpha = 0.2f))
                                .padding(horizontal = 8.dp, vertical = 2.dp)
                        )
                    }
                }
            }

            // Row 3: Bullets (aligned with title & subtitle)
            Column(
                modifier = Modifier.padding(start = 34.dp, top = 2.dp),
                verticalArrangement = Arrangement.spacedBy(3.dp)
            ) {
                bullets.forEach { bullet ->
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(4.dp)
                                .clip(CircleShape)
                                .background(
                                    if (isSelected) AppTheme.paddyGreen
                                    else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.6f)
                                )
                        )
                        Text(
                            text = bullet,
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }
    }
}
