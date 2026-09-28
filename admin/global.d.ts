import type messages from "./messages/fr.json";

// Clés de traduction typées (next-intl) à partir du catalogue FR de référence.
declare module "next-intl" {
  interface AppConfig {
    Messages: typeof messages;
  }
}
