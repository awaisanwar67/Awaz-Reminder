package com.example.reminder

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

// Alarmon ko phone mein save karta hai aur Android ke AlarmManager mein lagata hai.
object AlarmStore {
    private const val PREF = "reminder_alarms"
    private const val KEY = "a_"

    // days: 1 = Peer (Mon) ... 7 = Itwaar (Sun). Khali ho to sirf ek dafa.
    fun save(ctx: Context, id: Int, hour: Int, minute: Int, days: List<Int>, text: String) {
        val o = JSONObject()
        o.put("hour", hour)
        o.put("minute", minute)
        o.put("days", JSONArray(days))
        o.put("text", text)
        if (days.isEmpty()) {
            // ek dafa wala alarm: agla waqt abhi tay kar lo
            o.put("at", nextTrigger(hour, minute, emptyList()))
        }
        ctx.getSharedPreferences(PREF, Context.MODE_PRIVATE)
            .edit().putString("$KEY$id", o.toString()).apply()
    }

    private fun load(ctx: Context, id: Int): JSONObject? {
        val s = ctx.getSharedPreferences(PREF, Context.MODE_PRIVATE)
            .getString("$KEY$id", null) ?: return null
        return JSONObject(s)
    }

    private fun remove(ctx: Context, id: Int) {
        ctx.getSharedPreferences(PREF, Context.MODE_PRIVATE)
            .edit().remove("$KEY$id").apply()
    }

    fun allIds(ctx: Context): List<Int> {
        return ctx.getSharedPreferences(PREF, Context.MODE_PRIVATE).all.keys
            .filter { it.startsWith(KEY) }
            .mapNotNull { it.removePrefix(KEY).toIntOrNull() }
    }

    fun canExact(ctx: Context): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return am.canScheduleExactAlarms()
    }

    // Agla waqt (milliseconds): aaj ya aane wale din, jo bhi sab se qareeb ho
    private fun nextTrigger(hour: Int, minute: Int, days: List<Int>): Long {
        val nowMs = System.currentTimeMillis()
        for (offset in 0..7) {
            val c = Calendar.getInstance()
            c.add(Calendar.DAY_OF_YEAR, offset)
            c.set(Calendar.HOUR_OF_DAY, hour)
            c.set(Calendar.MINUTE, minute)
            c.set(Calendar.SECOND, 0)
            c.set(Calendar.MILLISECOND, 0)
            if (c.timeInMillis <= nowMs + 1000) continue
            val d = c.get(Calendar.DAY_OF_WEEK)
            val iso = if (d == Calendar.SUNDAY) 7 else d - 1
            if (days.isEmpty() || days.contains(iso)) return c.timeInMillis
        }
        return -1
    }

    private fun firePending(ctx: Context, id: Int, text: String, flags: Int): PendingIntent? {
        val i = Intent(ctx, AlarmReceiver::class.java)
            .putExtra("id", id)
            .putExtra("text", text)
        return PendingIntent.getBroadcast(ctx, id, i, flags or PendingIntent.FLAG_IMMUTABLE)
    }

    // Alarm lagata hai. Kamyab ho to true.
    fun schedule(ctx: Context, id: Int): Boolean {
        val o = load(ctx, id) ?: return false
        val arr = o.getJSONArray("days")
        val days = (0 until arr.length()).map { arr.getInt(it) }
        val text = o.getString("text")

        val trigger: Long
        if (days.isEmpty()) {
            trigger = o.optLong("at", -1)
            if (trigger <= System.currentTimeMillis()) {
                remove(ctx, id) // waqt guzar chuka
                return false
            }
        } else {
            trigger = nextTrigger(o.getInt("hour"), o.getInt("minute"), days)
            if (trigger < 0) return false
        }

        if (!canExact(ctx)) return false

        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val fire = firePending(ctx, id, text, PendingIntent.FLAG_UPDATE_CURRENT)!!
        val show = PendingIntent.getActivity(
            ctx, 0, Intent(ctx, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
        )
        // setAlarmClock: Android ise asli alarm clock ki tarah leta hai.
        // Battery saver aur Doze mein bhi sab se bharosemand.
        am.setAlarmClock(AlarmManager.AlarmClockInfo(trigger, show), fire)
        return true
    }

    fun cancel(ctx: Context, id: Int) {
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = firePending(ctx, id, "", PendingIntent.FLAG_NO_CREATE)
        if (pi != null) {
            am.cancel(pi)
            pi.cancel()
        }
        remove(ctx, id)
    }

    // Alarm baj chuka: din wala ho to agla din lagao, warna hata do
    fun onFired(ctx: Context, id: Int) {
        val o = load(ctx, id) ?: return
        if (o.getJSONArray("days").length() == 0) {
            remove(ctx, id)
        } else {
            schedule(ctx, id)
        }
    }
}