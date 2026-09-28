import { clsx, type ClassValue } from "clsx";
import { extendTailwindMerge } from "tailwind-merge";

// Échelle typographique du design system (app/globals.css) : sans cette
// déclaration, tailwind-merge confond `text-body-3` (taille) et
// `text-primary` (couleur) et supprime l'une des deux.
const twMerge = extendTailwindMerge({
  extend: {
    classGroups: {
      "font-size": [
        {
          text: [
            "display-1",
            "display-2",
            "display-3",
            "headline-1",
            "headline-2",
            "headline-3",
            "body-1",
            "body-2",
            "body-3",
            "label",
            "caption",
          ],
        },
      ],
    },
  },
});

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
