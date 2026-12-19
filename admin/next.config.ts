import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";

const apiUrl = new URL(process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:3000");

const nextConfig: NextConfig = {
  // Serveur Node autonome (.next/standalone) : image Docker légère pour le VPS (admin/Dockerfile).
  output: "standalone",
  images: {
    // Images servies par l'API (logo boutique, avatars, produits).
    remotePatterns: [
      {
        protocol: apiUrl.protocol.replace(":", "") as "http" | "https",
        hostname: apiUrl.hostname,
        port: apiUrl.port,
        pathname: "/media/**",
      },
    ],
  },
};

export default createNextIntlPlugin("./i18n/request.ts")(nextConfig);
