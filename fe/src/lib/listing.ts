const wordsPerMinute = 200;

const padTwoDigits = (value: number) => String(value).padStart(2, "0");

export const formatMonthDay = (date: Date) =>
    `${padTwoDigits(date.getUTCMonth() + 1)}-${padTwoDigits(date.getUTCDate())}`;

export const formatIsoDate = (date: Date) => date.toISOString().slice(0, 10);

export const formatTags = (tags: string[]) =>
    tags.map((tag) => `[${tag}]`).join(" ");

export const readingMinutes = (markdownBody = "") => {
    const wordCount = markdownBody.split(/\s+/).filter(Boolean).length;
    return Math.max(1, Math.round(wordCount / wordsPerMinute));
};

export const newestFirst = <Entry extends { data: { date: Date } }>(
    entries: Entry[],
) => [...entries].sort((a, b) => b.data.date.valueOf() - a.data.date.valueOf());

export const collectTags = (entries: { data: { tags: string[] } }[]) =>
    [...new Set(entries.flatMap((entry) => entry.data.tags))].sort();

export const groupByYear = <Entry extends { data: { date: Date } }>(
    entries: Entry[],
) => {
    const groups = new Map<number, Entry[]>();
    for (const entry of newestFirst(entries)) {
        const year = entry.data.date.getUTCFullYear();
        const yearEntries = groups.get(year) ?? [];
        yearEntries.push(entry);
        groups.set(year, yearEntries);
    }
    return [...groups.entries()].map(([year, yearEntries]) => ({
        year,
        entries: yearEntries,
    }));
};
