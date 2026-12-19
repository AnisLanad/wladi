import { describe, expect, it } from "vitest";

import ar from "@/messages/ar.json";
import en from "@/messages/en.json";
import fr from "@/messages/fr.json";

function keys(value: unknown, prefix = ""): string[] {
  if (value === null || typeof value !== "object") return [prefix];
  return Object.entries(value).flatMap(([key, child]) =>
    keys(child, prefix ? `${prefix}.${key}` : key),
  );
}

describe("i18n recherche par image", () => {
  const reference = keys(fr.settings.imageSearch).sort();

  it.each([
    ["en", en],
    ["ar", ar],
  ])("settings.imageSearch : mêmes clés en fr et %s", (_name, messages) => {
    expect(keys(messages.settings.imageSearch).sort()).toEqual(reference);
  });

  it.each([
    ["fr", fr],
    ["en", en],
    ["ar", ar],
  ])("%s : onglet et messages de validation présents", (_name, messages) => {
    const tabs = messages.settings.tabs as Record<string, string>;
    const validation = messages.validation as Record<string, string>;
    expect(tabs["image-search"]).toBeTruthy();
    expect(validation.imageSearchUserLimit).toBeTruthy();
    expect(validation.imageSearchDailyLimit).toBeTruthy();
  });
});
