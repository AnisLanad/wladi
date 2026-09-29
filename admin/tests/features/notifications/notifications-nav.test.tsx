import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { NotificationsNav } from "@/features/notifications/components/notifications-nav";

import { navigationState } from "../../setup";
import { renderWithProviders } from "../../utils";

describe("NotificationsNav", () => {
  it("marque l'onglet Push actif sur /notifications", () => {
    navigationState.pathname = "/notifications";
    renderWithProviders(<NotificationsNav />);
    expect(screen.getByRole("link", { name: "Notifications push" })).toHaveAttribute(
      "aria-current",
      "page",
    );
    expect(screen.getByRole("link", { name: "Modèles transactionnels" })).not.toHaveAttribute(
      "aria-current",
    );
  });

  it("marque les modèles actifs sur /notifications/templates", () => {
    navigationState.pathname = "/notifications/templates";
    renderWithProviders(<NotificationsNav />);
    expect(screen.getByRole("link", { name: "Modèles transactionnels" })).toHaveAttribute(
      "aria-current",
      "page",
    );
    expect(screen.getByRole("link", { name: "Notifications push" })).toHaveAttribute(
      "href",
      "/notifications",
    );
  });
});
