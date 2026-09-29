import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { NotificationCard } from "@/components/shared/notification-card";

describe("NotificationCard", () => {
  it("kind « confirmation » : rend le titre sans planter (icône dédiée)", () => {
    const { container } = render(
      <NotificationCard kind="confirmation" title="3 appels à faire" unread />,
    );
    expect(screen.getByText("3 appels à faire")).toBeInTheDocument();
    expect(container.querySelector("svg")).toHaveClass("text-icon-warning");
  });

  it("kind inconnu : repli sur l'icône système", () => {
    const { container } = render(
      <NotificationCard kind={"autre" as never} title="Alerte" />,
    );
    expect(container.querySelector("svg")).toHaveClass("text-icon-secondary");
  });
});
