"""Client HTTP de l'API Yalidine (https://yalidine.app/app/dev/docs/api/).

Authentification par en-tetes `X-API-ID` / `X-API-TOKEN`. Seule la bibliotheque
standard est utilisee (urllib) : aucun appel n'est fait pendant les tests, qui
remplacent `YalidineClient._request` (ou `transport`).
"""
import json
import logging
from datetime import date
from urllib import error, parse, request

from django.conf import settings

logger = logging.getLogger(__name__)

# Statuts Yalidine comptes dans les statistiques du mois (Settings > Integrations).
DELIVERED_STATUSES = ("Livré",)
RETURNED_STATUSES = ("Retourné au vendeur", "Retour reçu", "Retour vers vendeur")


class YalidineError(Exception):
    """Echec d'un appel Yalidine. `status` = code HTTP (None : reseau / timeout)."""

    def __init__(self, message, *, status=None):
        super().__init__(message)
        self.status = status

    @property
    def is_auth_error(self):
        return self.status in (401, 403)


def _urllib_transport(method, url, headers, body, timeout):
    req = request.Request(url, data=body, headers=headers, method=method)
    try:
        with request.urlopen(req, timeout=timeout) as response:  # noqa: S310 (URL de config)
            return response.status, response.read()
    except error.HTTPError as exc:
        return exc.code, exc.read()


class YalidineClient:
    def __init__(self, api_id, api_token, *, base_url=None, timeout=None, transport=None):
        self.api_id = api_id
        self.api_token = api_token
        self.base_url = (base_url or settings.YALIDINE_API_URL).rstrip("/") + "/"
        self.timeout = timeout or settings.YALIDINE_TIMEOUT
        self.transport = transport or _urllib_transport

    # --- Bas niveau --------------------------------------------------------

    def _request(self, method, path, *, params=None, payload=None):
        url = self.base_url + path.lstrip("/")
        if params:
            url += "?" + parse.urlencode(params)
        headers = {
            "X-API-ID": self.api_id,
            "X-API-TOKEN": self.api_token,
            "Accept": "application/json",
        }
        body = None
        if payload is not None:
            body = json.dumps(payload).encode()
            headers["Content-Type"] = "application/json"
        try:
            status, raw = self.transport(method, url, headers, body, self.timeout)
        except (error.URLError, TimeoutError, OSError) as exc:
            logger.warning("Yalidine injoignable : %s", exc)
            raise YalidineError("Yalidine est injoignable.") from exc
        if status >= 400:
            logger.warning("Yalidine %s %s -> %s", method, path, status)
            message = "Identifiants Yalidine invalides." if status in (401, 403) else (
                f"Erreur Yalidine ({status})."
            )
            raise YalidineError(message, status=status)
        try:
            return json.loads(raw or b"{}")
        except ValueError as exc:
            raise YalidineError("Reponse Yalidine illisible.", status=status) from exc

    def _count(self, path, params):
        data = self._request("GET", path, params={**params, "page_size": 1})
        return int(data.get("total_data") or 0)

    # --- API ---------------------------------------------------------------

    def test_connection(self):
        """Leve `YalidineError` si les identifiants sont refuses."""
        self._request("GET", "wilayas/", params={"page_size": 1})
        return True

    def stopdesks(self, wilaya_code):
        """Bureaux (« centers ») d'une wilaya : `[{id, name, address, commune}]`."""
        data = self._request("GET", "centers/", params={"wilaya_id": wilaya_code})
        return [
            {
                "id": center.get("center_id"),
                "name": center.get("name", ""),
                "address": center.get("address", ""),
                "commune": center.get("commune_name", ""),
            }
            for center in data.get("data", [])
        ]

    def create_parcel(self, parcel):
        """Cree un colis ; retourne `{tracking, label}` (utilise par le Module 7)."""
        data = self._request("POST", "parcels/", payload=[parcel])
        result = data.get(str(parcel.get("order_id"))) or next(iter(data.values()), {})
        if not result.get("success"):
            raise YalidineError(result.get("message") or "Creation du colis refusee.")
        return {"tracking": result.get("tracking"), "label": result.get("label")}

    def parcel_status(self, tracking):
        """Dernier statut d'un colis (`None` si inconnu) — suivi par polling."""
        data = self._request("GET", f"parcels/{parse.quote(tracking)}")
        parcels = data.get("data") or []
        return parcels[0].get("last_status") if parcels else None

    def monthly_stats(self, today=None):
        """Colis crees ce mois-ci : envoyes / livres / retournes."""
        today = today or date.today()
        period = {"date_creation": f"{today.replace(day=1).isoformat()},{today.isoformat()}"}
        return {
            "shipments": self._count("parcels/", period),
            "delivered": sum(
                self._count("parcels/", {**period, "last_status": s}) for s in DELIVERED_STATUSES
            ),
            "returned": sum(
                self._count("parcels/", {**period, "last_status": s}) for s in RETURNED_STATUSES
            ),
        }
