export interface ExperienceEntry {
    role: string;
    company: string;
    start: string;
    end: string;
    bullets: string[];
}

export interface SkillGroup {
    group: string;
    items: string[];
}

export interface EducationEntry {
    degree: string;
    school: string;
    start: string;
    end: string;
}

export interface ContactLink {
    label: string;
    href: string;
    display: string;
}

export interface Resume {
    name: string;
    title: string;
    summary: string;
    experience: ExperienceEntry[];
    skills: SkillGroup[];
    education: EducationEntry[];
    contact: ContactLink[];
}

export const resume: Resume = {
    name: "Ayobami Oludemi",
    title: "Software Engineer · mobile, backend, full-stack",
    summary:
        "PLACEHOLDER: two or three sentences on what you build, the scale you have worked at, and what you are looking for next. I enjoy creating interesting things and challenging myself, down to writing a web server in assembly.",
    experience: [
        {
            role: "PLACEHOLDER Role",
            company: "PLACEHOLDER Company",
            start: "2024",
            end: "present",
            bullets: [
                "PLACEHOLDER: impact-first bullet with a number (e.g. cut p95 latency by 40%).",
                "PLACEHOLDER: something you designed or owned end to end.",
                "PLACEHOLDER: collaboration, mentoring or process improvement.",
            ],
        },
        {
            role: "PLACEHOLDER Role",
            company: "PLACEHOLDER Company",
            start: "2022",
            end: "2024",
            bullets: [
                "PLACEHOLDER: shipped feature or product and its outcome.",
                "PLACEHOLDER: technical improvement and its measurable result.",
            ],
        },
        {
            role: "PLACEHOLDER Role",
            company: "PLACEHOLDER Company",
            start: "2020",
            end: "2022",
            bullets: [
                "PLACEHOLDER: early-career highlight.",
                "PLACEHOLDER: another highlight.",
            ],
        },
    ],
    skills: [
        {
            group: "languages",
            items: ["PLACEHOLDER", "x86-64 assembly", "TypeScript"],
        },
        { group: "mobile", items: ["PLACEHOLDER", "PLACEHOLDER"] },
        { group: "backend", items: ["PLACEHOLDER", "PLACEHOLDER", "Linux"] },
        { group: "tools", items: ["Git", "Astro", "PLACEHOLDER"] },
    ],
    education: [
        {
            degree: "PLACEHOLDER Degree, PLACEHOLDER Field",
            school: "PLACEHOLDER University",
            start: "PLACEHOLDER",
            end: "PLACEHOLDER",
        },
    ],
    contact: [
        {
            label: "github",
            href: "https://github.com/Ayobami0",
            display: "github",
        },
        {
            label: "email",
            href: "mailto:PLACEHOLDER@example.com",
            display: "PLACEHOLDER@example.com",
        },
        {
            label: "linkedin",
            href: "https://www.linkedin.com/in/PLACEHOLDER",
            display: "linkedin",
        },
    ],
};
