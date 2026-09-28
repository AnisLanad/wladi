import { describe, expect, it, vi } from "vitest";

import { ApiError } from "@/lib/api";
import { applyApiErrors, applyApiListErrors, errorMessage } from "@/lib/forms";

describe("applyApiErrors", () => {
  it("retourne false si l'erreur n'est pas une ApiError", () => {
    const setError = vi.fn();
    expect(applyApiErrors(new Error("boom"), setError)).toBe(false);
    expect(setError).not.toHaveBeenCalled();
  });

  it("retourne false si l'ApiError n'a pas de details", () => {
    const setError = vi.fn();
    expect(applyApiErrors(new ApiError(400, "VALIDATION_ERROR", "Invalide."), setError)).toBe(
      false,
    );
  });

  it("mappe les details sur les champs du formulaire", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", {
      timezone: ["Fuseau horaire inconnu."],
      currency: "Devise non prise en charge.",
    });

    const applied = applyApiErrors(error, setError);

    expect(applied).toBe(true);
    expect(setError).toHaveBeenCalledWith("timezone", {
      type: "server",
      message: "Fuseau horaire inconnu.",
    });
    expect(setError).toHaveBeenCalledWith("currency", {
      type: "server",
      message: "Devise non prise en charge.",
    });
  });

  it("ignore non_field_errors (laissé au toast)", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", {
      non_field_errors: ["Erreur globale."],
    });

    const applied = applyApiErrors(error, setError);

    expect(applied).toBe(false);
    expect(setError).not.toHaveBeenCalled();
  });

  it("applique fieldMap pour renommer un champ API vers un champ de formulaire", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", {
      new_password: ["8 caractères minimum."],
    });

    applyApiErrors(error, setError, { new_password: "password" });

    expect(setError).toHaveBeenCalledWith("password", {
      type: "server",
      message: "8 caractères minimum.",
    });
  });

  it("mappe une clé de champ vers un chemin root.* (image root field)", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", {
      image: ["Image invalide."],
    });

    applyApiErrors(error, setError, { image: "root.image" });

    expect(setError).toHaveBeenCalledWith("root.image", {
      type: "server",
      message: "Image invalide.",
    });
  });
});

describe("applyApiListErrors", () => {
  it("retourne false si l'erreur n'est pas une ApiError avec details en tableau", () => {
    const setError = vi.fn();
    expect(applyApiListErrors(new Error("boom"), setError, "variants")).toBe(false);
    expect(
      applyApiListErrors(
        new ApiError(400, "VALIDATION_ERROR", "Invalide.", { sku: ["Déjà pris."] }),
        setError,
        "variants",
      ),
    ).toBe(false);
    expect(setError).not.toHaveBeenCalled();
  });

  it("mappe chaque ligne de details sur <arrayName>.<index>.<champ>", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", [
      {},
      { sku: ["SKU déjà utilisé."] },
    ]);

    const applied = applyApiListErrors(error, setError, "variants");

    expect(applied).toBe(true);
    expect(setError).toHaveBeenCalledWith("variants.1.sku", {
      type: "server",
      message: "SKU déjà utilisé.",
    });
  });

  it("applique fieldMap pour renommer un champ (options -> size)", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", [
      { options: ["Taille manquante."] },
    ]);

    applyApiListErrors(error, setError, "variants", { options: "size" });

    expect(setError).toHaveBeenCalledWith("variants.0.size", {
      type: "server",
      message: "Taille manquante.",
    });
  });

  it("ignore les lignes vides ou sans message exploitable", () => {
    const setError = vi.fn();
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", [null, {}]);

    expect(applyApiListErrors(error, setError, "variants")).toBe(false);
    expect(setError).not.toHaveBeenCalled();
  });
});

describe("errorMessage", () => {
  it("privilégie non_field_errors s'il existe", () => {
    const error = new ApiError(400, "VALIDATION_ERROR", "Invalide.", {
      non_field_errors: ["Erreur globale."],
    });
    expect(errorMessage(error, "fallback")).toBe("Erreur globale.");
  });

  it("retombe sur le message de l'ApiError", () => {
    const error = new ApiError(422, "INVALID_PASSWORD", "Mot de passe actuel incorrect.");
    expect(errorMessage(error, "fallback")).toBe("Mot de passe actuel incorrect.");
  });

  it("retombe sur le fallback pour une erreur inconnue", () => {
    expect(errorMessage(new Error("boom"), "fallback")).toBe("fallback");
    expect(errorMessage("chaine", "fallback")).toBe("fallback");
  });
});
