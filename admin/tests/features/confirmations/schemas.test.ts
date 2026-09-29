import { describe, expect, it } from "vitest";

import { callResultSchema } from "@/features/confirmations/schemas";
import { CALL_RESULTS } from "@/features/confirmations/types";

const base = {
  result: "confirmed",
  notes: "",
  callback_at: "",
  first_name: "",
  last_name: "",
  phone: "",
  wilaya_code: "",
  commune_id: "",
  street: "",
  postcode: "",
  confirm_after_update: true,
};

const address = {
  ...base,
  result: "address_change_requested",
  first_name: "Nadia",
  last_name: "Haddad",
  phone: "0661 22-33.44",
  wilaya_code: "31",
  commune_id: "120",
  street: "5 rue Neuve",
};

function issues(input: unknown) {
  const result = callResultSchema.safeParse(input);
  return result.success ? [] : result.error.issues.map((i) => `${i.path.join(".")}:${i.message}`);
}

const localInput = (offsetMs: number) => {
  const date = new Date(Date.now() + offsetMs);
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(
    date.getHours(),
  )}:${pad(date.getMinutes())}`;
};

describe("callResultSchema", () => {
  it("accepte chaque résultat simple sans champ conditionnel", () => {
    for (const result of ["confirmed", "cancelled_by_client", "unreachable", "wrong_number"]) {
      expect(callResultSchema.safeParse({ ...base, result }).success).toBe(true);
    }
  });

  it("le résultat est obligatoire et limité aux 6 valeurs", () => {
    expect(CALL_RESULTS).toHaveLength(6);
    expect(issues({ ...base, result: undefined })).toContain("result:required");
    expect(callResultSchema.safeParse({ ...base, result: "nope" }).success).toBe(false);
  });

  it("notes : 500 caractères max", () => {
    expect(callResultSchema.safeParse({ ...base, notes: "a".repeat(500) }).success).toBe(true);
    expect(issues({ ...base, notes: "a".repeat(501) })).toContain("notes:tooLong");
  });

  describe("rappel demandé", () => {
    const cb = { ...base, result: "callback_requested" };

    it("date obligatoire", () => {
      expect(issues(cb)).toContain("callback_at:required");
    });

    it("date illisible refusée", () => {
      expect(issues({ ...cb, callback_at: "pas-une-date" })).toContain("callback_at:required");
    });

    it("date passée refusée (futureDate)", () => {
      expect(issues({ ...cb, callback_at: localInput(-3_600_000) })).toContain(
        "callback_at:futureDate",
      );
    });

    it("date future acceptée", () => {
      expect(
        callResultSchema.safeParse({ ...cb, callback_at: localInput(86_400_000) }).success,
      ).toBe(true);
    });

    it("la date n'est pas exigée pour les autres résultats", () => {
      expect(callResultSchema.safeParse({ ...base, result: "unreachable" }).success).toBe(true);
    });
  });

  describe("changement d'adresse", () => {
    it("accepte une adresse complète et nettoie le téléphone", () => {
      const result = callResultSchema.safeParse(address);
      expect(result.success).toBe(true);
      if (result.success) expect(result.data.phone).toBe("0661223344");
    });

    it("prénom, nom, rue, wilaya et commune obligatoires", () => {
      const list = issues({
        ...address,
        first_name: " ",
        last_name: "",
        street: "",
        wilaya_code: "",
        commune_id: "",
      });
      for (const key of ["first_name", "last_name", "street", "wilaya_code", "commune_id"]) {
        expect(list).toContain(`${key}:required`);
      }
    });

    it("téléphone invalide refusé (trop court, lettres)", () => {
      expect(issues({ ...address, phone: "0661" })).toContain("phone:phone");
      expect(issues({ ...address, phone: "abcdefghij" })).toContain("phone:phone");
      expect(issues({ ...address, phone: "" })).toContain("phone:phone");
    });

    it("téléphone : +213 accepté, 15 chiffres max", () => {
      expect(callResultSchema.safeParse({ ...address, phone: "+213661223344" }).success).toBe(true);
      expect(issues({ ...address, phone: "1".repeat(16) })).toContain("phone:phone");
    });

    it("longueurs maximales : prénom 80, rue 255, code postal 10", () => {
      expect(issues({ ...address, first_name: "a".repeat(81) })).toContain("first_name:tooLong");
      expect(issues({ ...address, street: "a".repeat(256) })).toContain("street:tooLong");
      expect(issues({ ...address, postcode: "1".repeat(11) })).toContain("postcode:tooLong");
    });

    it("les champs d'adresse ne sont pas exigés pour un autre résultat", () => {
      expect(callResultSchema.safeParse({ ...base, result: "confirmed" }).success).toBe(true);
    });
  });
});
