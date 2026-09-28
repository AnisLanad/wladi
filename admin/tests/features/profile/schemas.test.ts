import { describe, expect, it } from "vitest";

import { passwordSchema, profileSchema } from "@/features/profile/schemas";

describe("profileSchema", () => {
  it("accepte prénom/nom/téléphone vides", () => {
    expect(profileSchema.safeParse({ first_name: "", last_name: "", phone: "" }).success).toBe(
      true,
    );
  });

  it("normalise un téléphone avec espaces", () => {
    const result = profileSchema.safeParse({
      first_name: "Amine",
      last_name: "Kaci",
      phone: "0555 12 34 56",
    });
    expect(result.success).toBe(true);
    if (result.success) expect(result.data.phone).toBe("0555123456");
  });

  it("refuse un téléphone invalide", () => {
    expect(
      profileSchema.safeParse({ first_name: "A", last_name: "B", phone: "abc" }).success,
    ).toBe(false);
  });

  it("refuse un prénom trop long (> 100)", () => {
    expect(
      profileSchema.safeParse({ first_name: "a".repeat(101), last_name: "", phone: "" }).success,
    ).toBe(false);
  });
});

describe("passwordSchema", () => {
  const valid = {
    current_password: "ancien",
    new_password: "NouveauMdp456!",
    confirm_password: "NouveauMdp456!",
  };

  it("accepte des mots de passe valides et identiques", () => {
    expect(passwordSchema.safeParse(valid).success).toBe(true);
  });

  it("refuse un nouveau mot de passe de moins de 8 caractères", () => {
    expect(
      passwordSchema.safeParse({ ...valid, new_password: "abc123", confirm_password: "abc123" })
        .success,
    ).toBe(false);
  });

  it("refuse des mots de passe différents (passwordMismatch)", () => {
    const result = passwordSchema.safeParse({
      ...valid,
      confirm_password: "AutreMotDePasse1!",
    });
    expect(result.success).toBe(false);
    if (!result.success) {
      const issue = result.error.issues.find((i) => i.path.join(".") === "confirm_password");
      expect(issue?.message).toBe("passwordMismatch");
    }
  });

  it("refuse un mot de passe actuel vide", () => {
    expect(passwordSchema.safeParse({ ...valid, current_password: "" }).success).toBe(false);
  });
});
