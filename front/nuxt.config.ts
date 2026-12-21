// https://nuxt.com/docs/api/configuration/nuxt-config

export default defineNuxtConfig({
  compatibilityDate: "2025-12-10",
  ssr: false,
  devtools: { enabled: true },

  app: {
    head: {
      titleTemplate: "%s - Nature Spots",
      title: "Nature Spots",
      meta: [
        { charset: "utf-8" },
        { name: "viewport", content: "width=device-width, initial-scale=1" },
        {
          name: "description",
          content: "Discover beautiful nature spots around you",
        },
      ],
      link: [{ rel: "icon", type: "image/x-icon", href: "/favicon.ico" }],
    },
  },

  css: ["vuetify/lib/styles/main.sass", "~/assets/sass/main.scss"],

  modules: ["@pinia/nuxt", "@nuxtjs/i18n"],

  i18n: {
    strategy: "no_prefix",
    locales: [
      { code: "ja", language: "ja-JP", file: "ja.json" },
      { code: "en", language: "en-US", file: "en.json" },
    ],
    defaultLocale: "ja",
    langDir: "locales",
    restructureDir: ".",
    vueI18n: "./i18n.config.ts",
    detectBrowserLanguage: false,
  },

  build: {
    transpile: ["vuetify"],
  },

  nitro: {
    compressPublicAssets: true,
  },

  experimental: {
    payloadExtraction: false,
  },

  vite: {
    build: {
      rollupOptions: {
        output: {
          manualChunks: {
            vuetify: ["vuetify"],
            "google-maps": ["vue3-google-map"],
            utils: ["date-fns"],
          },
        },
      },
      chunkSizeWarningLimit: 1000,
    },
    optimizeDeps: {
      include: ["vue3-google-map", "date-fns"],
    },
  },

  runtimeConfig: {
    public: {
      appName: process.env.APP_NAME || "Nature Spots",
      guestEmail: process.env.GUEST_EMAIL,
      guestPassword: process.env.GUEST_PASSWORD,
      googleMapsApiKey: process.env.GOOGLE_MAPS_API_KEY || "",
      apiBaseUrl:
        process.env.NODE_ENV === "production"
          ? "https://www.nature-spots-api.work"
          : "http://localhost:3001",
    },
  },

  typescript: {
    strict: true,
    typeCheck: true,
  },

  imports: {
    dirs: ["stores"],
  },

  components: [{ path: "~/components", pathPrefix: false }],
});
