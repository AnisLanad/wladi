import { describe, expect, it } from "vitest";

import { fcmCredentialsSchema, smsCredentialsSchema } from "@/features/settings/schemas";

function messages(
  schema: typeof fcmCredentialsSchema | typeof smsCredentialsSchema,
  values: unknown,
) {
  const result = schema.safeParse(values);
  if (result.success) return {};
  // Comme react-hook-form : la première erreur de chaque champ est celle affichée.
  const first: Record<string, string> = {};
  for (const issue of result.error.issues) first[issue.path.join(".")] ??= issue.message;
  return first;
}

const ACCOUNT = JSON.stringify({
  type: "service_account",
  project_id: "p",
  private_key: "-----BEGIN PRIVATE KEY-----\nabc\n-----END PRIVATE KEY-----\n",
  client_email: "a@p.iam",
});

describe("fcmCredentialsSchema", () => {
  it("accepte un JSON de compte de service avec private_key", () => {
    expect(fcmCredentialsSchema.safeParse({ service_account: ACCOUNT }).success).toBe(true);
  });

  it("vide ou espaces : required", () => {
    expect(messages(fcmCredentialsSchema, { service_account: "" }).service_account).toBe(
      "required",
    );
    expect(messages(fcmCredentialsSchema, { service_account: "   " }).service_account).toBe(
      "required",
    );
  });

  it("texte qui n'est pas du JSON", () => {
    expect(messages(fcmCredentialsSchema, { service_account: "pas du json" }).service_account).toBe(
      "serviceAccount",
    );
  });

  it("JSON sans private_key, ou qui n'est pas un objet", () => {
    expect(
      messages(fcmCredentialsSchema, { service_account: '{"project_id":"p"}' }).service_account,
    ).toBe("serviceAccount");
    expect(messages(fcmCredentialsSchema, { service_account: "[]" }).service_account).toBe(
      "serviceAccount",
    );
    expect(messages(fcmCredentialsSchema, { service_account: "null" }).service_account).toBe(
      "serviceAccount",
    );
    expect(messages(fcmCredentialsSchema, { service_account: "42" }).service_account).toBe(
      "serviceAccount",
    );
  });

  it("limite de 10 000 caractères", () => {
    const big = JSON.stringify({ private_key: "x".repeat(10_000) });
    expect(messages(fcmCredentialsSchema, { service_account: big }).service_account).toBe(
      "tooLong",
    );
  });
});

describe("smsCredentialsSchema", () => {
  const valid = { provider: "twilio", account_sid: "AC1", auth_token: "tok", sender: "Ecom" };

  it("accepte des identifiants complets", () => {
    expect(smsCredentialsSchema.safeParse(valid).success).toBe(true);
  });

  it("champs obligatoires", () => {
    for (const field of ["provider", "account_sid", "auth_token", "sender"] as const) {
      expect(messages(smsCredentialsSchema, { ...valid, [field]: "  " })[field]).toBe(
        field === "provider" ? undefined : "required",
      );
      expect(messages(smsCredentialsSchema, { ...valid, [field]: "" })[field]).toBe("required");
    }
  });

  it("limites : sid 100, jeton 200, expéditeur 30", () => {
    expect(
      messages(smsCredentialsSchema, { ...valid, account_sid: "x".repeat(101) }).account_sid,
    ).toBe("tooLong");
    expect(
      messages(smsCredentialsSchema, { ...valid, auth_token: "x".repeat(201) }).auth_token,
    ).toBe("tooLong");
    expect(messages(smsCredentialsSchema, { ...valid, sender: "x".repeat(31) }).sender).toBe(
      "tooLong",
    );
    expect(smsCredentialsSchema.safeParse({ ...valid, sender: "x".repeat(30) }).success).toBe(true);
  });
});
