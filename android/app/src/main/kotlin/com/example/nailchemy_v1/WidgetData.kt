package com.example.nailchemy_v1

import android.content.Context
import org.json.JSONArray
import java.util.Calendar

data class WidgetAppointment(
    val client: String,
    val price: Int,
    val description: String,
    val length: String,
    val time: Long,
    val status: String,
) {
    val isUpcoming get() = status == "upcoming"
}

/** What the widget should show right now, worked out from the saved data. */
class WidgetState(
    val today: List<WidgetAppointment>,
    val nextUp: WidgetAppointment?,
) {
    // Mirrors the Home page: done = there were appointments, none still upcoming.
    val isDoneForToday get() = today.isNotEmpty() && today.none { it.isUpcoming }
    val expectedRevenue get() = today.filter { it.status != "cancelled" }.sumOf { it.price }
}

object WidgetData {
    private const val PREFS = "nailchemy_widget"
    private const val KEY = "appointments"

    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, json).apply()
    }

    fun load(context: Context): WidgetState {
        val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY, null) ?: "[]"
        val all = try {
            val arr = JSONArray(json)
            (0 until arr.length()).map { i ->
                val o = arr.getJSONObject(i)
                WidgetAppointment(
                    client = o.optString("client"),
                    price = o.optInt("price"),
                    description = o.optString("description"),
                    length = o.optString("length"),
                    time = o.optLong("time"),
                    status = o.optString("status"),
                )
            }.sortedBy { it.time }
        } catch (e: Exception) {
            emptyList()
        }

        val now = System.currentTimeMillis()
        val startOfDay = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val endOfDay = startOfDay + 24L * 60 * 60 * 1000

        return WidgetState(
            today = all.filter { it.time in startOfDay until endOfDay },
            nextUp = all.firstOrNull { it.isUpcoming && it.time > now },
        )
    }
}
