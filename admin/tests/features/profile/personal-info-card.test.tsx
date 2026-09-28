import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import type { AdminUser } from "@/features/auth/types";
import { PersonalInfoCard } from "@/features/profile/components/personal-info-card";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const USER: AdminUser = {
  id: "1",
  email: "admin@lajouzi.dev",
  phone: "0555123456",
  first_name: "Amine",
  last_name: "Lajouzi",
  avatar_url: "",
  role: "admin",
  created_at: "2025-01-01T00:00:00Z",
  last_login: null,
};

describe("PersonalInfoCard", () => {
  it("envoie un PATCH admin/profile avec les champs modifiés", async () => {
    let receivedBody: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/profile"), async ({ request }) => {
        receivedBody = await request.json();
        return HttpResponse.json({ ...USER, first_name: "Sami" });
      }),
    );
    renderWithProviders(
      <>
        <PersonalInfoCard user={USER} />
        <Toaster />
      </>,
    );

    fireEvent.change(screen.getByLabelText("Prénom"), { target: { value: "Sami" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(screen.getByText("Profil mis à jour.")).toBeInTheDocument());
    expect(receivedBody).toMatchObject({ first_name: "Sami" });
  });

  it("mappe une erreur 409 PHONE_TAKEN sur le champ téléphone", async () => {
    server.use(
      http.patch(proxyUrl("admin/profile"), () =>
        HttpResponse.json(
          apiError("PHONE_TAKEN", "Numéro déjà utilisé.", { phone: ["Numéro déjà utilisé."] }),
          { status: 409 },
        ),
      ),
    );
    renderWithProviders(<PersonalInfoCard user={USER} />);

    fireEvent.change(screen.getByLabelText("Téléphone"), { target: { value: "0555999999" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Numéro déjà utilisé.")).toBeInTheDocument();
  });

  it("mappe une erreur 400 details.phone sur le champ téléphone", async () => {
    server.use(
      http.patch(proxyUrl("admin/profile"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { phone: ["Numéro invalide."] }),
          { status: 400 },
        ),
      ),
    );
    renderWithProviders(<PersonalInfoCard user={USER} />);

    fireEvent.change(screen.getByLabelText("Téléphone"), { target: { value: "0555888888" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Numéro invalide.")).toBeInTheDocument();
  });

  it("le champ email est en lecture seule", () => {
    renderWithProviders(<PersonalInfoCard user={USER} />);

    expect(screen.getByLabelText("Email")).toBeDisabled();
  });
});
