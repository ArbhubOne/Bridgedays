import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Mock-HTMLs sind statisch in /public — Root leitet vorerst dorthin.
  // Wird ersetzt sobald echte React-Pages vorhanden sind.
  async redirects() {
    return [
      {
        source: "/",
        destination: "/landing-mock.html",
        permanent: false,
      },
      {
        source: "/onboarding",
        destination: "/onboarding-mock.html",
        permanent: false,
      },
      {
        source: "/dashboard",
        destination: "/dashboard-mock.html",
        permanent: false,
      },
    ];
  },
  // Erlaubt Cloudflare Pages, die statischen Mocks zu cachen.
  async headers() {
    return [
      {
        source: "/:path*.html",
        headers: [
          { key: "Cache-Control", value: "public, max-age=300, must-revalidate" },
        ],
      },
    ];
  },
};

export default nextConfig;
