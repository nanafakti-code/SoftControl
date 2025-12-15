/** @type {import('tailwindcss').Config} */
export default {
  content: [
    './src/**/*.{astro,html,js,jsx,md,mdx,svelte,ts,tsx,vue}'
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#f0f4ff',
          100: '#e0e8ff',
          200: '#c7d5ff',
          300: '#a4b9ff',
          400: '#7a94ff',
          500: '#5366f7',
          600: '#3d4ed8',
          700: '#2d39b8',
          800: '#1f2896',
          900: '#151d7a',
        }
      }
    }
  },
  plugins: [],
}
