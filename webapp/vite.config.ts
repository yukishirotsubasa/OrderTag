import { defineConfig } from 'vite';

// Relative base: the build works from any sub-path (e.g. GitHub Pages
// https://<user>.github.io/<repo>/) without knowing the repository name.
export default defineConfig({
  base: process.env.BASE_PATH ?? './',
});
