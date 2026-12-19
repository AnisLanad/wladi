import * as React from "react"
import { cva, type VariantProps } from "class-variance-authority"
import { cn } from "@/lib/utils"
import { Slot } from "radix-ui"

const buttonVariants = cva(
  "group/button inline-flex shrink-0 items-center justify-center rounded-lg border border-transparent bg-clip-padding text-sm font-medium whitespace-nowrap transition-all outline-none select-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 active:not-aria-[haspopup]:translate-y-px disabled:pointer-events-none disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-3 aria-invalid:ring-destructive/20 dark:aria-invalid:border-destructive/50 dark:aria-invalid:ring-destructive/40 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
  {
    // Composant Figma « Button » : primary (noir), secondary (contour),
    // tertiary (texte bleu), danger (contour rouge). Pilules, comme les écrans admin.
    variants: {
      variant: {
        default:
          "rounded-full bg-button-primary-bg text-button-primary-text hover:bg-button-primary-bg-hover active:bg-button-primary-bg-pressed disabled:bg-button-primary-bg-disabled disabled:text-button-primary-text-disabled disabled:opacity-100",
        outline:
          "rounded-full border-button-secondary-border bg-button-secondary-bg text-button-secondary-text hover:bg-button-secondary-bg-hover active:bg-button-secondary-bg-pressed aria-expanded:bg-button-secondary-bg-hover",
        secondary:
          "rounded-full bg-secondary text-primary hover:bg-tertiary aria-expanded:bg-tertiary",
        ghost:
          "hover:bg-secondary aria-expanded:bg-secondary",
        destructive:
          "rounded-full border-button-danger-border bg-surface text-button-danger-text hover:bg-alert-error-bg focus-visible:ring-destructive/20",
        link: "text-button-tertiary-text underline-offset-4 hover:text-button-tertiary-text-hover hover:underline",
      },
      size: {
        default:
          "h-10 gap-2 px-5 text-body-3 has-data-[icon=inline-end]:pe-4 has-data-[icon=inline-start]:ps-4",
        xs: "h-7 gap-1 px-3 text-label [&_svg:not([class*='size-'])]:size-3",
        sm: "h-8 gap-1.5 px-4 text-body-3 [&_svg:not([class*='size-'])]:size-3.5",
        lg: "h-11 gap-2 px-6 text-body-2",
        icon: "size-10",
        "icon-xs": "size-7 [&_svg:not([class*='size-'])]:size-3",
        "icon-sm": "size-8",
        "icon-lg": "size-11",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "default",
    },
  }
)

function Button({
  className,
  variant = "default",
  size = "default",
  asChild = false,
  ...props
}: React.ComponentProps<"button"> &
  VariantProps<typeof buttonVariants> & {
    asChild?: boolean
  }) {
  const Comp = asChild ? Slot.Root : "button"

  return (
    <Comp
      data-slot="button"
      data-variant={variant}
      data-size={size}
      className={cn(buttonVariants({ variant, size, className }))}
      {...props}
    />
  )
}

export { Button, buttonVariants }
