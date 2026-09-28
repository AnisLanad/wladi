import { setupServer } from "msw/node";

/**
 * Serveur msw partagé. Les tests déclarent leurs réponses avec
 * `server.use(http.get(proxyUrl("admin/profile"), () => HttpResponse.json(...)))`.
 */
export const server = setupServer();

/** URL absolue (jsdom) d'un appel `api.*` passant par le proxy Next. */
export function proxyUrl(path: string): string {
  return `http://localhost:3000/api/proxy/${path.replace(/^\/+/, "")}`;
}

/** Corps d'erreur au format de l'API Django. */
export function apiError(code: string, message: string, details?: Record<string, unknown>) {
  return { error: { code, message, ...(details ? { details } : {}) } };
}
