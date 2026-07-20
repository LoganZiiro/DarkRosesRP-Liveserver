import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// https://vitejs.dev/config/
export default defineConfig({
  base: "./",
  // Dev-Preview: zugewiesenen Port nutzen (parallele Sessions), sonst 3010
  server: {
    port: Number(process.env.PORT) || 3010,
  },
  build: {
    outDir: "dist",
    chunkSizeWarningLimit: 1600,
  },
  define: {
    global: {}
  },
  plugins: [react()],
});
