import { describe, expect, it } from "vitest";

import { describeUserAgent, formatPrice, formatRelative } from "@/lib/format";
import { validateCatalogImage, validateImage } from "@/lib/images";
import { cn } from "@/lib/utils";

describe("formatPrice", () => {
  it("formate en DZD (fr) avec 2 décimales et la devise après le montant", () => {
    expect(formatPrice(4500)).toBe(`4${" "}500,00 DZD`);
  });

  it("formate en anglais", () => {
    expect(formatPrice(4500, { locale: "en" })).toBe("4,500.00 DZD");
  });

  it("accepte une devise différente", () => {
    expect(formatPrice(10, { currency: "EUR" })).toBe("10,00 EUR");
  });

  it("valeur non numérique -> 0", () => {
    expect(formatPrice("abc")).toBe("0,00 DZD");
  });
});

describe("describeUserAgent", () => {
  it("détecte navigateur + OS", () => {
    expect(
      describeUserAgent(
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36",
      ),
    ).toBe("Chrome — Windows");
  });

  it("détecte une app mobile Flutter (Dart)", () => {
    expect(describeUserAgent("Dart/3.5 (dart:io)")).toBe("App mobile");
  });

  it("chaîne vide -> tiret", () => {
    expect(describeUserAgent("")).toBe("—");
  });
});

describe("formatRelative", () => {
  const now = new Date("2026-09-28T12:00:00Z");

  it("il y a 2 minutes", () => {
    const past = new Date(now.getTime() - 2 * 60_000);
    expect(formatRelative(past, "fr", now)).toContain("2 min");
  });

  it("dans le futur proche reste au format 'minute'", () => {
    const future = new Date(now.getTime() + 30_000);
    expect(formatRelative(future, "fr", now)).toMatch(/minute/);
  });
});

describe("validateImage", () => {
  function fileOf(type: string, size: number): File {
    return new File([new Uint8Array(size)], "img", { type });
  }

  it("accepte une image PNG valide", () => {
    expect(validateImage(fileOf("image/png", 1024))).toBeNull();
  });

  it("refuse un type non supporté", () => {
    expect(validateImage(fileOf("application/pdf", 1024))).toBe("imageType");
  });

  it("refuse une image trop grande (> 2 Mo)", () => {
    expect(validateImage(fileOf("image/png", 3 * 1024 * 1024))).toBe("imageTooLarge");
  });
});

describe("validateCatalogImage", () => {
  function fileOf(type: string, size: number): File {
    return new File([new Uint8Array(size)], "img", { type });
  }

  it("accepte une image jusqu'à 5 Mo", () => {
    expect(validateCatalogImage(fileOf("image/jpeg", 5 * 1024 * 1024))).toBeNull();
  });

  it("refuse un type non supporté", () => {
    expect(validateCatalogImage(fileOf("application/pdf", 1024))).toBe("imageType");
  });

  it("refuse une image de plus de 5 Mo", () => {
    expect(validateCatalogImage(fileOf("image/webp", 5 * 1024 * 1024 + 1))).toBe(
      "catalogImageTooLarge",
    );
  });

  it("accepte PNG/JPEG/WebP", () => {
    expect(validateCatalogImage(fileOf("image/png", 1024))).toBeNull();
    expect(validateCatalogImage(fileOf("image/jpeg", 1024))).toBeNull();
    expect(validateCatalogImage(fileOf("image/webp", 1024))).toBeNull();
  });
});

describe("cn", () => {
  it("conserve deux classes appartenant à des groupes différents", () => {
    expect(cn("text-body-3", "text-primary")).toBe("text-body-3 text-primary");
  });

  it("ne garde que la dernière classe de taille de texte en conflit", () => {
    expect(cn("text-body-3", "text-body-2")).toBe("text-body-2");
  });
});
