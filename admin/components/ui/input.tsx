import * as React from "react"
import { cn } from "@/lib/utils"

function Input({ className, type, ...props }: React.ComponentProps<"input">) {
  return (
    <input
      type={type}
      data-slot="input"
      className={cn(
        // Tokens input/* (composant Figma « Input fields »).
        "h-10 w-full min-w-0 rounded-lg border border-input-border bg-input-bg px-3 py-2 text-body-3 text-input-text transition-colors outline-none file:inline-flex file:h-6 file:border-0 file:bg-transparent file:text-body-3 file:font-medium placeholder:text-input-placeholder hover:border-input-border-hover focus-visible:border-input-border-focus focus-visible:ring-3 focus-visible:ring-ring/20 disabled:pointer-events-none disabled:cursor-not-allowed disabled:bg-input-bg-disabled disabled:text-disabled aria-invalid:border-input-border-error aria-invalid:ring-3 aria-invalid:ring-destructive/20",
        className
      )}
      {...props}
    />
  )
}

export { Input }
