import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { AppLogo, LogoMark } from "@/components/shared/app-logo";

describe.each([
  ["LogoMark", LogoMark],
  ["AppLogo", AppLogo],
])("%s", (_name, Logo) => {
  it("avec title : role img et aria-label", () => {
    render(<Logo title="Wladi" />);
    const svg = screen.getByRole("img", { name: "Wladi" });
    expect(svg.tagName.toLowerCase()).toBe("svg");
    expect(svg).not.toHaveAttribute("aria-hidden");
  });

  it("sans title : décoratif (aria-hidden)", () => {
    const { container } = render(<Logo />);
    const svg = container.querySelector("svg");
    expect(svg).toHaveAttribute("aria-hidden", "true");
    expect(svg).not.toHaveAttribute("role");
    expect(screen.queryByRole("img")).toBeNull();
  });

  it("fusionne className avec les classes par défaut", () => {
    const { container } = render(<Logo className="text-primary size-12 custom" />);
    const svg = container.querySelector("svg");
    expect(svg).toHaveClass("text-primary", "custom");
  });

  it("utilise currentColor", () => {
    const { container } = render(<Logo />);
    expect(container.innerHTML).toContain("currentColor");
  });
});
