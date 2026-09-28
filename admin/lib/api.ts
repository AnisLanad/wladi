/**
 * Client HTTP typé du back-office.
 *
 * Toutes les requêtes passent par le proxy Next `/api/proxy/*` qui ajoute le
 * JWT (cookie httpOnly) et gère le refresh. Chemins relatifs à `/api/` de
 * l'API Django : `api.get("admin/profile")` -> GET /api/admin/profile.
 */

/**
 * `details` d'une erreur API : objet `{champ: message[]}` pour un formulaire simple, ou
 * tableau `[{champ: message[]}, ...]` (une entrée par ligne) pour un `PUT` de liste
 * (variantes, attributs…) — voir `applyApiListErrors` dans `lib/forms.ts`.
 */
export type ApiErrorDetails = Record<string, unknown> | (Record<string, unknown> | null)[];

export type ApiErrorBody = {
  error?: { code?: string; message?: string; details?: ApiErrorDetails };
};

export type Paginated<T> = {
  data: T[];
  meta: { page: number; limit: number; total: number } & Record<string, number>;
};

export type QueryParams = Record<string, string | number | boolean | null | undefined>;

export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly details?: ApiErrorDetails;

  constructor(status: number, code: string, message: string, details?: ApiErrorDetails) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

export const PROXY_PREFIX = "/api/proxy/";

export function buildUrl(path: string, params?: QueryParams): string {
  const url = `${PROXY_PREFIX}${path.replace(/^\/+/, "")}`;
  if (!params) return url;
  const search = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (value !== undefined && value !== null && value !== "") search.set(key, String(value));
  }
  const query = search.toString();
  return query ? `${url}?${query}` : url;
}

/** Appelé quand la session est perdue (401 après tentative de refresh). */
let onUnauthenticated: () => void = () => {
  if (typeof window !== "undefined" && window.location.pathname !== "/login") {
    const next = encodeURIComponent(window.location.pathname + window.location.search);
    window.location.assign(`/login?next=${next}`);
  }
};

export function setUnauthenticatedHandler(handler: () => void) {
  onUnauthenticated = handler;
}

async function toApiError(response: Response): Promise<ApiError> {
  const body = (await response.json().catch(() => null)) as ApiErrorBody | null;
  return new ApiError(
    response.status,
    body?.error?.code ?? "UNKNOWN_ERROR",
    body?.error?.message ?? response.statusText ?? "Erreur inattendue.",
    body?.error?.details,
  );
}

type RequestOptions = { params?: QueryParams; body?: unknown; signal?: AbortSignal };

export async function request<T>(
  method: string,
  path: string,
  { params, body, signal }: RequestOptions = {},
): Promise<T> {
  const isForm = typeof FormData !== "undefined" && body instanceof FormData;
  let response: Response;
  try {
    response = await fetch(buildUrl(path, params), {
      method,
      signal,
      credentials: "same-origin",
      headers: body === undefined || isForm ? undefined : { "content-type": "application/json" },
      body: body === undefined ? undefined : isForm ? body : JSON.stringify(body),
    });
  } catch (error) {
    if (error instanceof DOMException && error.name === "AbortError") throw error;
    throw new ApiError(0, "NETWORK_ERROR", "Impossible de joindre le serveur.");
  }

  if (!response.ok) {
    const error = await toApiError(response);
    if (response.status === 401) onUnauthenticated();
    throw error;
  }
  if (response.status === 204) return undefined as T;
  return (await response.json()) as T;
}

export const api = {
  get: <T>(path: string, params?: QueryParams, signal?: AbortSignal) =>
    request<T>("GET", path, { params, signal }),
  post: <T>(path: string, body?: unknown) => request<T>("POST", path, { body }),
  patch: <T>(path: string, body?: unknown) => request<T>("PATCH", path, { body }),
  put: <T>(path: string, body?: unknown) => request<T>("PUT", path, { body }),
  delete: <T = void>(path: string) => request<T>("DELETE", path),
};

/** Construit un FormData (multipart) ; `null` est envoyé comme chaîne vide (effacement). */
export function toFormData(values: Record<string, unknown>): FormData {
  const form = new FormData();
  for (const [key, value] of Object.entries(values)) {
    if (value === undefined) continue;
    if (value === null) form.append(key, "");
    else if (value instanceof Blob) form.append(key, value);
    else form.append(key, String(value));
  }
  return form;
}
