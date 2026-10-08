package com.andy.fielddogwater.ui

import com.andy.fielddogwater.FieldDogWaterApp
import com.andy.fielddogwater.MainActivity
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(application = FieldDogWaterApp::class)
class MainActivityTest {

    @Test
    fun testMainActivityLaunchesSuccessfully() {
        val controller = Robolectric.buildActivity(MainActivity::class.java)
        controller.setup()
        val activity = controller.get()
        assertNotNull(activity)
    }
}
