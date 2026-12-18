package com.santabiblia.rvr1960

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

class VerseAlarmReceiver : BroadcastReceiver() {

    companion object {
        const val ACTION_VERSE_ALARM = "com.santabiblia.rvr1960.ACTION_VERSE_ALARM"
        const val EXTRA_SLOT = "slot"
        const val CHANNEL_ID = "daily_verses"
        const val CHANNEL_NAME = "Versículos Diarios"

        private data class VerseRef(val folder: String, val chapter: Int, val verse: Int)

        private val VERSE_POOL = listOf(
            VerseRef("jeremias", 29, 11),
            VerseRef("juan", 3, 16),
            VerseRef("salmos", 23, 1),
            VerseRef("filipenses", 4, 13),
            VerseRef("romanos", 8, 28),
            VerseRef("isaias", 41, 10),
            VerseRef("proverbios", 3, 5),
            VerseRef("salmos", 119, 105),
            VerseRef("mateo", 11, 28),
            VerseRef("josue", 1, 9),
            VerseRef("salmos", 46, 1),
            VerseRef("romanos", 12, 2),
            VerseRef("isaias", 40, 31),
            VerseRef("hebreos", 11, 1),
            VerseRef("1-corintios", 13, 4),
            VerseRef("salmos", 91, 1),
            VerseRef("mateo", 6, 33),
            VerseRef("juan", 14, 6),
            VerseRef("proverbios", 18, 10),
            VerseRef("salmos", 27, 1),
            VerseRef("romanos", 5, 8),
            VerseRef("2-timoteo", 1, 7),
            VerseRef("salmos", 37, 5),
            VerseRef("galatas", 5, 22),
            VerseRef("efesios", 2, 8),
            VerseRef("salmos", 121, 1),
            VerseRef("juan", 8, 12),
            VerseRef("1-pedro", 5, 7),
            VerseRef("salmos", 34, 8),
            VerseRef("colosenses", 3, 23),
            VerseRef("hebreos", 13, 8)
        )

        private fun slotHour(slot: Int): Int = when (slot) {
            0 -> 8
            1 -> 13
            else -> 19
        }

        fun scheduleAll(context: Context) {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val morning = prefs.getBoolean("flutter.notif_morning", true)
            val afternoon = prefs.getBoolean("flutter.notif_afternoon", true)
            val night = prefs.getBoolean("flutter.notif_night", true)

            cancelSlot(context, 0)
            cancelSlot(context, 1)
            cancelSlot(context, 2)

            if (morning) scheduleSlot(context, 0, forceTomorrow = false)
            if (afternoon) scheduleSlot(context, 1, forceTomorrow = false)
            if (night) scheduleSlot(context, 2, forceTomorrow = false)
        }

        fun cancelSlot(context: Context, slot: Int) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.cancel(pendingIntentForSlot(context, slot))
        }

        fun scheduleSlot(context: Context, slot: Int, forceTomorrow: Boolean) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, slotHour(slot))
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (forceTomorrow || timeInMillis <= System.currentTimeMillis()) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            val pi = pendingIntentForSlot(context, slot)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pi)
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pi)
                }
            } catch (_: SecurityException) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pi)
            }
        }

        private fun pendingIntentForSlot(context: Context, slot: Int): PendingIntent {
            val intent = Intent(context, VerseAlarmReceiver::class.java).apply {
                action = ACTION_VERSE_ALARM
                putExtra(EXTRA_SLOT, slot)
            }
            return PendingIntent.getBroadcast(
                context,
                1000 + slot,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == "android.intent.action.QUICKBOOT_POWERON" ||
            action == "com.htc.intent.action.QUICKBOOT_POWERON"
        ) {
            scheduleAll(context)
            return
        }

        if (action == ACTION_VERSE_ALARM) {
            val slot = intent.getIntExtra(EXTRA_SLOT, 0)
            showVerseNotification(context, slot)
            // Permanently re-arm this slot for tomorrow at the exact same hour
            scheduleSlot(context, slot, forceTomorrow = true)
        }
    }

    private fun showVerseNotification(context: Context, slot: Int) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val uiLang = prefs.getString("flutter.ui_language", "es") ?: "es"
        val bibleVer = prefs.getString("flutter.bible_version", "rvr1960") ?: "rvr1960"
        val deviceSeed = prefs.getLong("flutter.device_verse_seed", 1L).toInt()

        val title = when (uiLang) {
            "en" -> when (slot) { 0 -> "Verse of the Day"; 1 -> "Afternoon Verse"; else -> "Evening Verse" }
            "pt" -> when (slot) { 0 -> "Versículo do Dia"; 1 -> "Versículo da Tarde"; else -> "Versículo da Noite" }
            "fr" -> when (slot) { 0 -> "Verset du Jour"; 1 -> "Verset de l’Après-midi"; else -> "Verset du Soir" }
            else -> when (slot) { 0 -> "Versículo del Día"; 1 -> "Versículo de la Tarde"; else -> "Versículo de la Noche" }
        }

        val now = Calendar.getInstance()
        val year = now.get(Calendar.YEAR)
        val month = now.get(Calendar.MONTH) + 1
        val day = now.get(Calendar.DAY_OF_MONTH)
        val dateCode = year * 10000 + month * 100 + day
        val hash = ((dateCode * 31 + slot * 97 + deviceSeed * 7919) and 0x7FFFFFFF)
        val body = loadVerseBodyByHash(context, bibleVer, hash)

        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_HIGH)
            nm.createNotificationChannel(channel)
        }

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPi = PendingIntent.getActivity(
            context,
            2000 + slot,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notif = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(contentPi)
            .build()

        nm.notify(101 + slot, notif)
    }

    private fun loadVerseBodyByHash(context: Context, bibleVer: String, hash: Int): String {
        try {
            val am = context.assets
            val indexStr = am.open("flutter_assets/assets/bible/books-index.json").bufferedReader().use { it.readText() }
            val indexArr = JSONArray(indexStr)
            val bookOrder = hash % indexArr.length()
            val bookObj = indexArr.getJSONObject(bookOrder)
            val folder = bookObj.getString("folder")
            val bookName = bookObj.getString("name")
            val numChapters = bookObj.getInt("chapters")
            val chapter = 1 + ((hash / 67) % numChapters)

            val singleAsset = when (bibleVer) {
                "kjv" -> "flutter_assets/assets/bible_kjv/en_kjv.json"
                "pt_aa" -> "flutter_assets/assets/bible_pt/pt_aa.json"
                "fr_apee" -> "flutter_assets/assets/bible_fr/fr_apee.json"
                else -> null
            }

            if (singleAsset != null) {
                val raw = am.open(singleAsset).bufferedReader().use { it.readText() }.trimStart('\uFEFF')
                val booksArr = JSONArray(raw)
                val bObj = booksArr.getJSONObject(bookOrder)
                val bName = bObj.optString("name", bookName)
                val chaptersArr = bObj.getJSONArray("chapters")
                val chIdx = (chapter - 1).coerceIn(0, chaptersArr.length() - 1)
                val chArr = chaptersArr.getJSONArray(chIdx)
                val vIdx = (hash / 997) % chArr.length()
                val vText = chArr.getString(vIdx).trim()
                return "“$vText” — $bName ${chIdx + 1}:${vIdx + 1}"
            } else {
                val chPath = "flutter_assets/assets/bible/$folder/$folder-$chapter.json"
                val raw = am.open(chPath).bufferedReader().use { it.readText() }
                val j = JSONObject(raw)
                val vers = j.getJSONArray("vers")
                val vIdx = (hash / 997) % vers.length()
                val vObj = vers.getJSONObject(vIdx)
                val vNum = vObj.getInt("number")
                val vText = vObj.getString("verse").trim()
                return "“$vText” — $bookName $chapter:$vNum"
            }
        } catch (_: Exception) {
        }
        return "“En el principio creó Dios los cielos y la tierra.” — Génesis 1:1"
    }
}
