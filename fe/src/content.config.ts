import { defineCollection } from "astro:content";
import { glob } from "astro/loaders";
import { z } from "astro/zod";

const tagList = z.array(z.string().regex(/^[a-z0-9-]+$/)).default([]);

const projects = defineCollection({
    loader: glob({ pattern: "**/*.md", base: "./src/content/projects" }),
    schema: z.object({
        title: z.string(),
        slug: z.string(),
        date: z.coerce.date(),
        description: z.string(),
        tags: tagList,
        featured: z.boolean().optional(),
        repo: z.url().optional(),
        demo: z.url().optional(),
    }),
});

const blog = defineCollection({
    loader: glob({ pattern: "**/*.md", base: "./src/content/blog" }),
    schema: z.object({
        title: z.string(),
        slug: z.string(),
        date: z.coerce.date(),
        description: z.string(),
        tags: tagList,
    }),
});

export const collections = { projects, blog };
