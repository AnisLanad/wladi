from django.contrib import admin

from .models import WeeklyReport


@admin.register(WeeklyReport)
class WeeklyReportAdmin(admin.ModelAdmin):
    list_display = ("week_start", "week_end", "recipients", "sent_at")
    readonly_fields = ("week_start", "week_end", "data", "recipients", "sent_at")
