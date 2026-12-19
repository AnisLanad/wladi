"""Personnalisation globale du back-office Django admin.

Chaque app metier enregistre ses modeles dans son propre `admin.py`.
"""
from django.contrib import admin

admin.site.site_header = "Wladi — Administration"
admin.site.site_title = "Wladi admin"
admin.site.index_title = "Back-office"
