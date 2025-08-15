package com.aman.amanet.shield

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.content.Intent
import android.app.Activity

class ForegroundInterceptService : AccessibilityService() {
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Skeleton: In production, evaluate packageName against rules and launch BlockingActivity
    }
    override fun onInterrupt() {}
}