import { describe, expect, it } from "vitest";

import {
  CAMPAIGN_BODY_MAX,
  CAMPAIGN_TITLE_MAX,
  campaignSchema,
  renderTemplatePreview,
  templateSchema,
  unknownVariables,
} from "@/features/notifications/schemas";

const VALID_CAMPAIGN = {
  audience: "all",
  wilayas: [],
  categories: [],
  language: "all",
  title: "Soldes",
  body: "Jusqu'à -50 %",
  send_mode: "now",
  scheduled_at: "",
};

function issues(values: unknown): Record<string, string> {
  const result = campaignSchema.safeParse(values);
  if (result.success) return {};
  return Object.fromEntries(result.error.issues.map((i) => [i.path.join("."), i.message]));
}

function localInput(offsetMs: number): string {
  const date = new Date(Date.now() + offsetMs);
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

describe("campaignSchema", () => {
  it("accepte une campagne minimale", () => {
    expect(campaignSchema.safeParse(VALID_CAMPAIGN).success).toBe(true);
  });

  it("titre : limites 1 et 65 caractères", () => {
    expect(issues({ ...VALID_CAMPAIGN, title: "" }).title).toBe("required");
    expect(issues({ ...VALID_CAMPAIGN, title: "   " }).title).toBe("required");
    expect(issues({ ...VALID_CAMPAIGN, title: "x".repeat(CAMPAIGN_TITLE_MAX) }).title).toBeUndefined();
    expect(issues({ ...VALID_CAMPAIGN, title: "x".repeat(CAMPAIGN_TITLE_MAX + 1) }).title).toBe(
      "tooLong",
    );
  });

  it("corps : limites 1 et 178 caractères", () => {
    expect(issues({ ...VALID_CAMPAIGN, body: "" }).body).toBe("required");
    expect(issues({ ...VALID_CAMPAIGN, body: "y".repeat(CAMPAIGN_BODY_MAX) }).body).toBeUndefined();
    expect(issues({ ...VALID_CAMPAIGN, body: "y".repeat(CAMPAIGN_BODY_MAX + 1) }).body).toBe(
      "tooLong",
    );
  });

  it("by_wilaya exige au moins une wilaya", () => {
    expect(issues({ ...VALID_CAMPAIGN, audience: "by_wilaya" }).wilayas).toBe("wilayaRequired");
    expect(issues({ ...VALID_CAMPAIGN, audience: "by_wilaya", wilayas: [16] }).wilayas).toBeUndefined();
  });

  it("by_category_interest exige au moins une catégorie", () => {
    expect(issues({ ...VALID_CAMPAIGN, audience: "by_category_interest" }).categories).toBe(
      "categoryRequired",
    );
    expect(
      issues({ ...VALID_CAMPAIGN, audience: "by_category_interest", categories: [3] }).categories,
    ).toBeUndefined();
  });

  it("les autres audiences ne demandent ni wilaya ni catégorie", () => {
    for (const audience of ["all", "active_30d", "inactive_30d", "new_30d"]) {
      expect(campaignSchema.safeParse({ ...VALID_CAMPAIGN, audience }).success).toBe(true);
    }
  });

  it("programmation : date requise, valide et future", () => {
    const base = { ...VALID_CAMPAIGN, send_mode: "schedule" };
    expect(issues({ ...base, scheduled_at: "" }).scheduled_at).toBe("required");
    expect(issues({ ...base, scheduled_at: "n'importe quoi" }).scheduled_at).toBe("required");
    expect(issues({ ...base, scheduled_at: localInput(-3_600_000) }).scheduled_at).toBe(
      "futureDate",
    );
    expect(issues({ ...base, scheduled_at: localInput(86_400_000) }).scheduled_at).toBeUndefined();
  });

  it("envoi immédiat : la date est ignorée", () => {
    expect(
      campaignSchema.safeParse({ ...VALID_CAMPAIGN, scheduled_at: "passé-invalide" }).success,
    ).toBe(true);
  });

  it("refuse une audience ou une langue inconnue", () => {
    expect(campaignSchema.safeParse({ ...VALID_CAMPAIGN, audience: "vip" }).success).toBe(false);
    expect(campaignSchema.safeParse({ ...VALID_CAMPAIGN, language: "ar" }).success).toBe(false);
  });
});

describe("unknownVariables", () => {
  it("liste les variables non reconnues, sans doublon", () => {
    expect(unknownVariables("Salut {client_name} {foo} {foo} {bar}")).toEqual(["foo", "bar"]);
  });

  it("aucune variable inconnue", () => {
    expect(unknownVariables("{order_id} {total} {reason} {tracking_number}")).toEqual([]);
    expect(unknownVariables("texte simple")).toEqual([]);
    expect(unknownVariables("")).toEqual([]);
  });
});

const VALID_TEMPLATE = {
  trigger: "confirmed",
  channel: "push",
  title_fr: "Titre",
  title_en: "",
  message_fr: "Bonjour {client_name}",
  message_en: "",
  is_active: true,
};

function templateIssues(values: unknown): Record<string, string> {
  const result = templateSchema.safeParse(values);
  if (result.success) return {};
  return Object.fromEntries(result.error.issues.map((i) => [i.path.join("."), i.message]));
}

describe("templateSchema", () => {
  it("accepte un modèle valide", () => {
    expect(templateSchema.safeParse(VALID_TEMPLATE).success).toBe(true);
  });

  it("message FR obligatoire", () => {
    expect(templateIssues({ ...VALID_TEMPLATE, message_fr: "" }).message_fr).toBe("required");
    expect(templateIssues({ ...VALID_TEMPLATE, message_fr: "   " }).message_fr).toBe("required");
  });

  it("limites : titre 65, message 500", () => {
    expect(templateIssues({ ...VALID_TEMPLATE, title_fr: "x".repeat(65) }).title_fr).toBeUndefined();
    expect(templateIssues({ ...VALID_TEMPLATE, title_fr: "x".repeat(66) }).title_fr).toBe("tooLong");
    expect(templateIssues({ ...VALID_TEMPLATE, message_fr: "x".repeat(500) }).message_fr).toBeUndefined();
    expect(templateIssues({ ...VALID_TEMPLATE, message_fr: "x".repeat(501) }).message_fr).toBe(
      "tooLong",
    );
    expect(templateIssues({ ...VALID_TEMPLATE, message_en: "x".repeat(501) }).message_en).toBe(
      "tooLong",
    );
  });

  it("variable inconnue refusée dans les quatre champs", () => {
    for (const field of ["title_fr", "title_en", "message_fr", "message_en"]) {
      expect(templateIssues({ ...VALID_TEMPLATE, [field]: "Salut {inconnue}" })[field]).toBe(
        "templateVariable",
      );
    }
  });

  it("déclencheur et canal doivent être connus", () => {
    expect(templateSchema.safeParse({ ...VALID_TEMPLATE, trigger: "x" }).success).toBe(false);
    expect(templateSchema.safeParse({ ...VALID_TEMPLATE, channel: "email" }).success).toBe(false);
  });
});

describe("renderTemplatePreview", () => {
  const samples = { order_id: "CMD-1", client_name: "Amira" };

  it("remplace les variables connues des exemples", () => {
    expect(renderTemplatePreview("Salut {client_name}, {order_id}", samples)).toBe(
      "Salut Amira, CMD-1",
    );
  });

  it("laisse une variable sans exemple telle quelle", () => {
    expect(renderTemplatePreview("{total} et {order_id}", samples)).toBe("{total} et CMD-1");
  });

  it("texte vide", () => {
    expect(renderTemplatePreview("", samples)).toBe("");
  });
});
