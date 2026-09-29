import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { ConfirmationStatusBadge } from "@/features/confirmations/components/confirmation-status-badge";

import { renderWithProviders } from "../../utils";

describe("ConfirmationStatusBadge", () => {
  it.each([
    ["waiting", "En attente", "bg-alert-success-bg"],
    ["reminder", "Rappel", "bg-alert-info-bg"],
    ["confirmed", "Confirmée", "bg-alert-success-bg"],
    ["cancelled", "Annulée", "bg-alert-error-bg"],
  ] as const)("%s : libellé « %s » et ton", (status, label, tone) => {
    renderWithProviders(<ConfirmationStatusBadge status={status} />);
    expect(screen.getByText(label)).toHaveClass(tone);
  });
});
