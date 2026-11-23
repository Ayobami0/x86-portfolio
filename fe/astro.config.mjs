// @ts-check
import { defineConfig, fontProviders } from "astro/config";
import { phosphorCodeTheme } from "./src/styles/phosphor-code-theme.ts";

// https://astro.build/config
export default defineConfig({
  // site: '', // TODO: Set this once domain name is ready
  compressHTML: true,
  build: {
    inlineStylesheets: "always",
  },
  markdown: {
    shikiConfig: {
      theme: phosphorCodeTheme,
      wrap: false,
    },
  },
  fonts: [
    {
      provider: fontProviders.local(),
      name: "Symbols Nerd Font",
      cssVariable: "--font-nerd-symbols",
      fallbacks: [],
      options: {
        variants: [
          {
            src: ["./src/assets/fonts/SymbolsNerdFont-Regular.ttf"],
            weight: 400,
            style: "normal",
            display: "swap",
          },
        ],
      },
    },
    {
      provider: fontProviders.google(),
      name: "VT323",
      cssVariable: "--font-vt323",
      weights: [400],
      styles: ["normal"],
      subsets: ["latin"],
      fallbacks: [],
      display: "swap",
    },
    {
      provider: fontProviders.google(),
      name: "IBM Plex Mono",
      cssVariable: "--font-plex-mono",
      weights: [400, 700],
      styles: ["normal", "italic"],
      subsets: ["latin"],
      fallbacks: ["ui-monospace", "monospace"],
    },
    {
      provider: fontProviders.google(),
      name: "IBM Plex Sans",
      cssVariable: "--font-plex-sans",
      weights: [400, 600],
      styles: ["normal"],
      subsets: ["latin"],
      fallbacks: ["system-ui", "sans-serif"],
    },
  ],
});
