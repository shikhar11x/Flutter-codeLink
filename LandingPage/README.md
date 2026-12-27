# CodeLink marketing site

Separate from the CodeLink app; nothing in the app repository is changed.

```bash
npm install
npm run dev      # local development
npm run build    # type-check and build to dist/
```

Deploy `dist/` to any static host (on Vercel: framework preset "Vite").

After deploying, edit `index.html`: make `og:image` an absolute URL and add a canonical link.

- Links and navigation: `src/data/site.ts`
- Hero code samples: `src/data/snippets.ts`
- The editor previews are illustrations with sample data; they do not connect to the backend.
