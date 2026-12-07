/** @type {import('next').NextConfig} */
const nextConfig = {
  trailingSlash: true,
  output: "export",
  images: {
    unoptimized: true,
  },
  outputFileTracingRoot: process.cwd(),
  reactStrictMode: true,
};

export default nextConfig;
