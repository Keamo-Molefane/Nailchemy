package com.example.nailchemy_v1

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Typeface
import android.net.Uri
import android.os.Bundle
import android.text.format.DateFormat
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import java.util.Date

/**
 * Nailchemy home-screen widget: date, today's appointments (scrollable),
 * count + expected revenue, and the next appointment. Adapts to its size.
 */
class NailchemyWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, newOptions: Bundle,
    ) {
        update(context, manager, id)
    }

    companion object {
        /** Below this height, drop the tagline/summary so the list keeps its room. */
        private const val COMPACT_HEIGHT_DP = 150

        /** From this width up, list rows show description, price and length too. */
        const val DETAILED_WIDTH_DP = 250

        private var wordmark: Bitmap? = null

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NailchemyWidgetProvider::class.java)
            )
            ids.forEach { update(context, manager, it) }
        }

        fun widthDp(manager: AppWidgetManager, id: Int): Int =
            manager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, DETAILED_WIDTH_DP)

        private fun heightDp(manager: AppWidgetManager, id: Int): Int =
            manager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 200)

        @Suppress("DEPRECATION") // setRemoteAdapter(Intent) still works on all versions.
        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val state = WidgetData.load(context)
            val views = RemoteViews(context.packageName, R.layout.widget_nailchemy)
            val compact = heightDp(manager, id) < COMPACT_HEIGHT_DP

            views.setImageViewBitmap(R.id.wordmark, wordmark(context))
            views.setTextViewText(
                R.id.date, DateFormat.format("EEE, d MMM", Date()).toString()
            )
            views.setViewVisibility(R.id.tagline, if (compact) View.GONE else View.VISIBLE)

            // Summary: count + expected revenue.
            if (state.today.isNotEmpty() && !compact) {
                val n = state.today.size
                views.setTextViewText(
                    R.id.summary,
                    "$n ${if (n == 1) "appointment" else "appointments"} · R${state.expectedRevenue} expected"
                )
                views.setViewVisibility(R.id.summary, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.summary, View.GONE)
            }

            // Today's list, or the empty / done message.
            val message = when {
                state.today.isEmpty() -> "No appointments today 💅🏽"
                state.isDoneForToday -> "You're done for today! ✨"
                else -> null
            }
            if (message == null) {
                val serviceIntent = Intent(context, NailchemyWidgetService::class.java).apply {
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                    // Unique data per widget so Android doesn't share one list adapter.
                    data = Uri.parse("nailchemy://widget/$id")
                }
                views.setRemoteAdapter(R.id.list, serviceIntent)
                views.setViewVisibility(R.id.list, View.VISIBLE)
                views.setViewVisibility(R.id.message, View.GONE)
            } else {
                views.setTextViewText(R.id.message, message)
                views.setViewVisibility(R.id.list, View.GONE)
                views.setViewVisibility(R.id.message, View.VISIBLE)
            }

            // Next up: always when today is empty/done; otherwise only if there's room.
            val next = state.nextUp
            val showNext = next != null && (message != null || !compact)
            if (showNext) {
                val date = DateFormat.format("d MMM", Date(next!!.time))
                val time = DateFormat.getTimeFormat(context).format(Date(next.time))
                views.setTextViewText(R.id.next_up, "Next up  →  $date, $time · ${next.client}")
                views.setViewVisibility(R.id.next_up, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.next_up, View.GONE)
            }

            // Tapping anywhere (including list rows) opens the app.
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
            )
            views.setOnClickPendingIntent(R.id.root, open)
            views.setPendingIntentTemplate(R.id.list, open)

            manager.updateAppWidget(id, views)
            manager.notifyAppWidgetViewDataChanged(id, R.id.list)
        }

        /** Renders "Nailchemy" in the app's Pacifico font (RemoteViews can't load custom fonts). */
        private fun wordmark(context: Context): Bitmap {
            wordmark?.let { return it }
            val typeface = try {
                Typeface.createFromAsset(
                    context.assets, "flutter_assets/assets/fonts/Pacifico-Regular.ttf"
                )
            } catch (e: Exception) {
                Typeface.create(Typeface.SERIF, Typeface.BOLD_ITALIC)
            }
            val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.typeface = typeface
                color = context.getColor(R.color.widget_deep_mauve)
                textSize = TypedValue.applyDimension(
                    TypedValue.COMPLEX_UNIT_SP, 22f, context.resources.displayMetrics
                )
            }
            val text = "Nailchemy"
            val fm = paint.fontMetrics
            val bitmap = Bitmap.createBitmap(
                paint.measureText(text).toInt() + 8,
                (fm.bottom - fm.top).toInt() + 4,
                Bitmap.Config.ARGB_8888,
            )
            Canvas(bitmap).drawText(text, 4f, -fm.top + 2, paint)
            wordmark = bitmap
            return bitmap
        }
    }
}
