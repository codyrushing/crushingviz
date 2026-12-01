import { defineCollection, z } from 'astro:content';
import { glob } from 'astro/loaders';

/**
 * Articles shown on the homepage. An entry is either:
 * - local: its MDX body lives in this collection and is served at `/${id}`
 * - remote: the body lives elsewhere; `externalUrl` points to it and no page is generated
 */
const article = defineCollection({
  loader: glob({ pattern: '**/*.mdx', base: './src/content/article' }),
  schema: ({ image }) =>
    z.object({
      title: z.string(),
      description: z.string(),
      date: z.coerce.date(),
      tags: z.array(z.string()).default([]),
      /** Card thumbnail shown in light color scheme */
      image: image(),
      /** Optional card thumbnail shown in dark color scheme */
      imageDark: image().optional(),
      /** Set for remote articles; omit for local ones */
      externalUrl: z.string().url().optional(),
    }),
});

export const collections = { article };
