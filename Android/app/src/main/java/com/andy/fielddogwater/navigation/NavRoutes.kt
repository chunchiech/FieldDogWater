package com.andy.fielddogwater.navigation

sealed class Screen(val route: String) {
    data object Home : Screen("home")
    data object Dogs : Screen("dogs")
    data object Fields : Screen("fields")
    data object History : Screen("history")
    data object Statistics : Screen("statistics")
    data object Achievements : Screen("achievements")
    data object Premium : Screen("premium")
    data object Settings : Screen("settings")
}
