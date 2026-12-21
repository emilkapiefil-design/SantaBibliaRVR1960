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
        const val EXTRA_FOLDER = "verse_folder"
        const val EXTRA_CHAPTER = "verse_chapter"
        const val EXTRA_VERSE = "verse_number"
        const val CHANNEL_ID = "daily_verses"
        const val CHANNEL_NAME = "Versículos Diarios"

        private data class VersePayload(
            val body: String,
            val folder: String,
            val chapter: Int,
            val verse: Int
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
            val pendingResult = goAsync()
            Thread {
                try {
                    showVerseNotification(context.applicationContext, slot)
                    scheduleSlot(context.applicationContext, slot, forceTomorrow = true)
                } finally {
                    pendingResult.finish()
                }
            }.start()
        }
    }

    private fun showVerseNotification(context: Context, slot: Int) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val uiLang = prefs.getString("flutter.ui_language", "es") ?: "es"
        val bibleVer = prefs.getString("flutter.bible_version", "rvr1960") ?: "rvr1960"
        val deviceSeed = prefs.getLong("flutter.device_verse_seed", 1L)

        val title = when (uiLang) {
            "en" -> when (slot) { 0 -> "Verse of the Day"; 1 -> "Afternoon Verse"; else -> "Evening Verse" }
            "pt" -> when (slot) { 0 -> "Versículo do Dia"; 1 -> "Versículo da Tarde"; else -> "Versículo da Noite" }
            "fr" -> when (slot) { 0 -> "Verset du Jour"; 1 -> "Verset de l’Après-midi"; else -> "Verset du Soir" }
            else -> when (slot) { 0 -> "Versículo del Día"; 1 -> "Versículo de la Tarde"; else -> "Versículo de la Noche" }
        }

        val now = Calendar.getInstance()
        val year = now.get(Calendar.YEAR).toLong()
        val month = (now.get(Calendar.MONTH) + 1).toLong()
        val day = now.get(Calendar.DAY_OF_MONTH).toLong()
        val dateCode = year * 10000L + month * 100L + day
        val hash = (((dateCode * 31L + slot.toLong() * 97L + deviceSeed * 7919L) and 0x7FFFFFFFL)).toInt()
        val payload = loadVersePayloadByHash(context, bibleVer, uiLang, hash)

        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_HIGH)
            nm.createNotificationChannel(channel)
        }

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_FOLDER, payload.folder)
            putExtra(EXTRA_CHAPTER, payload.chapter)
            putExtra(EXTRA_VERSE, payload.verse)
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
            .setContentText(payload.body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(payload.body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(contentPi)
            .build()

        nm.notify(101 + slot, notif)
    }

    private fun frenchBookName(folder: String, fallback: String): String = when (folder) {
        "genesis" -> "Genèse"
        "exodo" -> "Exode"
        "levitico" -> "Lévitique"
        "numeros" -> "Nombres"
        "deuteronomio" -> "Deutéronome"
        "josue" -> "Josué"
        "jueces" -> "Juges"
        "rut" -> "Ruth"
        "1-reyes" -> "1 Rois"
        "2-reyes" -> "2 Rois"
        "1-cronicas" -> "1 Chroniques"
        "2-cronicas" -> "2 Chroniques"
        "nehemias" -> "Néhémie"
        "salmos" -> "Psaumes"
        "proverbios" -> "Proverbes"
        "eclesiastes" -> "Ecclésiaste"
        "cantares" -> "Cantique des Cantiques"
        "isaias" -> "Ésaïe"
        "jeremias" -> "Jérémie"
        "lamentaciones" -> "Lamentations"
        "ezequiel" -> "Ézéchiel"
        "oseas" -> "Osée"
        "joel" -> "Joël"
        "amos" -> "Amos"
        "abdias" -> "Abdias"
        "miqueas" -> "Michée"
        "sofonias" -> "Sophonie"
        "hageo" -> "Aggée"
        "zacarias" -> "Zacharie"
        "malaquias" -> "Malachie"
        "mateo" -> "Matthieu"
        "marcos" -> "Marc"
        "lucas" -> "Luc"
        "juan" -> "Jean"
        "hechos" -> "Actes"
        "romanos" -> "Romains"
        "1-corintios" -> "1 Corinthiens"
        "2-corintios" -> "2 Corinthiens"
        "galatas" -> "Galates"
        "efesios" -> "Éphésiens"
        "filipenses" -> "Philippiens"
        "colosenses" -> "Colossiens"
        "1-tesalonicenses" -> "1 Thessaloniciens"
        "2-tesalonicenses" -> "2 Thessaloniciens"
        "1-timoteo" -> "1 Timothée"
        "2-timoteo" -> "2 Timothée"
        "tito" -> "Tite"
        "filemon" -> "Philémon"
        "hebreos" -> "Hébreux"
        "santiago" -> "Jacques"
        "1-pedro" -> "1 Pierre"
        "2-pedro" -> "2 Pierre"
        "1-juan" -> "1 Jean"
        "2-juan" -> "2 Jean"
        "3-juan" -> "3 Jean"
        "judas" -> "Jude"
        "apocalipsis" -> "Apocalypse"
        else -> fallback
    }

    private fun loadVersePayloadByHash(context: Context, bibleVer: String, uiLang: String, hash: Int): VersePayload {
        try {
            val am = context.assets
            val indexStr = am.open("flutter_assets/assets/bible/books-index.json").bufferedReader().use { it.readText() }.trimStart('\uFEFF')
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
                val rawName = bObj.optString("name", bookName)
                val bName = if (bibleVer == "fr_apee") frenchBookName(folder, rawName) else rawName
                val chaptersArr = bObj.getJSONArray("chapters")
                val chIdx = (chapter - 1).coerceIn(0, chaptersArr.length() - 1)
                val chArr = chaptersArr.getJSONArray(chIdx)
                val vIdx = (hash / 997) % chArr.length()
                val vText = chArr.getString(vIdx).trim()
                val realCh = chIdx + 1
                val realVerse = vIdx + 1
                return VersePayload("“$vText” — $bName $realCh:$realVerse", folder, realCh, realVerse)
            } else {
                val chPath = "flutter_assets/assets/bible/$folder/$folder-$chapter.json"
                val raw = am.open(chPath).bufferedReader().use { it.readText() }.trimStart('\uFEFF')
                val j = JSONObject(raw)
                val vers = j.getJSONArray("vers")
                val vIdx = (hash / 997) % vers.length()
                val vObj = vers.getJSONObject(vIdx)
                val vNum = vObj.getInt("number")
                val vText = vObj.getString("verse").trim()
                return VersePayload("“$vText” — $bookName $chapter:$vNum", folder, chapter, vNum)
            }
        } catch (_: Exception) {
        }
        return when (uiLang) {
            "en" -> VersePayload("“In the beginning God created the heaven and the earth.” — Genesis 1:1", "genesis", 1, 1)
            "pt" -> VersePayload("“No princípio criou Deus os céus e a terra.” — Gênesis 1:1", "genesis", 1, 1)
            "fr" -> VersePayload("“Dieu, au commencement, créa les cieux et la terre;” — Genèse 1:1", "genesis", 1, 1)
            else -> VersePayload("“En el principio creó Dios los cielos y la tierra.” — Génesis 1:1", "genesis", 1, 1)
        }
    }
}
