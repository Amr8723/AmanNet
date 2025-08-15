package com.aman.amanet.shield

import android.net.VpnService
import android.content.Intent

class LocalDnsVpnService : VpnService() {
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // TODO: Implement local DNS interception with a tun interface
        return START_STICKY
    }
}