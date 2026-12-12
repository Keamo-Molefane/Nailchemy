package com.example.nailchemy_v1

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import java.util.Date

/** Supplies the scrollable list of today's appointments to the widget. */
class NailchemyWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        TodayListFactory(
            applicationContext,
            intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0),
        )
}

private class TodayListFactory(
    private val context: Context,
    private val widgetId: Int,
) : RemoteViewsService.RemoteViewsFactory {

    private var items: List<WidgetAppointment> = emptyList()
    private var detailed = true

    override fun onCreate() {}

    override fun onDataSetChanged() {
        items = WidgetData.load(context).today
        val manager = AppWidgetManager.getInstance(context)
        detailed = NailchemyWidgetProvider.widthDp(manager, widgetId) >=
            NailchemyWidgetProvider.DETAILED_WIDTH_DP
    }

    override fun getViewAt(position: Int): RemoteViews {
        val a = items[position]
        val views = RemoteViews(context.packageName, R.layout.widget_item)

        views.setTextViewText(R.id.time, DateFormat.getTimeFormat(context).format(Date(a.time)))
        views.setTextViewText(
            R.id.client,
            when (a.status) {
                "completed" -> "${a.client}  ✓"
                "cancelled" -> "${a.client} · cancelled"
                else -> a.client
            }
        )

        if (detailed) {
            val details = listOf(a.description, "R${a.price}", a.length)
                .filter { it.isNotBlank() }
                .joinToString(" · ")
            views.setTextViewText(R.id.details, details)
            views.setViewVisibility(R.id.details, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.details, View.GONE)
        }

        // Finished appointments fade back so what's still to come stands out.
        // Set both ways: list rows get recycled.
        val faded = context.getColor(R.color.widget_faded)
        fun color(id: Int) = if (a.isUpcoming) context.getColor(id) else faded
        views.setTextColor(R.id.time, color(R.color.widget_slate_blue))
        views.setTextColor(R.id.client, color(R.color.widget_deep_plum))
        views.setTextColor(R.id.details, color(R.color.widget_deep_mauve))
        views.setOnClickFillInIntent(R.id.item_root, Intent())
        return views
    }

    override fun getCount() = items.size
    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount() = 1
    override fun getItemId(position: Int) = items[position].time
    override fun hasStableIds() = false
    override fun onDestroy() {}
}
