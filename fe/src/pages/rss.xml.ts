import rss from "@astrojs/rss";
import type { APIContext } from "astro";
import { getCollection } from "astro:content";
import { newestFirst } from "../lib/listing";

const placeholderSiteUrl = "https://example.com";

export async function GET(context: APIContext) {
    const posts = newestFirst(await getCollection("blog"));
    return rss({
        title: "Ayobami Oludemi · blog",
        description: "Writing by Ayobami.",
        site: context.site ?? placeholderSiteUrl,
        items: posts.map((post) => ({
            title: post.data.title,
            description: post.data.description,
            pubDate: post.data.date,
            categories: post.data.tags,
            link: `/blog/${post.data.slug}/`,
        })),
    });
}
