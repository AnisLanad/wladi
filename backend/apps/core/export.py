"""Export CSV generique des listes admin : `?export=csv`.

Respecte les filtres, la recherche (`?q=`) et le tri (`?sort=`) de la liste,
sans pagination. Chaque vue declare ses colonnes dans `export_fields`.
"""
import csv
import json
from datetime import datetime

from django.http import StreamingHttpResponse
from django.utils import timezone

# Neutralise l'injection de formules dans Excel / LibreOffice.
FORMULA_PREFIXES = ("=", "+", "-", "@", "\t", "\r")


class _Echo:
    def write(self, value):
        return value


def resolve(obj, path):
    """Valeur d'un chemin pointe (`user.email`) ou d'un callable `f(obj)`."""
    if callable(path):
        return path(obj)
    value = obj
    for attr in path.split("."):
        value = getattr(value, attr, None) if value is not None else None
        if callable(value):
            value = value()
    return value


def format_cell(value):
    if value is None:
        return ""
    if isinstance(value, bool):
        return "oui" if value else "non"
    if isinstance(value, (dict, list)):
        return json.dumps(value, ensure_ascii=False, default=str)
    if isinstance(value, datetime):
        return timezone.localtime(value).strftime("%Y-%m-%d %H:%M")
    text = str(value)
    if text.startswith(FORMULA_PREFIXES):
        return "'" + text
    return text


def csv_response(rows, fields, filename):
    """`fields` : liste de `(chemin_ou_callable, en-tete)`."""
    writer = csv.writer(_Echo(), delimiter=";")

    def stream():
        yield "﻿"  # BOM : Excel detecte l'UTF-8
        yield writer.writerow([header for _, header in fields])
        for row in rows:
            yield writer.writerow([format_cell(resolve(row, path)) for path, _ in fields])

    stamp = timezone.localtime().strftime("%Y%m%d-%H%M")
    response = StreamingHttpResponse(stream(), content_type="text/csv; charset=utf-8")
    response["Content-Disposition"] = f'attachment; filename="{filename}-{stamp}.csv"'
    return response


class CsvExportMixin:
    export_fields = ()
    export_filename = "export"

    def list(self, request, *args, **kwargs):
        if request.query_params.get("export") == "csv" and self.export_fields:
            queryset = self.filter_queryset(self.get_queryset())
            # chunk_size : obligatoire avec prefetch_related().
            rows = queryset.iterator(chunk_size=500)
            return csv_response(rows, self.export_fields, self.export_filename)
        return super().list(request, *args, **kwargs)
