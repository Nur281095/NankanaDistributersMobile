package com.albasit.nankanaDistributers

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "order_updates",
                "Order updates",
                NotificationManager.IMPORTANCE_DEFAULT,
            )
            channel.description = "Changes to the status of your orders"
            val offers = NotificationChannel("offers", "Offers", NotificationManager.IMPORTANCE_DEFAULT)
            offers.description = "Announcements when new offers become available"
            getSystemService(NotificationManager::class.java).createNotificationChannels(listOf(channel, offers))
        }
    }
}
