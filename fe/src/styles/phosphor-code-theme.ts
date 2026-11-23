import type { ShikiConfig } from "astro";

export const phosphorCodeTheme = {
    name: "phosphor-green",
    type: "dark",
    colors: {
        "editor.background": "#050a05",
        "editor.foreground": "#c8f5c8",
    },
    tokenColors: [
        {
            scope: ["comment", "punctuation.definition.comment"],
            settings: { foreground: "#1f9e1f", fontStyle: "italic" },
        },
        {
            scope: [
                "keyword",
                "storage",
                "storage.type",
                "keyword.control",
                "keyword.operator.new",
            ],
            settings: { foreground: "#33ff33" },
        },
        {
            scope: ["string", "string.quoted", "string.template"],
            settings: { foreground: "#a6ffa6" },
        },
        {
            scope: [
                "constant.numeric",
                "constant.language",
                "constant.character",
                "support.constant",
            ],
            settings: { foreground: "#7dffc4" },
        },
        {
            scope: [
                "entity.name.function",
                "support.function",
                "meta.function-call",
            ],
            settings: { foreground: "#e6ffe6" },
        },
        {
            scope: [
                "entity.name.type",
                "entity.name.class",
                "support.type",
                "support.class",
            ],
            settings: { foreground: "#b8ff5c" },
        },
        {
            scope: [
                "variable",
                "variable.parameter",
                "meta.definition.variable",
            ],
            settings: { foreground: "#c8f5c8" },
        },
        {
            scope: ["entity.name.tag", "entity.other.attribute-name"],
            settings: { foreground: "#5cff8a" },
        },
        {
            scope: ["punctuation", "keyword.operator", "meta.brace"],
            settings: { foreground: "#6fcf6f" },
        },
        {
            scope: ["markup.heading", "markup.bold"],
            settings: { foreground: "#33ff33", fontStyle: "bold" },
        },
        {
            scope: ["markup.inserted"],
            settings: { foreground: "#33ff33" },
        },
        {
            scope: ["markup.deleted", "invalid"],
            settings: { foreground: "#ffb000" },
        },
    ],
} satisfies NonNullable<ShikiConfig["theme"]>;
